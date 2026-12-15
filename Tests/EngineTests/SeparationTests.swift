import Engine
import Foundation
import Testing

private let us = FixtureLayout.us
private let russianPC = FixtureLayout.russianPC

private func typo(
    _ typed: String, on layout: FixtureLayout = russianPC, knows known: Set<String> = [],
    settings: Engine.Settings = .init(), app: String? = nil
) -> Response {
    var engine = Engine(
        languageModels: BundledModels.all, spellChecker: KnownWordsSpellChecker { known.contains($0) }, settings: settings)
    let layouts = ActiveLayouts(current: layout, enabled: [us, russianPC])
    if let app { _ = engine.handle(.appActivated(app), layouts: layouts) }
    for key in layout.keys(typing: typed) { _ = engine.handle(.key(key), layouts: layouts) }
    return engine.handle(.boundary(.space), layouts: layouts)
}

private func fixed(_ typed: String, to word: String) -> Response {
    .swallow([.erase(typed.count), .type(word), .replayBoundary], rewrite: .made(.spellingFix, characters: word.count))
}

@Suite("Punctuation typed as letters")
struct PunctuationTypedAsLettersTests {
    @Test("б and ю at the end, typed on the keys of U.S. comma and full stop", arguments: [
        ("пирогб", "пирог,"), ("Пирогб", "Пирог,"), ("домю", "дом."), ("рубю", "руб."), ("нетб", "нет,"),
    ])
    func fixes(_ typed: String, _ word: String) {
        #expect(typo(typed) == fixed(typed, to: word))
    }

    @Test("Real words, words the system knows, and unknown stems stay", arguments: [
        ("хлеб", Set<String>()), ("делаю", Set<String>()), ("любою", Set(["любою"])), ("абвгб", Set<String>()), ("ПИРОГБ", Set<String>()),
    ])
    func leftAlone(_ typed: String, _ known: Set<String>) {
        #expect(typo(typed, knows: known) == .pass)
    }

    @Test("Only the last letter: б inside a word is a letter")
    func onlyLast() {
        #expect(!typo("пробблема").actions.contains(.type("про,блема")))
    }

    @Test("Off with the spelling fix, and in apps excluded from it")
    func offWithSpellingFix() {
        #expect(typo("пирогб", settings: .init(fixesTypos: false)) == .pass)
        #expect(typo("пирогб", settings: .init(typoFixExcludedApps: ["com.apple.Terminal"]), app: "com.apple.Terminal") == .pass)
    }
}

@Suite("Hyphens and particles")
struct HyphensAndParticlesTests {
    @Test("A missing hyphen or space before a particle", arguments: [
        ("почемуто", "почему-то"), ("Почемуто", "Почему-то"), ("какнибудь", "как-нибудь"), ("коекак", "кое-как"),
        ("коечто", "кое-что"), ("изза", "из-за"), ("кембы", "кем бы"), ("тыже", "ты же"), ("естьли", "есть ли"),
    ])
    func fixes(_ typed: String, _ word: String) {
        #expect(typo(typed) == fixed(typed, to: word))
    }

    @Test("Known joined words stay", arguments: ["чтобы", "тоже", "также", "зачем", "были", "болото"])
    func knownWordsStay(_ typed: String) {
        #expect(typo(typed) == .pass)
    }

    @Test("A word the system knows stays, and -то after a word that does not take it")
    func notParticles() {
        #expect(typo("ктото", knows: ["ктото"]) == .pass)
        #expect(typo("делото") == .pass)
    }

    @Test("Backspace right after reverts it, and the word stays from then on")
    func revert() {
        var engine = Engine(languageModels: BundledModels.all, spellChecker: KnownWordsSpellChecker { _ in false })
        let layouts = ActiveLayouts(current: russianPC, enabled: [us, russianPC])
        for key in russianPC.keys(typing: "почемуто") { _ = engine.handle(.key(key), layouts: layouts) }
        _ = engine.handle(.boundary(.space), layouts: layouts)
        #expect(engine.handle(.backspace, layouts: layouts)
            == .swallow([.erase(10), .type("почемуто"), .pressBoundary(.space)], rewrite: .reverted(.spellingFix, characters: 9)))
        for key in russianPC.keys(typing: "почемуто") { _ = engine.handle(.key(key), layouts: layouts) }
        #expect(engine.handle(.boundary(.space), layouts: layouts) == .pass)
    }
}

@Suite("Separations on held-out text", .serialized)
struct SeparationAccuracyTests {
    /// The worst case: a spell checker that calls every word misspelled, so only the lexicon keeps
    /// a real word from being split.
    @Test("Words typed right are almost never split", arguments: [
        (Language.russian, russianPC), (.english, us),
    ])
    func heldOut(_ language: Language, _ layout: FixtureLayout) throws {
        let url = URL(filePath: #filePath).deletingLastPathComponent().appending(path: "Accuracy/\(language.rawValue).txt")
        let words = try String(contentsOf: url, encoding: .utf8).split(separator: "\n").map(String.init)
        var engine = Engine(languageModels: BundledModels.all, spellChecker: KnownWordsSpellChecker { _ in false })
        let layouts = ActiveLayouts(current: layout, enabled: [us, russianPC])
        var split: [String] = []
        for word in words {
            guard let keys = layout.keysIfTypable(word) else { continue }
            for key in keys { _ = engine.handle(.key(key), layouts: layouts) }
            let typed = engine.handle(.boundary(.space), layouts: layouts).actions.compactMap { action -> String? in
                if case .type(let text) = action { text } else { nil }
            }
            if let text = typed.first, text.contains(where: { " -,.".contains($0) }) { split.append("\(word)→\(text)") }
        }
        print("separations \(language.rawValue): \(split.count)/\(words.count) \(split)")
        #expect(split.count <= words.count / 1000)
    }
}
