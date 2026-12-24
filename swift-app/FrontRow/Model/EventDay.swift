import Foundation

/// A calendar day with no time or time zone.
///
/// Events are stored as "YYYY-MM-DD". Keeping them as plain days means an event
/// never slips to the day before when the phone changes time zone.
nonisolated struct EventDay: Hashable, Comparable, Sendable {
    let year: Int
    let month: Int
    let day: Int

    init(year: Int, month: Int, day: Int) {
        self.year = year
        self.month = month
        self.day = day
    }

    init(_ date: Date, calendar: Calendar = .current) {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        self.init(year: parts.year ?? 1970, month: parts.month ?? 1, day: parts.day ?? 1)
    }

    /// Reads "YYYY-MM-DD", ignoring anything after the day.
    init?(_ text: String) {
        let parts = text.prefix(10).split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3, (1...12).contains(parts[1]), (1...31).contains(parts[2]) else {
            return nil
        }
        self.init(year: parts[0], month: parts[1], day: parts[2])
    }

    static func < (lhs: EventDay, rhs: EventDay) -> Bool {
        (lhs.year, lhs.month, lhs.day) < (rhs.year, rhs.month, rhs.day)
    }

    func date(calendar: Calendar = .current) -> Date {
        // Noon always exists, even on days when clocks change.
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: 12)) ?? .distantPast
    }

    func adding(days: Int, calendar: Calendar = .current) -> EventDay {
        let moved = calendar.date(byAdding: .day, value: days, to: date(calendar: calendar))
        return EventDay(moved ?? date(calendar: calendar), calendar: calendar)
    }

    /// Whole days from `other` to this day. Negative when this day is earlier.
    func days(since other: EventDay, calendar: Calendar = .current) -> Int {
        calendar.dateComponents(
            [.day], from: other.date(calendar: calendar), to: date(calendar: calendar)
        ).day ?? 0
    }

    /// "June 12, 2026"
    var longText: String {
        date().formatted(.dateTime.month(.wide).day().year().locale(Locale(identifier: "en_US")))
    }

    /// "Today", "Tomorrow" or "In 4 days"
    func countdown(from today: EventDay) -> String {
        switch days(since: today) {
        case ...0: "Today"
        case 1: "Tomorrow"
        case let days: "In \(days) days"
        }
    }
}
