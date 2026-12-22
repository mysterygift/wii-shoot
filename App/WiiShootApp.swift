import SwiftUI

@main
struct WiiShootApp: App {
    init() {
        #if DEBUG
        // Launch with `-sample` to fill the log for screenshots.
        if CommandLine.arguments.contains("-sample") {
            let calendar = Calendar.filming
            FilmingStore.shared.save(.sample(today: calendar.day(for: .now), calendar: calendar))
        }
        #endif
    }

    var body: some Scene {
        WindowGroup {
            HomeView().preferredColorScheme(.light)
        }
    }
}
