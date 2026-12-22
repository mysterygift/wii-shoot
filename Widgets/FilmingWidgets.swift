import SwiftUI
import WidgetKit

@main
struct FilmingWidgets: WidgetBundle {
    var body: some Widget {
        LogWidget()
        YearWidget()
        PracticeWidget()
        LockScreenWidget()
    }
}

struct FilmingEntry: TimelineEntry {
    let date: Date
    let log: FilmingLog
    let filter: Department?

    var today: Day { Calendar.filming.day(for: date) }

    static func sample(_ date: Date = .now) -> FilmingEntry {
        let calendar = Calendar.filming
        return FilmingEntry(date: date, log: .sample(today: calendar.day(for: date), calendar: calendar), filter: nil)
    }
}

struct FilmingProvider: TimelineProvider {
    func placeholder(in context: Context) -> FilmingEntry { .sample() }

    func getSnapshot(in context: Context, completion: @escaping (FilmingEntry) -> Void) {
        completion(context.isPreview ? .sample() : entry(at: .now))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<FilmingEntry>) -> Void) {
        // Taps reload the widgets themselves. The second entry turns the page at midnight.
        let now = Date.now
        let midnight = Calendar.filming.startOfNextDay(after: now)
        completion(Timeline(entries: [entry(at: now), entry(at: midnight)], policy: .after(midnight)))
    }

    private func entry(at date: Date) -> FilmingEntry {
        FilmingEntry(date: date, log: FilmingStore.shared.log, filter: FilmingStore.shared.filter)
    }
}

struct LogWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "Log", provider: FilmingProvider()) { entry in
            LogPanel(today: entry.log.departments(on: entry.today))
                .containerBackground(Color(hex: 0x1B7FB0), for: .widget)
        }
        .configurationDisplayName("Log Today")
        .description("Tap the departments you worked in.")
        .supportedFamilies([.systemMedium])
        .contentMarginsDisabled()
    }
}

struct YearWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "Year", provider: FilmingProvider()) { entry in
            YearPanel(log: entry.log, year: entry.today.year, today: entry.today, filter: entry.filter)
                .containerBackground(Color(hex: 0xF8F9F9), for: .widget)
        }
        .configurationDisplayName("Your Year")
        .description("Every filming day this year, by department.")
        .supportedFamilies([.systemLarge])
        .contentMarginsDisabled()
    }
}

struct PracticeWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "Practice", provider: FilmingProvider()) { entry in
            PracticePanel(log: entry.log, today: entry.today)
                .containerBackground(Color(hex: 0xF1F9EC), for: .widget)
        }
        .configurationDisplayName("Daily Practice")
        .description("One small exercise a day.")
        .supportedFamilies([.systemSmall])
        .contentMarginsDisabled()
    }
}

struct LockScreenWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "LockScreen", provider: FilmingProvider()) { entry in
            LockScreenView(entry: entry).containerBackground(.clear, for: .widget)
        }
        .configurationDisplayName("Filming")
        .description("Your streak, week and year at a glance.")
        .supportedFamilies([.accessoryInline, .accessoryRectangular, .accessoryCircular])
    }
}

private struct LockScreenView: View {
    let entry: FilmingEntry
    @Environment(\.widgetFamily) private var family
    private let calendar = Calendar.filming

    var body: some View {
        switch family {
        case .accessoryInline:
            let streak = entry.log.streak(today: entry.today, calendar: calendar)
            Label(streak == 0 ? "Log some filming" : "\(streak)-day filming streak", systemImage: "video.fill")
        case .accessoryRectangular:
            week
        default:
            year
        }
    }

    private var week: some View {
        let days = entry.log.lastWeek(today: entry.today, calendar: calendar)
        return VStack(alignment: .leading, spacing: 4) {
            Text("\(days.filter(\.active).count) of last 7 days").font(.rounded(14, .heavy))
            HStack(spacing: 5) {
                ForEach(days, id: \.day) { item in
                    VStack(spacing: 1) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(.white.opacity(item.active ? 1 : 0.2))
                            .widgetAccentable(item.active)
                        Text(calendar.veryShortWeekdaySymbols[calendar.component(.weekday, from: calendar.date(for: item.day)) - 1])
                            .font(.rounded(11))
                    }
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Filming on \(days.filter(\.active).count) of the last 7 days")
    }

    private var year: some View {
        let count = entry.log.activeDays(year: entry.today.year)
        return Gauge(value: Double(count), in: 0...366) {
            Text("days")
        } currentValueLabel: {
            Text("\(count)")
        }
        .gaugeStyle(.accessoryCircular)
        .widgetAccentable()
        .accessibilityLabel("\(count) filming days this year")
    }
}

#Preview("Log", as: .systemMedium) { LogWidget() } timeline: { FilmingEntry.sample() }
#Preview("Year", as: .systemLarge) { YearWidget() } timeline: { FilmingEntry.sample() }
#Preview("Practice", as: .systemSmall) { PracticeWidget() } timeline: { FilmingEntry.sample() }
#Preview("Lock Screen", as: .accessoryRectangular) { LockScreenWidget() } timeline: { FilmingEntry.sample() }
