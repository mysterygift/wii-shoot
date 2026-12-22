import XCTest
@testable import FilmingCore

final class FilmingCoreTests: XCTestCase {
    var calendar: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/London")!
        c.firstWeekday = 1
        return c
    }()
    let today = Day(year: 2026, month: 9, day: 22)

    func testToggleAddsThenRemoves() {
        var log = FilmingLog()
        log.toggle(.lighting, on: today)
        log.toggle(.producing, on: today)
        XCTAssertEqual(log.departments(on: today), [.lighting, .producing])
        log.toggle(.lighting, on: today)
        log.toggle(.producing, on: today)
        XCTAssertTrue(log.entries.isEmpty)
    }

    func testSavedFormRoundTripsAndSkipsWhatItCannotRead() {
        var log = FilmingLog()
        log.set([.colour, .cinematography], on: today)
        XCTAssertEqual(log.saved, ["2026-09-22": ["cinematography", "colour"]])
        XCTAssertEqual(FilmingLog(saved: log.saved), log)
        XCTAssertTrue(FilmingLog(saved: ["nonsense": ["lighting"], "2026-01-01": ["catering"]]).entries.isEmpty)
    }

    func testStreakSurvivesAnUnloggedTodayAndCrossesNewYear() {
        var log = FilmingLog()
        let newYear = Day(year: 2027, month: 1, day: 1)
        for offset in 1...3 { log.set([.lighting], on: calendar.day(newYear, offsetBy: -offset)) }
        XCTAssertEqual(log.streak(today: newYear, calendar: calendar), 3)
        log.toggle(.colour, on: newYear)
        XCTAssertEqual(log.streak(today: newYear, calendar: calendar), 4)
        XCTAssertEqual(log.streak(today: calendar.day(newYear, offsetBy: 2), calendar: calendar), 0)
    }

    func testCountsRespectFilterAndYear() {
        var log = FilmingLog()
        log.set([.lighting], on: Day(year: 2026, month: 2, day: 3))
        log.set([.lighting, .producing], on: Day(year: 2026, month: 5, day: 3))
        log.set([.producing], on: Day(year: 2026, month: 5, day: 4))
        log.set([.producing], on: Day(year: 2025, month: 5, day: 4))
        XCTAssertEqual(log.activeDays(year: 2026), 3)
        XCTAssertEqual(log.activeDays(year: 2026, filter: .lighting), 2)
        XCTAssertEqual(log.activeDays(year: 2026, month: 5, filter: .producing), 2)
        XCTAssertEqual(log.busiestMonth(year: 2026), 5)
        XCTAssertEqual(log.busiestMonth(year: 2026, filter: .lighting), 2)
        XCTAssertNil(log.busiestMonth(year: 2026, filter: .colour))
    }

    func testMonthGrid() {
        XCTAssertEqual(calendar.dayCount(year: 2028, month: 2), 29)
        XCTAssertEqual(calendar.leadingBlanks(year: 2026, month: 9), 2) // a Tuesday
        calendar.firstWeekday = 2
        XCTAssertEqual(calendar.leadingBlanks(year: 2026, month: 9), 1)
    }

    func testDaysAcrossDaylightSaving() {
        let change = Day(year: 2026, month: 3, day: 29)
        XCTAssertEqual(calendar.day(change, offsetBy: 1), Day(year: 2026, month: 3, day: 30))
        XCTAssertEqual(calendar.day(change, offsetBy: -1), Day(year: 2026, month: 3, day: 28))
    }

    func testFilterCyclesBothWays() {
        XCTAssertEqual(Department.filter(after: nil, step: 1), .producing)
        XCTAssertNil(Department.filter(after: .colour, step: 1))
        XCTAssertEqual(Department.filter(after: nil, step: -1), .colour)
    }

    func testPracticeRotatesAndFits() {
        let week = (0..<4).map { Practice.forDay(calendar.day(today, offsetBy: $0), calendar: calendar) }
        XCTAssertEqual(Set(week.map(\.department)).count, 4)
        for department in Department.allCases {
            for line in Practice.library[department]! { XCTAssertLessThanOrEqual(line.count, 41, line) }
        }
    }

    func testSampleEndsOnASixDayStreak() {
        let log = FilmingLog.sample(today: today, calendar: calendar)
        XCTAssertGreaterThanOrEqual(log.streak(today: today, calendar: calendar), 6)
        XCTAssertFalse(log.isActive(calendar.day(today, offsetBy: 1)))
    }
}
