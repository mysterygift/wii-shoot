import AppIntents

// Widget buttons can only run App Intents. The app uses the same ones, so there is one path to the log.

extension Department: AppEnum {
    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Department"
    static let caseDisplayRepresentations: [Department: DisplayRepresentation] = [
        .producing: "Producing",
        .lighting: "Lighting",
        .cinematography: "Cinematography",
        .colour: "DIT / Colour",
    ]
}

struct ToggleDepartmentIntent: AppIntent {
    static let title: LocalizedStringResource = "Log Today’s Filming"
    static let description = IntentDescription("Marks a department as worked on today, or unmarks it.")

    @Parameter(title: "Department") var department: Department

    init() {}
    init(_ department: Department) { self.department = department }

    func perform() async throws -> some IntentResult {
        FilmingStore.shared.toggle(department, on: Calendar.filming.day(for: .now))
        return .result()
    }
}

struct StepFilterIntent: AppIntent {
    static let title: LocalizedStringResource = "Show Another Department"
    static let isDiscoverable = false

    @Parameter(title: "Step") var step: Int

    init() {}
    init(step: Int) { self.step = step }

    func perform() async throws -> some IntentResult {
        FilmingStore.shared.stepFilter(by: step)
        return .result()
    }
}
