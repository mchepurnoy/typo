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
        let found = check(exceptions: ["rfr", "yt", "xnj", "cgfcb,j", "туеадшч"])
        #expect(found == [
            "rfr": .stopsCorrection, "yt": .stopsCorrection, "xnj": .stopsCorrection,
            "cgfcb,j": .stopsCorrection, "туеадшч": .stopsCorrection,
        ])
    }

    @Test("Real words, and wrong-layout words whose conversion is nothing, are fine as exceptions")
    func fineExceptions() {
        #expect(check(exceptions: ["jwt", "привет", "еще", "беру", "а", "nginx"]).isEmpty)
    }

    @Test("An exception that is a typo or a cut-off word is suggested with the word meant")
    func typos() {
        let found = check(exceptions: ["сегодн", "скоор", "ошибк", "чтоьы"])
        #expect(found["скоор"] == .typo(of: "скоро"))
        #expect(found["чтоьы"] == .typo(of: "чтобы"))
        #expect(found["сегодн"] == .typo(of: "сегодня"))
        // The most common word one slip or two letters away: "ошибк" may be "ошибка" or "ошибки"
        for word in ["ошибк"] {
            if case .typo = found[word] {} else { Issue.record("\(word): \(String(describing: found[word]))") }
        }
    }

    @Test("A real word learned into gibberish is suggested; shortcuts and real conversions are not")
    func learnedRealWords() {
        #expect(check(learned: ["сохранять", "документов", "ghbdtn", "z", "сш", "nfr"]) == [
            "сохранять": .realWordLearned, "документов": .realWordLearned,
        ])
    }

    @Test("Words learned both ways: the older one is suggested")
    func learnedBothWays() {
        #expect(check(learned: ["руки", "herb"]) == ["руки": .learnedBothWays])
        // When one of them is a real word turned to gibberish, that one goes
        #expect(check(learned: ["cj[hfyznm", "сохранять"]) == ["сохранять": .realWordLearned])
    }

    @Test("Suggestions come newest first, exceptions before learned words, with their conversion")
    func order() {
        let suggestions = WordCheck(languageModels: BundledModels.all)
            .suggestions(exceptions: ["yt", "rfr"], learnedWords: ["сохранять"], layouts: [us, russianPC])
        #expect(suggestions.map(\.word) == ["rfr", "yt", "сохранять"])
        #expect(suggestions.map(\.conversion) == ["как", "не", "cj[hfyznm"])
        #expect(suggestions.map(\.isException) == [true, true, false])
    }
}
