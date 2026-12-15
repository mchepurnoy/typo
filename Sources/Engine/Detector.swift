/// A just-finished word re-read under another layout.
struct Correction: Equatable {
    let original: String
    let replacement: String
    /// The layout the word was re-read under: the correction's direction.
    let targetLayoutID: String
    /// The typed word without surrounding punctuation, lowercased: what an exception records.
    let typedWord: String
    /// Whether the replacement is a lexicon word, rather than one judged by its trigrams alone.
    var isKnownWord = true
}

/// Decides whether a word was typed in the wrong layout, using the language models.
///
/// A word is corrected only when it is implausible as typed in every enabled language of the
/// current script and its re-reading under a layout of another script is clearly plausible.
/// Plausibility is the mean trigram log-probability plus a bonus for the word's lexicon frequency,
/// so a lexicon hit outranks trigram scores, while trigrams still judge words the lexicon does not
/// know (`nginx`) and tolerate a typo (`ghbdtnn`).
struct Detector {
    /// Words of at most this many keys are short words, corrected only after a correction in the
    /// same direction.
    static let shortWordLength = 2
    /// Plausibility gained per unit of Zipf frequency when the word is in the lexicon.
    static let lexiconWeight = 0.6
    /// How much more plausible the re-reading must be when it is a known word…
    static let knownMargin = 1.0
    /// …and when it is not.
    static let unknownMargin = 3.5
    /// An unknown re-reading must also look like the target language at least this much.
    static let unknownFloor = -4.0
    /// Spell-checker answers are used only for words of at least this many letters: the system
    /// accepts many random 2- and 3-letter strings.
    static let spellCheckMinimumLength = 4
    /// A typed word the spell checker confirms counts as known, with this Zipf frequency (an
    /// uncommon but real word).
    static let spellConfirmedFrequency = 3.0
    /// A re-reading only the spell checker knows needs this much more plausibility (instead of
    /// `unknownMargin`) and must still clear `unknownFloor`: the spell checker can tip the balance,
    /// never decide alone.
    static let spellConfirmedMargin = 2.5

    let models: [Language: LanguageModel]
    let spellChecker: (any SpellChecker)?
    /// Decides re-readings of 3+ letters instead of the hand-set margins, when given.
    let model: DetectorModel?
    let accentTables: [Language: AccentTable]
    /// Extra languages: judge words typed on an enabled layout of their script, like the languages
    /// of the enabled layouts, but are never a target (see `Engine.Settings.extraLanguages`).
    var extraLanguages: Set<Language> = []

    init(
        models: [LanguageModel], spellChecker: (any SpellChecker)? = nil, model: DetectorModel? = nil,
        accentTables: [AccentTable] = []
    ) {
        self.models = Dictionary(models.map { ($0.language, $0) }, uniquingKeysWith: { first, _ in first })
        self.spellChecker = spellChecker
        self.model = model
        self.accentTables = Dictionary(accentTables.map { ($0.language, $0) }, uniquingKeysWith: { first, _ in first })
    }

    /// `text`, a word that may have punctuation around it, with a certain ё, umlaut or accent of
    /// `language` restored: for re-readings, which come out without them ("tot" → "еще" → "ещё").
    func restoringAccents(in text: String, language: Language) -> String {
        guard let table = accentTables[language] else { return text }
        let keys = text.map(String.init)
        let range = Self.coreRange(keys)
        guard !range.isEmpty, let restored = table.restoration(of: keys[range].joined()) else { return text }
        return keys[..<range.lowerBound].joined() + restored + keys[range.upperBound...].joined()
    }

    /// The word with a certain ё, umlaut or accent restored ("еще" → "ещё", "konnen" → "können"),
    /// in a language of the enabled layouts of its script or an extra language. If another of
    /// those languages knows the word as typed ("fur", "nino" with English enabled), only when the
    /// words before it say which language is being written (`allowedByContext`).
    ///
    /// - Parameter context: for each of the last few finished words, newest last, the languages
    ///   that knew it (`languagesKnowing`).
    func accentRestoration(
        for word: [Key], layouts: ActiveLayouts, exceptions: Set<String>, context: [Set<Language>] = []
    ) -> Correction? {
        guard let readings = readings(of: word, layouts: layouts, recent: [:]),
              !Self.isSkipped(readings.original),
              !exceptions.contains(readings.typed.lowercased())
        else { return nil }
        // A French elided word ("l'ecole", "d'etre") is restored after its apostrophe
        let (elided, typed) = Self.splitElision(readings.typed)
        guard typed.allSatisfy(\.isLetter) else { return nil }
        for model in readings.sourceModels where elided.isEmpty || model.language == .french {
            guard let table = accentTables[model.language], let restored = table.restoration(of: typed) else { continue }
            let blocking = readings.sourceModels.filter { $0.language != model.language && $0.frequency(of: typed) != nil }
            guard blocking.isEmpty || allowedByContext(
                restored, in: model, over: blocking, typed: typed, sources: readings.sourceModels, context: context),
                let range = readings.original.firstRange(of: readings.typed)
            else { continue }
            var replacement = readings.original
            replacement.replaceSubrange(range, with: elided + restored)
            return Correction(
                original: readings.original, replacement: replacement, targetLayoutID: layouts.current.id,
                typedWord: readings.typed.lowercased())
        }
        return nil
    }

