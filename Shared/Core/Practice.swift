import Foundation

/// One small exercise a day, moving through the departments in turn.
struct Practice: Equatable, Sendable {
    let department: Department
    let line: String

    static func forDay(_ day: Day, calendar: Calendar) -> Practice {
        let reference = calendar.date(for: Day(year: 2024, month: 1, day: 1))
        let elapsed = calendar.dateComponents([.day], from: reference, to: calendar.date(for: day)).day!
        let number = max(0, elapsed)
        let departments = Department.allCases
        let department = departments[number % departments.count]
        let lines = library[department]!
        return Practice(department: department, line: lines[number / departments.count % lines.count])
    }

    /// Lines have to fit two short rows on the small widget: keep them under 40 characters.
    static let library: [Department: [String]] = [
        .producing: [
            "Break one script page into a shot list.",
            "Email one person you want to work with.",
            "Price a one-day shoot, line by line.",
            "Scout a location on your way home.",
            "Read one call sheet and improve it.",
            "Write a logline for your next short.",
            "List three risks and how to avoid them.",
        ],
        .lighting: [
            "Light a face with one lamp.",
            "Bounce a lamp off a wall, then compare.",
            "Copy the light from a film still.",
            "Find the key light in three scenes.",
            "Shape window light with a curtain.",
            "Make day look like night indoors.",
            "Draw a lighting plan for one scene.",
        ],
        .cinematography: [
            "Pan slowly, keep the horizon level.",
            "Shoot one subject at three focal lengths.",
            "Pull focus between two objects.",
            "Frame a scene in only three shots.",
            "Watch a scene muted, note each cut.",
            "Film one minute without moving.",
            "Block a two-person scene with objects.",
        ],
        .colour: [
            "Match two shots by eye.",
            "Balance a clip using only the scopes.",
            "Back up a card and verify the copy.",
            "Build one look and name it.",
            "Grade skin tones in mixed light.",
            "Copy the palette of a film you love.",
            "Label and sort one old project.",
        ],
    ]
}
