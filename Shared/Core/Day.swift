import Foundation

/// A calendar day with no time or time zone, so a logged day never shifts when you travel.
struct Day: Hashable, Comparable, Sendable {
    let year: Int
    let month: Int
    let day: Int

    init(year: Int, month: Int, day: Int) {
        self.year = year
        self.month = month
        self.day = day
    }

    /// Reads the saved form, "2026-09-22".
    init?(key: String) {
        let parts = key.split(separator: "-").map { Int($0) }
        guard parts.count == 3, let year = parts[0], let month = parts[1], let day = parts[2],
              (1...12).contains(month), (1...31).contains(day) else { return nil }
        self.init(year: year, month: month, day: day)
    }

    var key: String { String(format: "%04d-%02d-%02d", year, month, day) }

    static func < (a: Day, b: Day) -> Bool {
        (a.year, a.month, a.day) < (b.year, b.month, b.day)
    }
}

extension Calendar {
    /// Gregorian whatever the phone's calendar setting, keeping its time zone and first weekday.
    static var filming: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        calendar.locale = .current
        calendar.firstWeekday = Calendar.current.firstWeekday
        return calendar
    }

    func day(for date: Date) -> Day {
        let parts = dateComponents([.year, .month, .day], from: date)
        return Day(year: parts.year!, month: parts.month!, day: parts.day!)
    }

    /// Midday, so daylight saving changes can't push it into a neighbouring day.
    func date(for day: Day) -> Date {
        date(from: DateComponents(year: day.year, month: day.month, day: day.day, hour: 12))!
    }

    func day(_ day: Day, offsetBy days: Int) -> Day {
        self.day(for: date(byAdding: .day, value: days, to: date(for: day))!)
    }

    func dayCount(year: Int, month: Int) -> Int {
        range(of: .day, in: .month, for: date(for: Day(year: year, month: month, day: 1)))!.count
    }

    /// Empty cells before the 1st in a month grid that starts on `firstWeekday`.
    func leadingBlanks(year: Int, month: Int) -> Int {
        let weekday = component(.weekday, from: date(for: Day(year: year, month: month, day: 1)))
        return (weekday - firstWeekday + 7) % 7
    }

    func startOfNextDay(after date: Date) -> Date {
        self.date(byAdding: .day, value: 1, to: startOfDay(for: date))!
    }
}
