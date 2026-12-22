import Foundation

/// Which departments you worked in on each day.
struct FilmingLog: Equatable, Sendable {
    private(set) var entries: [Day: Set<Department>] = [:]

    init() {}

    // MARK: Editing

    func departments(on day: Day) -> Set<Department> { entries[day] ?? [] }

    mutating func set(_ departments: Set<Department>, on day: Day) {
        entries[day] = departments.isEmpty ? nil : departments
    }

    mutating func toggle(_ department: Department, on day: Day) {
        set(departments(on: day).symmetricDifference([department]), on: day)
    }

    // MARK: Reviewing. A nil filter means every department.

    func isActive(_ day: Day, filter: Department? = nil) -> Bool {
        guard let departments = entries[day] else { return false }
        return filter.map(departments.contains) ?? true
    }

    func activeDays(year: Int, filter: Department? = nil) -> Int {
        entries.keys.filter { $0.year == year && isActive($0, filter: filter) }.count
    }

    func activeDays(year: Int, month: Int, filter: Department? = nil) -> Int {
        entries.keys.filter { $0.year == year && $0.month == month && isActive($0, filter: filter) }.count
    }

    /// The month with the most active days, the earliest one on a tie. Nil if the year is empty.
    func busiestMonth(year: Int, filter: Department? = nil) -> Int? {
        let counts = (1...12).map { activeDays(year: year, month: $0, filter: filter) }
        guard let most = counts.max(), most > 0 else { return nil }
        return counts.firstIndex(of: most)! + 1
    }

    /// Days in a row up to today. An unlogged today doesn't break it until the day is over.
    func streak(today: Day, calendar: Calendar) -> Int {
        var day = isActive(today) ? today : calendar.day(today, offsetBy: -1)
        var count = 0
        while isActive(day) {
            count += 1
            day = calendar.day(day, offsetBy: -1)
        }
        return count
    }

    /// The last seven days, oldest first, ending today.
    func lastWeek(today: Day, calendar: Calendar) -> [(day: Day, active: Bool)] {
        (-6...0).map { offset in
            let day = calendar.day(today, offsetBy: offset)
            return (day, isActive(day))
        }
    }

    // MARK: Saving

    /// Property-list form: ["2026-09-22": ["lighting"]].
    var saved: [String: [String]] {
        Dictionary(uniqueKeysWithValues: entries.map { ($0.key.key, $0.value.map(\.rawValue).sorted()) })
    }

    init(saved: [String: [String]]) {
        for (key, names) in saved {
            guard let day = Day(key: key) else { continue }
            set(Set(names.compactMap(Department.init)), on: day)
        }
    }
}
