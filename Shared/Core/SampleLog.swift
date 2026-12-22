import Foundation

extension FilmingLog {
    /// A made-up year for the widget gallery and previews. Only a debug launch with `-sample` ever saves it.
    static func sample(today: Day, calendar: Calendar) -> FilmingLog {
        var log = FilmingLog()
        var seed: UInt64 = 20_260_922
        func random() -> Double {
            seed = (seed &* 1_103_515_245 &+ 12_345) % 2_147_483_648
            return Double(seed) / 2_147_483_648
        }
        let start = Day(year: today.year, month: 1, day: 1)
        var day = start
        while day < today {
            let busy = 0.4 + 0.3 * Double(day.month) / 12
            if random() < busy {
                var picked: Set<Department> = [Department.allCases[Int(random() * 4)]]
                if random() < 0.3 { picked.insert(Department.allCases[Int(random() * 4)]) }
                log.set(picked, on: day)
            }
            day = calendar.day(day, offsetBy: 1)
        }
        let recent: [Set<Department>] = [
            [.cinematography], [.lighting, .producing], [.colour], [.cinematography, .lighting], [.producing],
        ]
        for (offset, departments) in recent.enumerated() {
            log.set(departments, on: calendar.day(today, offsetBy: offset - recent.count))
        }
        log.set([.cinematography], on: today)
        return log
    }
}