    /// A word split after an elided article or pronoun: "l'ecole" → ("l'", "ecole"), "qu'a" →
    /// ("qu'", "a"); any other word → ("", word). The elided part is a few letters and one
    /// apostrophe, straight or curly.
    private static func splitElision(_ word: String) -> (elided: String, rest: String) {
        guard let apostrophe = word.firstIndex(where: { $0 == "'" || $0 == "’" }) else { return ("", word) }
        let elided = word[..<apostrophe]
        let rest = word[word.index(after: apostrophe)...]
        guard (1...maxElidedLetters).contains(elided.count), elided.allSatisfy(\.isLetter), !rest.isEmpty
        else { return ("", word) }
        return (String(word[...apostrophe]), String(rest))
    }

    /// The longest elided word before an apostrophe: "lorsqu'", "puisqu'".
    private static let maxElidedLetters = 7

    /// Whether a restoration another source language blocks (`nino` is in English news as "El
    /// Nino") may go ahead because of the words before it: one of them was known to the
    /// restoration's language alone (`tambien nino` → `niño`), none was known to a blocking
    /// language alone (`the nino` stays), and the restored word is clearly the more frequent one,
    /// so a frequent word of the blocking language stays whatever the context (`debut`, `region`).
    private func allowedByContext(
        _ restored: String, in model: LanguageModel, over blocking: [LanguageModel], typed: String,
        sources: [LanguageModel], context: [Set<Language>]
    ) -> Bool {
        let sourceLanguages = Set(sources.map(\.language))
        let blockingLanguages = Set(blocking.map(\.language))
        let only = context.suffix(Self.contextWords).compactMap { known -> Language? in
            let known = known.intersection(sourceLanguages)
            return known.count == 1 ? known.first : nil
        }
        guard only.contains(model.language), only.allSatisfy({ !blockingLanguages.contains($0) }),
              let restoredFrequency = model.frequency(of: restored)
        else { return false }
        return blocking.allSatisfy { restoredFrequency - $0.frequency(of: typed)! >= Self.contextLead }
    }

    /// How many finished words before a word may show which language is being written. Tuned on
    /// 60,000 words of 2023 news per language: 2 restores fewer, 5 put a German umlaut into
    /// Spanish text (`generos` → `generös`).
    static let contextWords = 3
    /// How much more frequent (Zipf) the restored word must be in its language than the word as
    /// typed in the language that blocks it: `niño` 4.97 over `nino` 3.21 in English passes,
    /// `decisión` over English `decision` does not. 0.5 also let `generos` → `generös` through.
    static let contextLead = 1.0

    /// The source languages whose lexicon or accent table knows the word as typed: all that is
    /// kept of a finished word to tell the next words' language (ADR 0003: never the word itself).
    func languagesKnowing(_ word: [Key], layouts: ActiveLayouts) -> Set<Language> {
        guard let readings = readings(of: word, layouts: layouts, recent: [:]), !Self.isSkipped(readings.original)
        else { return [] }
        let typed = readings.typed
        return Set(readings.sourceModels.filter { model in
            model.frequency(of: typed) != nil || accentTables[model.language]?.restoration(of: typed) != nil
        }.map(\.language))
    }

