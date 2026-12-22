import Foundation

/// The departments you can log. Raw values are saved to disk, so don't rename them.
enum Department: String, CaseIterable, Sendable {
    case producing, lighting, cinematography, colour

    var name: String {
        switch self {
        case .producing: "Producing"
        case .lighting: "Lighting"
        case .cinematography: "Cinematography"
        case .colour: "DIT / Colour"
        }
    }

    /// Steps through All (nil) and then each department, wrapping at both ends.
    static func filter(after current: Department?, step: Int) -> Department? {
        let options: [Department?] = [nil] + allCases
        let index = options.firstIndex(of: current) ?? 0
        let count = options.count
        return options[((index + step) % count + count) % count]
    }
}
