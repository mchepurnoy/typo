import AppKit
import Engine

/// What Typo wears for a holiday: one drawing, in one colour on the menu-bar icon and in full colour
/// on the app icon in its own windows (About, updates). The app icon in Finder stays as it is:
/// changing it would break the app's signature.
enum HolidayArt {
    /// The parts of the drawing, in points around its anchor, upright: rotate and scale them into place.
    struct Parts {
        /// The red part; for the Santa hat, its cone.
        var body: NSBezierPath
        /// The white parts; for the Santa hat, its brim and pompom.
        var trim: [NSBezierPath]

        var all: [NSBezierPath] { [body] + trim }

        func transformed(_ transform: AffineTransform) -> Parts {
            let parts = Parts(body: body.copy() as! NSBezierPath, trim: trim.map { $0.copy() as! NSBezierPath })
            for path in parts.all { path.transform(using: transform) }
            return parts
        }
    }

    static func parts(for holiday: Holiday) -> Parts {
        switch holiday {
        case .newYear: santaHat
        }
    }

    /// About 9 × 7 points around the middle of its brim: a round crown whose tip droops to the right,
    /// the brim, and a pompom on the tip.
    private static var santaHat: Parts {
        let crown = NSBezierPath()
        crown.move(to: NSPoint(x: -3.3, y: 0.8))
        crown.curve(to: NSPoint(x: 0.2, y: 5.2), controlPoint1: NSPoint(x: -3.3, y: 3.6), controlPoint2: NSPoint(x: -1.8, y: 5.2))
        crown.curve(to: NSPoint(x: 3.8, y: 3.3), controlPoint1: NSPoint(x: 2.0, y: 5.2), controlPoint2: NSPoint(x: 3.2, y: 4.5))
        crown.line(to: NSPoint(x: 3.0, y: 0.8))
        crown.close()
        let brim = NSBezierPath(roundedRect: NSRect(x: -3.9, y: -1.1, width: 7.8, height: 2.2), xRadius: 1.1, yRadius: 1.1)
        let pompom = NSBezierPath(ovalIn: NSRect(x: 2.8, y: 2.1, width: 2.4, height: 2.4))
        return Parts(body: crown, trim: [brim, pompom])
    }

    /// Moves the drawing's anchor to `anchor`, tilted by `degrees`, `scale` times the size above.
    static func placement(at anchor: NSPoint, scale: CGFloat, degrees: CGFloat) -> AffineTransform {
        var transform = AffineTransform(translationByX: anchor.x, byY: anchor.y)
        transform.rotate(byDegrees: degrees)
        transform.scale(scale)
        return transform
    }

    /// The app icon wearing the holiday's drawing, in colour, on the keycap's top-right corner.
    static func appIcon(_ icon: NSImage, for holiday: Holiday) -> NSImage {
        let image = NSImage(size: NSSize(width: 1024, height: 1024), flipped: false) { rect in
            icon.draw(in: rect)
            // On the keycap's top-right corner, (782, 226) in Support/AppIcon.svg, with y counted from the bottom
            let parts = parts(for: holiday).transformed(placement(at: NSPoint(x: 738, y: 772), scale: 38, degrees: -20))
            let shadow = NSShadow()
            shadow.shadowColor = NSColor(red: 0.12, green: 0.1, blue: 0.43, alpha: 0.45)
            shadow.shadowOffset = NSSize(width: 0, height: -10)
            shadow.shadowBlurRadius = 18
            NSGraphicsContext.saveGraphicsState()
            shadow.set()
            NSColor.white.set()
            for path in parts.all { path.fill() }
            NSGraphicsContext.restoreGraphicsState()
            let red = NSGradient(
                starting: NSColor(red: 0.95, green: 0.27, blue: 0.27, alpha: 1),
                ending: NSColor(red: 0.75, green: 0.11, blue: 0.16, alpha: 1))
            let white = NSGradient(starting: .white, ending: NSColor(red: 0.89, green: 0.9, blue: 0.96, alpha: 1))
            red?.draw(in: parts.body, angle: -90)
            for path in parts.trim { white?.draw(in: path, angle: -90) }
            return true
        }
        return image
    }
}