    /// - Parameters:
    ///   - recent: the most recently active layout ID per script, to pick between targets.
    ///   - previousTarget: the target layout of the previous word's correction, if it was corrected;
    ///     a short word is only corrected in that same direction.
    ///   - exceptions: lowercased typed words never to correct.
    func correction(
        for word: [Key], layouts: ActiveLayouts, recent: [Script: String], previousTarget: String? = nil,
        exceptions: Set<String> = []
    ) -> Correction? {
        guard let readings = readings(of: word, layouts: layouts, recent: recent),
              !Self.isSkipped(readings.original),
              !exceptions.contains(readings.typed.lowercased())
        else { return nil }

        let allJudgements = readings.sourceModels.map { model in
            (model.language, Judgement(of: readings.typed, in: model, spellChecker: spellChecker))
        }
        // A word an extra language knows is known: only a known re-reading may replace it. But how
        // plausible it is as typed is weighed in the layouts' languages only: the user writes the
        // extra language now and then, the layouts' languages all the time, so "tot" on U.S. with
        // German extra is still "ещё" (weighed in German too, it stayed "tot", and held-out Russian
        // typed on U.S. lost 1% of its corrections)
        let typedKnown = allJudgements.contains { $0.1.isKnown }
        let weighed = allJudgements.filter { !readings.extraOnly.contains($0.0) }.map(\.1)
        let typedJudgements = weighed.isEmpty ? allJudgements.map(\.1) : weighed
        guard let typedPlausibility = typedJudgements.map(\.plausibility).max() else { return nil }
        let typedFrequency = typedJudgements.compactMap(\.frequency).max()

        var best: (correction: Correction, margin: Double)?
        for target in readings.targets {
            // Only the lexicon makes a re-reading known; the spell checker can merely lower the bar
            let judgement = Judgement(of: target.reread, in: target.model, spellChecker: nil)
            if typedKnown && !judgement.isKnown { continue }
            var margin = judgement.plausibility - typedPlausibility
            let accepted: Bool
            if word.count <= Self.shortWordLength {
                // A short word is too ambiguous to judge alone ("plan b"): only right after a
                // correction in the same direction, and only into a known, more frequent word
                accepted = target.layoutID == previousTarget && judgement.isKnown
                    && judgement.frequency! > typedFrequency ?? -.infinity
            } else if target.reread.count <= Self.shortWordLength {
                // A longer word that would become a short one inside punctuation: "(yt)" is not "(не)"
                accepted = false
            } else if let model, !typedKnown, target.reread.count >= 4 {
                // The model decides words of 4+ letters the lexicon does not know as typed; between
                // two known words, and for 3-letter words, the rules stay in charge (the model's few
                // extra false corrections on held-out text were all there: "кал", "NBD")
                let features = DetectorModel.features(
                    typedTrigram: typedJudgements.map(\.trigramScore).max()!, rereadTrigram: judgement.trigramScore,
                    typedFrequency: typedJudgements.compactMap(\.frequency).max(), rereadFrequency: judgement.frequency,
                    keyCount: word.count, rereadNonLetters: target.reread.filter { !$0.isLetter }.count)
                let probability = model.probability(features)
                let spellConfirmed = !judgement.isKnown
                    && Self.spellConfirms(target.reread, in: target.model.language, spellChecker)
                    && margin > Self.spellConfirmedMargin && judgement.trigramScore > Self.unknownFloor
                accepted = probability >= model.threshold || spellConfirmed
                margin = probability
            } else if judgement.isKnown {
                accepted = margin > Self.knownMargin
            } else {
                let required = Self.spellConfirms(target.reread, in: target.model.language, spellChecker)
                    ? Self.spellConfirmedMargin : Self.unknownMargin
                accepted = margin > required && judgement.trigramScore > Self.unknownFloor
            }
            if accepted, margin > best?.margin ?? -.infinity {
                let correction = Correction(
                    original: readings.original, replacement: target.replacement, targetLayoutID: target.layoutID,
                    typedWord: readings.typed.lowercased(), isKnownWord: judgement.isKnown)
                best = (correction, margin)
            }
        }
        return best?.correction
    }

    /// A word left alone earlier, re-read under `targetLayoutID` because the next word was just
    /// corrected that way: accepted if it becomes a known word, more frequent than as typed
    /// (`yt` → `не` before `ghbdtn` → `привет`).
    func retroactiveCorrection(
        for word: [Key], layouts: ActiveLayouts, targetLayoutID: String, exceptions: Set<String>
    ) -> Correction? {
        guard let targetLayout = layouts.enabled.first(where: { $0.id == targetLayoutID }),
              let targetScript = targetLayout.language?.script,
              let readings = readings(of: word, layouts: layouts, recent: [targetScript: targetLayoutID]),
              !Self.isSkipped(readings.original),
              !exceptions.contains(readings.typed.lowercased()),
              let target = readings.targets.first(where: { $0.layoutID == targetLayoutID }),
              let rereadFrequency = target.model.frequency(of: target.reread)
        else { return nil }
        // Only words detection left alone for lack of evidence: short words, and words no lexicon
        // knows as typed. A real word of 3+ letters ("herb") stays, and a short known one needs a
        // much more frequent reading
        let typedFrequency = readings.sourceModels.compactMap { $0.frequency(of: readings.typed) }.max()
        if let typedFrequency {
            guard word.count <= Self.shortWordLength, rereadFrequency - typedFrequency >= Self.retroactiveLead
            else { return nil }
        }
        return Correction(
            original: readings.original, replacement: target.replacement, targetLayoutID: targetLayoutID,
            typedWord: readings.typed.lowercased())
    }

    /// How much more frequent (Zipf) a short known word's other reading must be to be corrected
    /// after the fact.
    static let retroactiveLead = 1.0

    /// Whether the word, typed in the right layout, is a real word that its re-reading under
    /// `targetLayoutID` turns into one no lexicon knows (`сохранять` → `cj[hfyznm`): a conversion
    /// not worth learning. Only for words of at least `minimumRealWordLength` letters: short ones
    /// are often deliberate shortcuts (`сш` → `ci`).
    func isRealWordTurnedUnknown(_ word: [Key], layouts: ActiveLayouts, targetLayoutID: String) -> Bool {
        guard let readings = readings(of: word, layouts: layouts, recent: [:]),
              readings.typed.count >= Self.minimumRealWordLength,
              readings.sourceModels.contains(where: { $0.frequency(of: readings.typed) != nil }),
              let target = layouts.enabled.first(where: { $0.id == targetLayoutID }),
              let targetScript = target.language?.script
        else { return false }
        let reread = Self.core(word.map(target.character(for:)))
        return !models.values.contains { $0.language.script == targetScript && $0.frequency(of: reread) != nil }
    }

