import AppKit
import Engine

/// The menu-bar icon: a small keycap with "Я", matching the app icon. A template image, so macOS
/// tints it for light and dark menu bars.
enum MenuBarImage {
    enum Style {
        case normal
        /// Briefly, after a correction: the keycap filled, the letter cut out of it.
        case flash
        /// Typo is paused or not working.
        case dimmed
    }

    /// With a holiday, the keycap is smaller and moves to the bottom left, so the holiday's drawing fits on its corner.
    static func make(_ style: Style, holiday: Holiday? = nil) -> NSImage {
        let size = NSSize(width: 18, height: 18)
        let full = NSImage(size: size, flipped: false) { rect in
            draw(style, holiday: holiday, in: rect)
            return true
        }
        let image = style == .dimmed
            // Dimmed as a whole, so where parts overlap the icon is no darker
            ? NSImage(size: size, flipped: false) { rect in
                full.draw(in: rect, from: .zero, operation: .sourceOver, fraction: 0.4)
                return true
            }
            : full
        image.isTemplate = true
        image.accessibilityDescription = "Typo"
        return image
    }

    private static func draw(_ style: Style, holiday: Holiday?, in rect: NSRect) {
        let keycapRect = holiday == nil ? rect.insetBy(dx: 1.75, dy: 1.75) : NSRect(x: 0.75, y: 0.75, width: 12.5, height: 12.5)
        let radius: CGFloat = holiday == nil ? 4 : 3.5
        let keycap = NSBezierPath(roundedRect: keycapRect, xRadius: radius, yRadius: radius)
        NSColor.black.set()
        if style == .flash {
            keycap.fill()
        } else {
            keycap.lineWidth = 1.5
            keycap.stroke()
        }

        let letter = NSAttributedString(string: "Я", attributes: [
            .font: NSFont.systemFont(ofSize: holiday == nil ? 10.5 : 9.5, weight: .bold),
            .foregroundColor: NSColor.black,
        ])
        let letterSize = letter.size()
        let origin = NSPoint(x: keycapRect.midX - letterSize.width / 2, y: keycapRect.midY - letterSize.height / 2 + 0.25)
        guard let context = NSGraphicsContext.current else { return }
        if style == .flash { context.compositingOperation = .destinationOut }
        letter.draw(at: origin)

        guard let holiday else { return }
        // Astride the keycap's top-right corner
        let placement = HolidayArt.placement(at: NSPoint(x: keycapRect.maxX - 1.2, y: keycapRect.maxY - 0.4), scale: 1, degrees: -20)
        for path in HolidayArt.parts(for: holiday).transformed(placement).all {
            // A gap around each part keeps it apart from the keycap and from the other parts
            context.compositingOperation = .destinationOut
            path.lineWidth = 1.6
            path.stroke()
            context.compositingOperation = .sourceOver
            path.fill()
        }
    }
}
