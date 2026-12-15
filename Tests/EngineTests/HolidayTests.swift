import Engine
import Foundation
import Testing

@Suite("Holidays")
struct HolidayTests {
    private static let moscow = TimeZone(identifier: "Europe/Moscow")!

    private static func date(_ year: Int, _ month: Int, _ day: Int, hour: Int = 12, in timeZone: TimeZone = moscow) -> Date {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        return calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour))!
    }

    @Test("New Year runs from 20 December to 8 January", arguments: [
        (2026, 12, 20), (2026, 12, 25), (2026, 12, 31), (2027, 1, 1), (2027, 1, 7), (2027, 1, 8), (2028, 12, 20),
    ])
    func newYear(year: Int, month: Int, day: Int) {
        #expect(Holiday.on(Self.date(year, month, day), in: Self.moscow) == .newYear)
    }

    @Test("No holiday outside the span", arguments: [(2026, 12, 19), (2027, 1, 9), (2027, 7, 1), (2027, 2, 28)])
    func noHoliday(year: Int, month: Int, day: Int) {
        #expect(Holiday.on(Self.date(year, month, day), in: Self.moscow) == nil)
    }

    @Test("The day is the user's own, not UTC's")
    func timeZone() {
        // 23:30 on 19 December in London is already 20 December in Moscow
        let london = TimeZone(identifier: "Europe/London")!
        let moment = Self.date(2026, 12, 19, hour: 23, in: london)
        #expect(Holiday.on(moment, in: london) == nil)
        #expect(Holiday.on(moment, in: Self.moscow) == .newYear)
    }
}