    /// Below this many letters a word that converts into gibberish may still be a deliberate shortcut.
    static let minimumRealWordLength = 4

    /// The word the user most likely meant, if `word` (typed in the right layout, known to no
    /// lexicon of its languages) looks like a slip of it (`скоор` → `скоро`) or a word cut off by one or
    /// two letters (`сегодн` → `сегодня`). For checking exceptions, so no spell checker is asked.
    func intendedWord(for word: [Key], layouts: ActiveLayouts) -> String? {
        guard let readings = readings(of: word, layouts: layouts, recent: [:]), !readings.sourceModels.isEmpty
        else { return nil }
        let typed = readings.typed
        guard typed.count >= 3, typed.allSatisfy({ $0.isLetter && $0.isLowercase }),
              !readings.sourceModels.contains(where: { $0.frequency(of: typed) != nil })
        else { return nil }
        let keys = Array(word[Self.coreRange(word.map(layouts.current.character(for:)))])
        guard keys.count == typed.count else { return nil }
        var alphabet: [Character] = []
        var vowels = Set<Character>()
        for model in readings.sourceModels {
            alphabet += Self.alphabet(model.language).filter { !alphabet.contains($0) }
            vowels.formUnion(Self.vowels(model.language))
        }
        func frequency(_ candidate: String) -> Double? {
            readings.sourceModels.compactMap { $0.frequency(of: candidate) }.max()
        }
        var candidates: [String: Double] = [:]
        func consider(_ candidate: String, minimum: Double) {
            if let value = frequency(candidate), value >= minimum, value > candidates[candidate] ?? -.infinity {
                candidates[candidate] = value
            }
        }
        Self.forEachSlip(of: typed, keys: keys, layout: layouts.current, alphabet: alphabet, vowels: vowels) {
            consider($0, minimum: Self.spellingFixMinimumFrequency(length: typed.count))
        }
        // A word cut off: a Space typed before its last letters
        if typed.count >= 4 {
            for first in alphabet {
                consider(typed + String(first), minimum: Self.cutOffMinimumFrequency)
                for second in alphabet { consider(typed + String(first) + String(second), minimum: Self.cutOffMinimumFrequency) }
            }
        }
        return candidates.max { $0.value < $1.value }?.key
    }

    /// How common a word must be to explain a typed word as that word cut off.
    static let cutOffMinimumFrequency = 4.0

    /// The word inside `text` without the punctuation around it, lowercased: what an exception or a
    /// learned word records for it.
    static func typedWord(in text: String) -> String {
        core(text.map(String.init)).lowercased()
    }

    /// The word re-read under the other script's layout, whatever detection would say: for manual
    /// conversion and learned words. `nil` only when the word cannot be re-read (a dead key, no
    /// supported layout of another script).
    func conversion(for word: [Key], layouts: ActiveLayouts, recent: [Script: String]) -> Correction? {
        guard let readings = readings(of: word, layouts: layouts, recent: recent),
              let target = readings.targets.first
        else { return nil }
        return Correction(
            original: readings.original, replacement: target.replacement, targetLayoutID: target.layoutID,
            typedWord: readings.typed.lowercased())
    }

    /// A misspelled word in the right layout, replaced with the intended word: the single most
    /// frequent lexicon word one plausible slip away, when it is clearly the best candidate.
    /// Plausible slips: two letters swapped; a key replaced by a neighbouring key, or a vowel by a
    /// vowel ("превет"); a letter missing; an extra letter that doubles or touches its neighbour.
    /// Three-letter words only get swaps ("teh"). Only for lowercase words no bundled lexicon knows
    /// and every enabled language's spell checker calls misspelled: inflected forms missing from
    /// the lexicon are real words, other languages' words are not typos, and capitalised words are
    /// mostly names.
    ///
    /// A word glued to what should stand apart from it is fixed too, capitalised or not (see
    /// `separations`): `пирогб` → `пирог,`, `почемуто` → `почему-то`, `кембы` → `кем бы`. When both
    /// kinds have a fix, the separation wins unless the slip's word is clearly more frequent: it keeps
    /// every letter typed (`рубю` is `руб.`, not `рублю`; `тыже` is `ты же`, not `тоже`).
    func spellingFix(for word: [Key], layouts: ActiveLayouts, exceptions: Set<String>) -> Correction? {
        guard let spellChecker,
              let readings = readings(of: word, layouts: layouts, recent: [:]),
              !Self.isSkipped(readings.original),
              !exceptions.contains(readings.typed.lowercased())
        else { return nil }
        let typed = readings.typed
        let lowercase = typed.allSatisfy(\.isLowercase)
        guard typed.count >= 3, typed.allSatisfy(\.isLetter), lowercase || typed.dropFirst().allSatisfy(\.isLowercase),
              !models.values.contains(where: { $0.frequency(of: typed) != nil }),
              !readings.sourceModels.isEmpty,
              readings.sourceModels.allSatisfy({ spellChecker.isWord(typed, in: $0.language) == false })
        else { return nil }

        // The keys of the word itself, without the punctuation around it
        let typedKeys = word.map(layouts.current.character(for:))
        let keys = Array(word[Self.coreRange(typedKeys)])
        guard keys.count == typed.count else { return nil }

        var best = separations(of: typed, keys: keys, layout: layouts.current, models: readings.sourceModels)
            .max { $0.frequency < $1.frequency }
        // A separation keeps every letter typed: a slip must be clearly more frequent to beat it
        if lowercase, let slip = slipFix(of: typed, keys: keys, layout: layouts.current, models: readings.sourceModels),
           slip.frequency - (best?.frequency ?? -.infinity) >= Self.spellingFixLead {
            best = slip
        }
        guard let best else { return nil }

        // Keep the punctuation around the word: "teh," → "the,"
        guard let range = readings.original.firstRange(of: typed) else { return nil }
        var replacement = readings.original
        replacement.replaceSubrange(range, with: best.word)
        return Correction(
            original: readings.original, replacement: replacement, targetLayoutID: layouts.current.id,
            typedWord: typed.lowercased())
    }

