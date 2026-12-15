import ApplicationServices

/// The selected text of the focused field, read and replaced through Accessibility only: the
/// clipboard is never read or written. Fields that do not report their selection (many web and
/// Electron ones) give nothing, and the hotkey then has nothing to convert.
///
/// Accessibility is IPC to the focused app: never call this inside the event tap.
struct FocusedSelection {
    private let element: AXUIElement
    let text: String
    /// The selection, in UTF-16 units, if the field reports it.
    private let range: CFRange?

    /// A hung app must not hang typo for long.
    private static let timeout: Float = 0.25

    /// The focused field's selection, or `nil` when there is none, the field is a password field,
    /// or the app does not answer.
    static func read() -> FocusedSelection? {
        let systemWide = AXUIElementCreateSystemWide()
        AXUIElementSetMessagingTimeout(systemWide, timeout)
        guard let element = elementValue(of: systemWide, kAXFocusedUIElementAttribute),
              string(of: element, kAXSubroleAttribute) != kAXSecureTextFieldSubrole,
              string(of: element, kAXRoleAttribute) != "AXSecureTextField",
              let text = string(of: element, kAXSelectedTextAttribute), !text.isEmpty
        else { return nil }
        AXUIElementSetMessagingTimeout(element, timeout)
        return FocusedSelection(element: element, text: text, range: selectedRange(of: element))
    }

    /// Puts `replacement` in place of the selection and selects it. `false` when the field refuses,
    /// or says it took the text but still shows the old selection.
    func replace(with replacement: String) -> Bool {
        guard AXUIElementSetAttributeValue(element, kAXSelectedTextAttribute as CFString, replacement as CFTypeRef) == .success
        else { return false }
        guard let range else { return true }
        var selected = CFRange(location: range.location, length: replacement.utf16.count)
        if let value = AXValueCreate(.cfRange, &selected) {
            AXUIElementSetAttributeValue(element, kAXSelectedTextRangeAttribute as CFString, value)
        }
        return Self.string(of: element, kAXSelectedTextAttribute) != text
    }

    private static func selectedRange(of element: AXUIElement) -> CFRange? {
        var value: CFTypeRef?
        var range = CFRange()
        guard AXUIElementCopyAttributeValue(element, kAXSelectedTextRangeAttribute as CFString, &value) == .success,
              let value, CFGetTypeID(value) == AXValueGetTypeID(),
              AXValueGetValue(value as! AXValue, .cfRange, &range)
        else { return nil }
        return range
    }

    private static func elementValue(of element: AXUIElement, _ attribute: String) -> AXUIElement? {
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(element, attribute as CFString, &value) == .success,
              let value, CFGetTypeID(value) == AXUIElementGetTypeID()
        else { return nil }
        return (value as! AXUIElement)
    }

    private static func string(of element: AXUIElement, _ attribute: String) -> String? {
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(element, attribute as CFString, &value) == .success else { return nil }
        return value as? String
    }
}
