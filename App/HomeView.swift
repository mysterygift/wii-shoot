import SwiftUI

struct HomeView: View {
    @State private var log = FilmingStore.shared.log
    @State private var filter = FilmingStore.shared.filter
    @State private var today = Calendar.filming.day(for: .now)
    @State private var year = Calendar.filming.day(for: .now).year
    @State private var openMonth: MonthID?
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                LogPanel(today: log.departments(on: today))
                    .frame(height: 164)
                    .modifier(Card())
                HStack(spacing: 18) {
                    PracticePanel(log: log, today: today)
                        .aspectRatio(1, contentMode: .fit)
                        .modifier(Card())
                    WeekCard(log: log, today: today)
                        .aspectRatio(1, contentMode: .fit)
                        .modifier(Card())
                }
                yearSwitcher
                YearPanel(log: log, year: year, today: today, filter: filter) { openMonth = MonthID(year: year, month: $0) }
                    .frame(height: 368)
                    .modifier(Card())
                Text("Tap a month to fix a day you missed. To add the widgets, touch and hold your Home Screen, tap Edit, then Add Widget, and search for Filming.")
                    .font(.rounded(14, .semibold))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
            }
            .padding(20)
            .frame(maxWidth: 480)
            .frame(maxWidth: .infinity)
        }
        .background { SwoopBackground(top: Color(hex: 0x0F5F8A), bottom: Color(hex: 0x1F7DA8)).ignoresSafeArea() }
        .sheet(item: $openMonth) { MonthEditor(id: $0, log: log, today: today) }
        // Taps in the app go through the store, which posts this. Taps on a widget happen in
        // another process, so read again whenever the app comes back.
        .onReceive(NotificationCenter.default.publisher(for: UserDefaults.didChangeNotification).receive(on: RunLoop.main)) { _ in refresh() }
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged).receive(on: RunLoop.main)) { _ in refresh() }
        .onChange(of: scenePhase) { if scenePhase == .active { refresh() } }
    }

    private func refresh() {
        let stored = FilmingStore.shared.log
        if stored != log { log = stored }
        if FilmingStore.shared.filter != filter { filter = FilmingStore.shared.filter }
        let now = Calendar.filming.day(for: .now)
        if now != today {
            if year == today.year { year = now.year }
            today = now
        }
    }

    private var yearSwitcher: some View {
        let first = min(log.entries.keys.map(\.year).min() ?? today.year, today.year - 1)
        return HStack {
            yearButton("chevron.left", to: year - 1, enabled: year > first)
            Spacer()
            Text(String(year)).font(.rounded(24, .heavy)).foregroundStyle(.white)
            Spacer()
            yearButton("chevron.right", to: year + 1, enabled: year < today.year)
        }
    }

    private func yearButton(_ symbol: String, to target: Int, enabled: Bool) -> some View {
        Button { year = target } label: {
            Image(systemName: symbol).font(.system(size: 18, weight: .heavy)).foregroundStyle(.white)
                .frame(width: 44, height: 44).contentShape(.rect)
        }
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.35)
        .accessibilityLabel("Show \(String(target))")
    }
}

struct Card: ViewModifier {
    func body(content: Content) -> some View {
        content
            .clipShape(.rect(cornerRadius: 24))
            .shadow(color: Color(hex: 0x002838).opacity(0.3), radius: 9, y: 6)
    }
}

/// The streak and the last seven days.
struct WeekCard: View {
    let log: FilmingLog
    let today: Day
    private let calendar = Calendar.filming

    var body: some View {
        let streak = log.streak(today: today, calendar: calendar)
        VStack(spacing: 6) {
            SegmentNumber(value: streak, height: 46)
            Text("day streak").font(.rounded(15, .heavy)).foregroundStyle(Color.inkSoft)
            Spacer(minLength: 0)
            HStack(spacing: 4) {
                ForEach(log.lastWeek(today: today, calendar: calendar), id: \.day) { item in
                    VStack(spacing: 2) {
                        Canvas { context, size in
                            let logged = log.departments(on: item.day)
                            DaySquare.draw(Department.allCases.filter(logged.contains), in: CGRect(origin: .zero, size: size),
                                           radius: 3, isFuture: false, isFlat: false, context: context)
                        }
                        .frame(height: 18)
                        Text(calendar.veryShortWeekdaySymbols[calendar.component(.weekday, from: calendar.date(for: item.day)) - 1])
                            .font(.rounded(12)).foregroundStyle(Color.inkSoft)
                    }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background { Scanlines.menu }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(streak)-day streak")
    }
}

#Preview { HomeView() }
