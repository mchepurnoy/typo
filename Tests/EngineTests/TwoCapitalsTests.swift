import Engine
import Foundation
import Testing

private let us = FixtureLayout.us
private let russianPC = FixtureLayout.russianPC

private func typo(
    _ typed: String, on layout: FixtureLayout = us, settings: Engine.Settings = .init(), app: String? = nil
) -> Response {
    var engine = Engine(languageModels: BundledModels.all, spellChecker: KnownWordsSpellChecker { _ in false }, settings: settings)
    let layouts = ActiveLayouts(current: layout, enabled: [us, russianPC])
    if let app { _ = engine.handle(.appActivated(app), layouts: layouts) }
    for key in layout.keys(typing: typed) { _ = engine.handle(.key(key), layouts: layouts) }
    return engine.handle(.boundary(.space), layouts: layouts)
}

private func fixed(_ typed: String, to word: String) -> Response {
    .swallow([.erase(typed.count), .type(word), .replayBoundary], rewrite: .made(.spellingFix, characters: word.count))
}

@Suite("Two capitals")
struct TwoCapitalsTests {
    @Test("Shift held a key too long: the second capital is lowered", arguments: [
        ("HEllo", "Hello", us), ("КОгда", "Когда", russianPC), ("THis,", "This,", us), ("(ПРивет)", "(Привет)", russianPC),
    ])
    func fixes(_ typed: String, _ word: String, _ layout: FixtureLayout) {
        #expect(typo(typed, on: layout) == fixed(typed, to: word))
    }

    @Test("Abbreviations, names and words unknown in lowercase stay", arguments: [
        ("IDs", us), ("GHz", us), ("URLs", us), ("HTML", us), ("iOS", us), ("DBeaver", us), ("Hello", us),
        ("ВКонтакте", russianPC), ("ГГц", russianPC),
    ])
    func leftAlone(_ typed: String, _ layout: FixtureLayout) {
        #expect(typo(typed, on: layout) == .pass)
    }

    @Test("A corrected word comes out with one capital: GHbdtn → Привет")
    func inCorrection() {
        #expect(typo("GHbdtn") == .swallow(
            [.erase(6), .type("Привет"), .replayBoundary], rewrite: .made(.layoutCorrection, characters: 6)))
    }

    @Test("Off with the spelling fix, and in apps excluded from it")
    func offWithSpellingFix() {
        #expect(typo("HEllo", settings: .init(fixesTypos: false)) == .pass)
        #expect(typo("HEllo", settings: .init(typoFixExcludedApps: ["com.apple.Terminal"]), app: "com.apple.Terminal") == .pass)
        #expect(typo("GHbdtn", settings: .init(fixesTypos: false)).actions.contains(.type("ПРивет")))
    }

    @Test("Backspace right after reverts it, and the word stays from then on")
    func revert() {
        var engine = Engine(languageModels: BundledModels.all, spellChecker: KnownWordsSpellChecker { _ in false })
        let layouts = ActiveLayouts(current: us, enabled: [us, russianPC])
        for key in us.keys(typing: "HEllo") { _ = engine.handle(.key(key), layouts: layouts) }
        _ = engine.handle(.boundary(.space), layouts: layouts)
        #expect(engine.handle(.backspace, layouts: layouts)
            == .swallow([.erase(6), .type("HEllo"), .pressBoundary(.space)], rewrite: .reverted(.spellingFix, characters: 5)))
        for key in us.keys(typing: "HEllo") { _ = engine.handle(.key(key), layouts: layouts) }
        #expect(engine.handle(.boundary(.space), layouts: layouts) == .pass)
    }
}

@Suite("Two capitals on held-out text", .serialized)
struct TwoCapitalsAccuracyTests {
    /// Known limit: a name spelled with two capitals on purpose, known to the lexicon in lowercase
    /// (`AAron Ontiveroz` of the Denver Post), is lowered. Backspace right after keeps it.
    @Test("Words typed right are almost never changed", arguments: [
        (Language.english, us), (.russian, russianPC), (.german, FixtureLayout.german), (.spanish, FixtureLayout.spanish),
        (.french, FixtureLayout.french),
    ])
    func heldOut(_ language: Language, _ layout: FixtureLayout) throws {
        let url = URL(filePath: #filePath).deletingLastPathComponent().appending(path: "Accuracy/\(language.rawValue).txt")
        let words = try String(contentsOf: url, encoding: .utf8).split(separator: "\n").map(String.init)
        var engine = Engine(languageModels: BundledModels.all, settings: .init(extraLanguages: []))
        let layouts = ActiveLayouts(current: layout, enabled: [layout, layout.id == russianPC.id ? us : russianPC])
        var changed: [String] = []
        for word in words {
            guard let keys = layout.keysIfTypable(word) else { continue }
            for key in keys { _ = engine.handle(.key(key), layouts: layouts) }
            if engine.handle(.boundary(.space), layouts: layouts).rewrite == .made(.spellingFix, characters: word.count) {
                changed.append(word)
            }
        }
        print("two capitals \(language.rawValue): changed \(changed)")
        #expect(changed.count <= 1)
    }
}