    /// The most frequent lexicon word one plausible slip away from `typed`, if it is frequent
    /// enough for the word's length and clearly ahead of the next one.
    private func slipFix(
        of typed: String, keys: [Key], layout: any Layout, models sourceModels: [LanguageModel]
    ) -> (word: String, frequency: Double)? {
        // One pass over the slips with the letters of every source language, each looked up in all
        // of them: with extra languages, a pass per language took over 1 ms
        var alphabet: [Character] = []
        var vowels = Set<Character>()
        for model in sourceModels {
            alphabet += Self.alphabet(model.language).filter { !alphabet.contains($0) }
            vowels.formUnion(Self.vowels(model.language))
        }
        // The slips are lowercase letters: only Russian's ё needs folding before a lookup, and
        // folding every slip of a Latin word would cost more than all the lookups
        let folds = layout.language?.script == .cyrillic
        var candidates: [String: Double] = [:]
        Self.forEachSlip(of: typed, keys: keys, layout: layout, alphabet: alphabet, vowels: vowels) { edit in
            let normalized = folds ? LanguageModel.normalize(edit) : edit
            for model in sourceModels {
                if let frequency = model.frequency(ofNormalized: normalized), frequency > candidates[edit] ?? -.infinity {
                    candidates[edit] = frequency
                }
            }
        }
        let ranked = candidates.sorted { $0.value > $1.value }
        guard let best = ranked.first,
              best.value >= Self.spellingFixMinimumFrequency(length: typed.count),
              ranked.count < 2 || best.value - ranked[1].value >= Self.spellingFixLead
        else { return nil }
        return (best.key, best.value)
    }

    /// `typed`, a word no lexicon knows, read as a word with something glued to it that should
    /// stand apart, each with the frequency of the word that makes it plausible:
    /// - on a Cyrillic layout, a last `б` or `ю` typed on the keys of U.S. `,` and `.`: `пирогб` →
    ///   `пирог,` (frequency of `пирог`);
    /// - a missing hyphen, when the lexicon knows the word with it: `почемуто` → `почему-то`,
    ///   `коекак` → `кое-как`, `изза` → `из-за`;
    /// - a Russian particle `бы`, `же` or `ли` joined to a known word: `кембы` → `кем бы`
    ///   (frequency of `кем`).
    /// Case is kept: `Пирогб` → `Пирог,`.
    private func separations(
        of typed: String, keys: [Key], layout: any Layout, models sourceModels: [LanguageModel]
    ) -> [(word: String, frequency: Double)] {
        func frequency(_ word: String) -> Double? {
            sourceModels.compactMap { $0.frequency(of: word) }.max()
        }
        let letters = Array(typed)
        var found: [(word: String, frequency: Double)] = []
        if layout.language?.script == .cyrillic, let last = keys.last, !last.shift,
           let mark = Self.punctuationKeys[last.code], letters.count - 1 >= Self.minimumSeparatedLength,
           let value = frequency(String(letters.dropLast())), value >= Self.separationMinimumFrequency {
            found.append((String(letters.dropLast()) + mark, value))
        }
        for split in stride(from: Self.minimumSeparatedLength, through: letters.count - Self.minimumSeparatedLength, by: 1) {
            let hyphenated = String(letters[..<split]) + "-" + String(letters[split...])
            if let value = frequency(hyphenated), value >= Self.separationMinimumFrequency {
                found.append((hyphenated, value))
            }
        }
        if sourceModels.contains(where: { $0.language == .russian }) {
            let lowercased = typed.lowercased()
            // -то, -либо, -нибудь after a question word, and кое- before one, in forms the lexicon
            // may not know: `какуюнибудь` → `какую-нибудь`
            for suffix in Self.indefiniteSuffixes where lowercased.hasSuffix(suffix) {
                let stem = String(letters.dropLast(suffix.count))
                guard Self.questionWords.contains(LanguageModel.normalize(stem)) else { continue }
                found.append((stem + "-" + String(letters.suffix(suffix.count)), Self.separationMinimumFrequency))
            }
            if lowercased.hasPrefix("кое"), Self.questionWords.contains(LanguageModel.normalize(String(lowercased.dropFirst(3)))) {
                found.append((String(letters.prefix(3)) + "-" + String(letters.dropFirst(3)), Self.separationMinimumFrequency))
            }
            for particle in Self.russianParticles where lowercased.hasSuffix(particle) {
                let stem = String(letters.dropLast(particle.count))
                guard stem.count >= Self.minimumSeparatedLength, let value = frequency(stem),
                      value >= Self.particleStemMinimumFrequency
                else { continue }
                found.append((stem + " " + String(letters.suffix(particle.count)), value))
            }
        }
        return found
    }

