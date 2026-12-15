import Foundation

/// A holiday Typo dresses its icon for: the menu-bar icon and the icon in its own windows. Each is a
/// span of calendar days, the same every year.
public enum Holiday: String, CaseIterable, Sendable {
    /// Christmas and New Year, Western and Orthodox: 20 December to 8 January. A Santa hat.
    case newYear

    /// The holiday on `date` in `timeZone`, if any. Days are counted in the Gregorian calendar
    /// whatever calendar the Mac uses, as the holidays are.
    public static func on(_ date: Date, in timeZone: TimeZone = .current) -> Holiday? {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let parts = calendar.dateComponents([.month, .day], from: date)
        guard let month = parts.month, let day = parts.day else { return nil }
        let today = month * 100 + day
        return allCases.first { $0.contains(today) }
    }

    /// The first and the last day, each as month × 100 + day. A span past 31 December wraps.
    private var days: (first: Int, last: Int) {
        switch self {
        case .newYear: (1220, 108)
        }
    }

    private func contains(_ day: Int) -> Bool {
        let (first, last) = days
        return first <= last ? (first...last).contains(day) : day >= first || day <= last
    }
}
