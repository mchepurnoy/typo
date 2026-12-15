import Engine
import Testing

private let us = FixtureLayout.us
private let russianPC = FixtureLayout.russianPC

private func convert(_ text: String, current: FixtureLayout = us, settings: Engine.Settings = .init()) -> SelectionConversion? {
    var engine = Engine(languageModels: BundledModels.all, settings: settings)
    return engine.convertSelection(text, layouts: ActiveLayouts(current: current, enabled: [us, russianPC]))
}

@Suite("Converting a selection")
struct SelectionConversionTests {
    @Test("Each character becomes what its key types on the other script's layout", arguments: [
        ("Ghbdtn? vbh!", "Привет, мир!"), ("ghbdtn\nvbh", "привет\nмир"), ("Привет, мир!", "Ghbdtn? vbh!"),
        ("привет 123", "ghbdtn 123"), ("'njn", "этот"),
    ])
    func converts(_ text: String, _ converted: String) {
        #expect(convert(text)?.text == converted)
    }

    @Test("The direction comes from most of the letters; letters of the other script stay")
    func majority() {
        #expect(convert("ghbdtn world ЯНДЕКС") == SelectionConversion(text: "привет цщкдв ЯНДЕКС", targetLayoutID: russianPC.id))
        #expect(convert("Привет, мир and you") == SelectionConversion(text: "Ghbdtn? vbh and you", targetLayoutID: us.id))
    }

    @Test("Converted back, the text comes out as before", arguments: ["Ghbdtn? vbh!", "Привет, мир! Как дела?"])
    func roundTrip(_ text: String) {
        let there = convert(text)!
        let target = there.targetLayoutID == us.id ? us : russianPC
        #expect(convert(there.text, current: target)?.text == text)
    }

    @Test("Nothing to convert: no letters, or nothing changes", arguments: ["", "123 — 456", "   "])
    func nothing(_ text: String) {
        #expect(convert(text) == nil)
    }

    @Test("Paused: nothing is converted")
    func paused() {
        #expect(convert("ghbdtn", settings: .init(isPaused: true)) == nil)
    }

    @Test("Counted as a manual conversion of its characters")
    func statistics() {
        #expect(convert("ghbdtn vbh")?.rewrite == .made(.manualConversion, characters: 10))
    }
}