    /// The keys of U.S. `,` and `.`, which type `б` and `ю` on Cyrillic layouts.
    private static let punctuationKeys: [UInt16: String] = [43: ",", 47: "."]
    /// Suffixes of Russian indefinite pronouns and adverbs, written with a hyphen.
    private static let indefiniteSuffixes = ["то", "либо", "нибудь"]
    /// Russian question words in all their forms (ё folded to е), which take `-то`, `-либо`,
    /// `-нибудь` and `кое-`.
    private static let questionWords: Set<String> = [
        "кто", "кого", "кому", "кем", "ком",
        "что", "чего", "чему", "чем",
        "какой", "какая", "какое", "какие", "какого", "какую", "каким", "каком", "какому", "какою", "каких", "какими",
        "чей", "чья", "чье", "чьи", "чьего", "чьей", "чью", "чьим", "чьем", "чьему", "чьею", "чьих", "чьими",
        "где", "куда", "откуда", "когда", "как", "почему", "зачем", "отчего", "сколько", "скольких", "скольким",
    ]
    /// Russian particles written apart from the word before them.
    private static let russianParticles = ["бы", "же", "ли"]
    /// Each part of a separated word has at least this many letters.
    static let minimumSeparatedLength = 2
    /// How common the word that makes a separation plausible must be.
    static let separationMinimumFrequency = 3.0
    /// How common a word must be to be read with a particle glued to it.
    static let particleStemMinimumFrequency = 3.5

    /// How much more frequent (Zipf) the best fix must be than the next one.
    static let spellingFixLead = 1.0

    /// The word with a second capital, from Shift held a key too long, lowered (`HEllo` → `Hello`):
    /// a spelling fix for a word typed in the right layout.
    func twoCapitalsFix(for word: [Key], layouts: ActiveLayouts, exceptions: Set<String>) -> Correction? {
        guard let readings = readings(of: word, layouts: layouts, recent: [:]),
              !Self.isSkipped(readings.original),
              !exceptions.contains(readings.typed.lowercased())
        else { return nil }
        let fixed = fixingTwoCapitals(in: readings.original, languages: readings.sourceModels.map(\.language))
        guard fixed != readings.original else { return nil }
        return Correction(
            original: readings.original, replacement: fixed, targetLayoutID: layouts.current.id,
            typedWord: readings.typed.lowercased())
    }

    /// `text`, a word that may have punctuation around it, with its second capital lowered when
    /// Shift was held a key too long: `HEllo` → `Hello`, `КОгда,` → `Когда,`. Only when two capitals
    /// are followed by at least two lowercase letters (`IDs`, `GHz` stay) and one of `languages`
    /// knows the word in lowercase (`DBeaver` stays).
    func fixingTwoCapitals(in text: String, languages: [Language]) -> String {
        var characters = Array(text)
        let range = Self.coreRange(characters.map(String.init))
        let core = characters[range]
        guard core.count >= 4, core.allSatisfy(\.isLetter),
              core[range.lowerBound].isUppercase, core[range.lowerBound + 1].isUppercase,
              core.dropFirst(2).allSatisfy(\.isLowercase),
              !Self.twoCapitalNames.contains(String(core)),
              languages.contains(where: { models[$0]?.frequency(of: String(core)) != nil })
        else { return text }
        characters.replaceSubrange(range.lowerBound + 1 ... range.lowerBound + 1, with: core[range.lowerBound + 1].lowercased())
        return String(characters)
    }

    /// Names spelled with two capitals on purpose, though the lexicon knows them in lowercase.
    static let twoCapitalNames: Set<String> = ["ВКонтакте"]

    /// Short words have many neighbours: their fix must be a very common word.
    private static func spellingFixMinimumFrequency(length: Int) -> Double {
        switch length {
        case ...3: 5.0
        case 4: 4.0
        default: 3.0
        }
    }

