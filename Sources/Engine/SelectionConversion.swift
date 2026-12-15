/// Selected text re-read under a layout of the other script, as if its keys had been typed there.
public struct SelectionConversion: Equatable, Sendable {
    /// The text to put in place of the selection.
    public let text: String
    /// The layout the text was re-read under: the one to switch to.
    public let targetLayoutID: String

    public init(text: String, targetLayoutID: String) {
        self.text = text
        self.targetLayoutID = targetLayoutID
    }

    /// What statistics count it as: a manual conversion of this many characters.
    public var rewrite: Rewrite { .made(.manualConversion, characters: text.count) }
}

extension SelectionConversion {
    /// `text` re-read under the other script, character by character: each character the source
    /// layout types with one key becomes what that key types on the target layout (`Ghbdtn? vbh!`
    /// → `Привет, мир!`); anything else stays (line breaks, characters the source layout lacks).
    /// The source script is the one most of its letters are in. `nil` when the text has no letters
    /// of a supported layout's script, or nothing would change.
    static func make(
        _ text: String, layouts: ActiveLayouts, recent: [Script: String]
    ) -> SelectionConversion? {
        var counts: [Script: Int] = [:]
        for character in text where character.isLetter {
            if let script = Self.script(of: character) { counts[script, default: 0] += 1 }
        }
        guard let sourceScript = counts.max(by: { $0.value < $1.value })?.key,
              let source = layout(of: sourceScript, layouts: layouts, recent: recent, preferCurrent: true),
              let targetScript = layouts.enabled.compactMap(\.language?.script).first(where: { $0 != sourceScript }),
              let target = layout(of: targetScript, layouts: layouts, recent: recent, preferCurrent: false)
        else { return nil }
        let keys = source.keysByCharacter()
        var converted = ""
        for character in text {
            let typed = keys[String(character)].map(target.character(for:)) ?? ""
            converted += typed.isEmpty ? String(character) : typed
        }
        guard converted != text else { return nil }
        return SelectionConversion(text: converted, targetLayoutID: target.id)
    }

    private static func script(of character: Character) -> Script? {
        guard let scalar = character.unicodeScalars.first else { return nil }
        switch scalar.value {
        case 0x41...0x5A, 0x61...0x7A, 0xC0...0x24F: return .latin
        case 0x400...0x4FF: return .cyrillic
        default: return nil
        }
    }

    /// The layout of a supported language of `script`: the current one if it is of that script and
    /// `preferCurrent`, else the most recently used, else the first enabled.
    private static func layout(
        of script: Script, layouts: ActiveLayouts, recent: [Script: String], preferCurrent: Bool
    ) -> (any Layout)? {
        if preferCurrent, layouts.current.language?.script == script { return layouts.current }
        let candidates = layouts.enabled.filter { $0.language?.script == script }
        return candidates.first { $0.id == recent[script] } ?? candidates.first
    }
}
