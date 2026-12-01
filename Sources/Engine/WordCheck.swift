/// Finds the exceptions and learned words that look wrong, each with the reason, for the user to
/// review and remove (Settings → Words → Check Words). Judged by the bundled language models alone,
/// so every reason can be explained and the check needs nothing but this Mac.
public struct WordCheck: Sendable {
    public enum Reason: Equatable, Sendable {
        /// An exception whose conversion is a common word: typo never makes that correction.
        case stopsCorrection
        /// An exception that looks like a typo or a cut-off of this word: removing it only lets the
        /// spelling fix work again.
        case typo(of: String)
        /// A learned word that is a real word as typed and converts into one no lexicon knows: it is
        /// spoiled every time it is typed right.
        case realWordLearned
        /// A learned word whose conversion is learned too, so the two undo each other; the older one.
        case learnedBothWays
    }

    public struct Suggestion: Equatable, Sendable, Identifiable {
        public let word: String
        public let isException: Bool
        /// What the word reads as on a layout of the other script, if one types it.
        public let conversion: String?
        public let reason: Reason

        public var id: String { (isException ? "exception " : "learned ") + word }
    }

    /// How common (Zipf) a conversion must be for an exception to count as stopping a correction.
    static let commonConversion = 3.5

    private var detector: Detector

    public init(languageModels: [LanguageModel], extraLanguages: Set<Language> = []) {
        detector = Detector(models: languageModels)
        detector.extraLanguages = extraLanguages
    }

    /// The suggestions, exceptions first; each list newest first, like the Words tab.
    /// - Parameters:
    ///   - exceptions, learnedWords: as stored, oldest first.
    ///   - layouts: the enabled layouts.
    public func suggestions(exceptions: [String], learnedWords: [String], layouts: [any Layout]) -> [Suggestion] {
        let reader = WordReader(layouts: layouts)
        var suggestions: [Suggestion] = []
        for word in exceptions.reversed() {
            guard let (keys, active) = reader.keys(typing: word),
                  let conversion = detector.conversion(for: keys, layouts: active, recent: [:])
            else { continue }
            if let earlier = detector.retroactiveCorrection(
                   for: keys, layouts: active, targetLayoutID: conversion.targetLayoutID, exceptions: []),
               let language = layouts.first(where: { $0.id == conversion.targetLayoutID })?.language,
               let frequency = detector.models[language]?.frequency(of: Detector.typedWord(in: earlier.replacement)),
               frequency >= Self.commonConversion {
                suggestions.append(Suggestion(
                    word: word, isException: true, conversion: conversion.replacement, reason: .stopsCorrection))
            } else if let intended = detector.intendedWord(for: keys, layouts: active) {
                suggestions.append(Suggestion(
                    word: word, isException: true, conversion: conversion.replacement, reason: .typo(of: intended)))
            }
        }

        var learned: [(word: String, conversion: Correction)] = []
        var suggested = Set<String>()
        for word in learnedWords {
            guard let (keys, active) = reader.keys(typing: word),
                  let conversion = detector.conversion(for: keys, layouts: active, recent: [:])
            else { continue }
            learned.append((word, conversion))
            if detector.isRealWordTurnedUnknown(keys, layouts: active, targetLayoutID: conversion.targetLayoutID) {
                suggested.insert(word)
            }
        }
        // Learned both ways: the older of the two goes, unless one of them already does
        let learnedSet = Set(learnedWords)
        var bothWays = Set<String>()
        for (word, conversion) in learned {
            let opposite = Detector.typedWord(in: conversion.replacement)
            guard opposite != word, learnedSet.contains(opposite),
                  !suggested.contains(word), !suggested.contains(opposite), !bothWays.contains(opposite)
            else { continue }
            bothWays.insert(word)
        }
        for (word, conversion) in learned.reversed() {
            if suggested.contains(word) {
                suggestions.append(Suggestion(
                    word: word, isException: false, conversion: conversion.replacement, reason: .realWordLearned))
            } else if bothWays.contains(word) {
                suggestions.append(Suggestion(
                    word: word, isException: false, conversion: conversion.replacement, reason: .learnedBothWays))
            }
        }
        return suggestions
    }
}

/// Turns stored words back into keys: exceptions and learned words are kept as the text typed, and
/// detection works on keys.
private struct WordReader {
    private let layouts: [any Layout]
    /// For each layout of a supported language, the key that types each character (unshifted wins).
    private let keyMaps: [(layout: any Layout, keys: [String: Key])]

    init(layouts: [any Layout]) {
        self.layouts = layouts
        keyMaps = layouts.filter { $0.language != nil }.map { layout in
            var keys: [String: Key] = [:]
            for shift in [true, false] {
                for code in KeyCode.wordKeyCodes {
                    let key = Key(code: code, shift: shift)
                    let typed = layout.character(for: key)
                    if !typed.isEmpty { keys[typed] = key }
                }
            }
            return (layout, keys)
        }
    }

    /// The keys typing `word` on the first layout of the word's script that types all of it.
    func keys(typing word: String) -> ([Key], ActiveLayouts)? {
        let script: Script? = word.contains { ("а"..."я").contains($0) || $0 == "ё" } ? .cyrillic
            : word.contains { $0.isLetter } ? .latin : nil
        for (layout, map) in keyMaps where script == nil || layout.language?.script == script {
            var keys: [Key] = []
            for character in word {
                guard let key = map[String(character)] else { break }
                keys.append(key)
            }
            if keys.count == word.count { return (keys, ActiveLayouts(current: layout, enabled: layouts)) }
        }
        return nil
    }
}
