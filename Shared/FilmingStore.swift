import Foundation
import WidgetKit

/// The log on disk, in the App Group both the app and the widgets can read.
struct FilmingStore {
    static let shared = FilmingStore()

    private let defaults: UserDefaults
    private enum Key {
        static let log = "log"
        static let filter = "filter"
    }

    init() {
        // Info.plist gets this from APP_GROUP_ID in Config/Project.xcconfig.
        let group = Bundle.main.object(forInfoDictionaryKey: "AppGroupID") as? String
        defaults = UserDefaults(suiteName: group) ?? .standard
    }

    var log: FilmingLog {
        FilmingLog(saved: defaults.dictionary(forKey: Key.log) as? [String: [String]] ?? [:])
    }

    /// The department the year view is showing, or nil for all of them.
    var filter: Department? {
        defaults.string(forKey: Key.filter).flatMap(Department.init)
    }

    func toggle(_ department: Department, on day: Day) {
        var log = log
        log.toggle(department, on: day)
        save(log)
    }

    func save(_ log: FilmingLog) {
        defaults.set(log.saved, forKey: Key.log)
        WidgetCenter.shared.reloadAllTimelines()
    }

    func stepFilter(by step: Int) {
        defaults.set(Department.filter(after: filter, step: step)?.rawValue, forKey: Key.filter)
        WidgetCenter.shared.reloadAllTimelines()
    }
}