    /// Calls `body` with every plausible slip of `word` (some more than once), building each in a
    /// reused buffer. `keys` are the word's keys, `layout` the one it was typed on. Edits work on
    /// the letters as typed, so an "ё" the user typed survives the fix. `alphabet` and `vowels` are
    /// those of the languages the word is judged in.
    private static func forEachSlip(
        of word: String, keys: [Key], layout: any Layout, alphabet: [Character], vowels: Set<Character>,
        _ body: (String) -> Void
    ) {
        let letters = Array(word)
        let n = letters.count
        var buffer = letters
        buffer.reserveCapacity(n + 1)
        // swap neighbours
        for i in 0..<(n - 1) where letters[i] != letters[i + 1] {
            buffer.swapAt(i, i + 1)
            body(String(buffer))
            buffer.swapAt(i, i + 1)
        }
        guard n >= 4 else { return }
        for i in 0..<n {
            // substitute: a neighbouring key, or a vowel for a vowel
            var replacements = Set(KeyboardGeometry.neighbours(of: keys[i].code).compactMap { code in
                layout.character(for: Key(code: code, shift: false)).first
            })
            if vowels.contains(letters[i]) { replacements.formUnion(vowels) }
            replacements.remove(letters[i])
            for letter in replacements where letter.isLetter {
                buffer[i] = letter
                body(String(buffer))
            }
            buffer[i] = letters[i]
            // delete an extra letter that doubles or touches its neighbour, never the first
            let doubles = (i > 0 && letters[i - 1] == letters[i]) || (i + 1 < n && letters[i + 1] == letters[i])
            let touches = (i > 0 && KeyboardGeometry.areNeighbours(keys[i].code, keys[i - 1].code))
                || (i + 1 < n && KeyboardGeometry.areNeighbours(keys[i].code, keys[i + 1].code))
            if i > 0, doubles || (touches && i < n - 1) {
                buffer.remove(at: i)
                body(String(buffer))
                buffer.insert(letters[i], at: i)
            }
        }
        // insert a missing letter, inside the word
        for i in 1..<n {
            buffer.insert(" ", at: i)
            for letter in alphabet {
                buffer[i] = letter
                body(String(buffer))
            }
            buffer.remove(at: i)
        }
    }

    private static func alphabet(_ language: Language) -> [Character] {
        switch language {
        case .english: Array("abcdefghijklmnopqrstuvwxyz")
        case .russian: Array("абвгдежзийклмнопрстуфхцчшщъыьэюя")
        case .german: Array("abcdefghijklmnopqrstuvwxyzäöüß")
        case .spanish: Array("abcdefghijklmnopqrstuvwxyzáéíóúüñ")
        case .french: Array("abcdefghijklmnopqrstuvwxyzàâæçéèêëîïôœùûüÿ")
        }
    }

    private static func vowels(_ language: Language) -> Set<Character> {
        switch language {
        case .english: Set("aeiouy")
        case .russian: Set("аеёиоуыэюя")
        case .german: Set("aeiouyäöü")
        case .spanish: Set("aeiouáéíóúü")
        case .french: Set("aeiouyàâæéèêëîïôœùûüÿ")
        }
    }

    /// Hands the readings of the word typed so far to the spell checker to prepare.
    func prepareSpellCheck(for word: [Key], layouts: ActiveLayouts, recent: [Script: String]) {
        guard let spellChecker, let readings = readings(of: word, layouts: layouts, recent: recent) else { return }
        // Three letters are enough for the spelling fix, which only uses a "misspelled" verdict
        if readings.typed.count >= 3, readings.typed.allSatisfy(\.isLetter) {
            for model in readings.sourceModels { spellChecker.prepare(readings.typed, in: model.language) }
        }
        for target in readings.targets where Self.isSpellCheckable(target.reread) {
            spellChecker.prepare(target.reread, in: target.model.language)
        }
    }

    /// Long enough, and letters only: the system splits "a.in" into "a" and "in" and calls it correct.
    private static func isSpellCheckable(_ word: String) -> Bool {
        word.count >= spellCheckMinimumLength && word.allSatisfy(\.isLetter)
    }

    /// A word as typed and as re-read under each candidate target layout.
    private struct Readings {
        struct Target {
            let layoutID: String
            let model: LanguageModel
            /// The whole re-reading, as it would be typed.
            let replacement: String
            /// The re-reading without surrounding punctuation, as it is judged.
            let reread: String
        }

        let original: String
        let typed: String
        let sourceModels: [LanguageModel]
        /// The source languages that are there only as extra languages, with no enabled layout.
        let extraOnly: Set<Language>
        let targets: [Target]
    }

