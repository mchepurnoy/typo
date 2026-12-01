import Engine
import Testing

private let us = FixtureLayout.us
private let russianPC = FixtureLayout.russianPC

private func check(exceptions: [String] = [], learned: [String] = []) -> [String: WordCheck.Reason] {
    let suggestions = WordCheck(languageModels: BundledModels.all)
        .suggestions(exceptions: exceptions, learnedWords: learned, layouts: [us, russianPC])
    return Dictionary(uniqueKeysWithValues: suggestions.map { ($0.word, $0.reason) })
}

@Suite("Check words")
struct WordCheckTests {
    @Test("An exception whose conversion is a common word stops a correction")
    func stopsCorrection() {
        let found = check(exceptions: ["rfr", "yt", "jyb", "flvbybcnhfnjh", "туеадшч"])
        #expect(found == [
            "rfr": .stopsCorrection, "yt": .stopsCorrection, "jyb": .stopsCorrection,
            "flvbybcnhfnjh": .stopsCorrection, "туеадшч": .stopsCorrection,
        ])
    }

    @Test("Real words, and wrong-layout words whose conversion is nothing, are fine as exceptions")
    func fineExceptions() {
        #expect(check(exceptions: ["jwt", "привет", "еще", "беру", "а", "nginx"]).isEmpty)
    }

    @Test("An exception that is a typo or a cut-off word is suggested with the word meant")
    func typos() {
        let found = check(exceptions: ["работае", "дял", "ошибк", "полсе"])
        #expect(found["дял"] == .typo(of: "для"))
        #expect(found["полсе"] == .typo(of: "после"))
        // The most common word one slip or two letters away: "работае" may be "работе" or "работает"
        for word in ["работае", "ошибк"] {
            if case .typo = found[word] {} else { Issue.record("\(word): \(String(describing: found[word]))") }
        }
    }

    @Test("A real word learned into gibberish is suggested; shortcuts and real conversions are not")
    func learnedRealWords() {
        #expect(check(learned: ["обновлять", "форматов", "ghbdtn", "z", "сш", "nfr"]) == [
            "обновлять": .realWordLearned, "форматов": .realWordLearned,
        ])
    }

    @Test("Words learned both ways: the older one is suggested")
    func learnedBothWays() {
        #expect(check(learned: ["руки", "herb"]) == ["руки": .learnedBothWays])
        // When one of them is a real word turned to gibberish, that one goes
        #expect(check(learned: ["j,yjdkznm", "обновлять"]) == ["обновлять": .realWordLearned])
    }

    @Test("Suggestions come newest first, exceptions before learned words, with their conversion")
    func order() {
        let suggestions = WordCheck(languageModels: BundledModels.all)
            .suggestions(exceptions: ["yt", "rfr"], learnedWords: ["обновлять"], layouts: [us, russianPC])
        #expect(suggestions.map(\.word) == ["rfr", "yt", "обновлять"])
        #expect(suggestions.map(\.conversion) == ["как", "не", "j,yjdkznm"])
        #expect(suggestions.map(\.isException) == [true, true, false])
    }
}