    private func readings(of word: [Key], layouts: ActiveLayouts, recent: [Script: String]) -> Readings? {
        guard let sourceScript = layouts.current.language?.script else { return nil }
        let typedKeys = word.map(layouts.current.character(for:))
        // A key that types nothing is a dead key: what it composed on screen, and so how much to
        // erase, is unknown
        guard !typedKeys.contains(where: \.isEmpty) else { return nil }
        let typed = Self.core(typedKeys)
        guard !typed.isEmpty else { return nil }

        // Judged in the languages of the enabled layouts of its script (user story 7): with only
        // U.S. and Russian enabled, "tot" is not German, it is "еще" typed on U.S. Extra languages
        // judge it too, the user writes them on these layouts; targets stay layouts only
        let layoutLanguages = Set((layouts.enabled + [layouts.current]).compactMap(\.language).filter { $0.script == sourceScript })
        let extraOnly = extraLanguages.filter { $0.script == sourceScript }.subtracting(layoutLanguages)
        let sourceLanguages = layoutLanguages.union(extraOnly)
        let targets = targets(excluding: sourceScript, layouts: layouts, recent: recent).compactMap { target -> Readings.Target? in
            guard let model = target.language.flatMap({ models[$0] }) else { return nil }
            let rereadKeys = word.map(target.character(for:))
            // Judged by what it would become: ",tp" may become "без"
            let reread = Self.core(rereadKeys)
            guard !reread.isEmpty else { return nil }
            return Readings.Target(layoutID: target.id, model: model, replacement: rereadKeys.joined(), reread: reread)
        }
        return Readings(
            original: typedKeys.joined(), typed: typed,
            sourceModels: sourceLanguages.compactMap { models[$0] }, extraOnly: extraOnly, targets: targets)
    }

    private static func spellConfirms(_ word: String, in language: Language, _ spellChecker: (any SpellChecker)?) -> Bool {
        isSpellCheckable(word) && spellChecker?.isWord(word, in: language) == true
    }

    /// One reading of a word as a language model (and, for typed words, the spell checker) sees it.
    private struct Judgement {
        let trigramScore: Double
        let frequency: Double?

        init(of word: String, in model: LanguageModel, spellChecker: (any SpellChecker)?) {
            trigramScore = model.trigramScore(of: word)
            frequency = model.frequency(of: word)
                ?? (Detector.spellConfirms(word, in: model.language, spellChecker) ? Detector.spellConfirmedFrequency : nil)
        }

        var isKnown: Bool { frequency != nil }
        var plausibility: Double { trigramScore + Detector.lexiconWeight * (frequency ?? 0) }
    }

    /// One layout per other script: the most recently used one, else the first enabled. Scripts
    /// come in the order their first layout is enabled, so the choice is stable.
    private func targets(excluding script: Script, layouts: ActiveLayouts, recent: [Script: String]) -> [any Layout] {
        var chosen: [(script: Script, layout: any Layout)] = []
        for layout in layouts.enabled {
            guard let language = layout.language, language.script != script, models[language] != nil else { continue }
            if let index = chosen.firstIndex(where: { $0.script == language.script }) {
                if layout.id == recent[language.script] { chosen[index].layout = layout }
            } else {
                chosen.append((language.script, layout))
            }
        }
        return chosen.map(\.layout)
    }

    /// The per-key characters joined, without the punctuation keys at either end: "it." is judged
    /// as "it", and "code," re-read from "сщвуб" as "code".
    private static func core(_ keys: [String]) -> String {
        keys[coreRange(keys)].joined()
    }

    private static func coreRange(_ keys: [String]) -> Range<Int> {
        var range = keys.indices
        while let first = range.first, surroundingPunctuation.contains(keys[first]) { range = range.dropFirst() }
        while let last = range.last, surroundingPunctuation.contains(keys[last]) { range = range.dropLast() }
        return range
    }

    /// A skipped word looks technical and is never corrected automatically: it contains a digit,
    /// `_` or `://`, starts with `/`, has `@` or `/` inside it, or is camelCase (a lowercase letter
    /// then a capital).
    /// At either end `@` and `/` may be Russian punctuation typed on U.S.: `ghbdtn/` is `привет.`
    /// and `@ghbdtn@` is `"привет"`.
    private static func isSkipped(_ typed: String) -> Bool {
        if typed.contains(where: { $0.isNumber || $0 == "_" }) || typed.contains("://") { return true }
        // A slash command or a path ("/exit"); no Russian word starts with the full stop "/" stands for
        if typed.hasPrefix("/") { return true }
        if typed.dropFirst().dropLast().contains(where: { $0 == "@" || $0 == "/" }) { return true }
        return zip(typed, typed.dropFirst()).contains { $0.isLowercase && $1.isUppercase }
    }

    /// What people type right before or after a word: punctuation, and the symbols that lead
    /// mentions, hashtags, variables and flags (`@user`, `#tag`, `$HOME`, `--help`), so those are
    /// judged by their word. Not `§` or `` ` ``: on U.S. those are where Russian ё sits, as in "ещё"
    /// typed as "to§".
    private static let surroundingPunctuation: Set<String> = [
        ".", ",", ";", ":", "!", "?", "'", "\"", "(", ")", "[", "]", "{", "}", "<", ">", "«", "»", "…",
        "/", "@", "#", "$", "~", "-", "*", "&", "%", "=", "+", "|", "\\", "^",
    ]
}
