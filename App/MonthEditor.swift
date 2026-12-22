import SwiftUI

struct MonthID: Identifiable, Hashable {
    let year: Int
    let month: Int
    var id: Self { self }
}

/// One month up close. Pick a day, then change what you logged on it.
struct MonthEditor: View {
    let id: MonthID
    let log: FilmingLog
    let today: Day
    @State private var selected: Day
    @Environment(\.dismiss) private var dismiss
    private let calendar = Calendar.filming

    init(id: MonthID, log: FilmingLog, today: Day) {
        self.id = id
        self.log = log
        self.today = today
        let isCurrent = (id.year, id.month) == (today.year, today.month)
        _selected = State(initialValue: isCurrent ? today : Day(year: id.year, month: id.month, day: 1))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 22) {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 7), spacing: 6) {
                        // Every item in a lazy grid needs its own ID, so these count from 100 and the blanks from below 1.
                        ForEach(100..<107, id: \.self) { column in
                            Text(calendar.veryShortWeekdaySymbols[(calendar.firstWeekday - 1 + column - 100) % 7])
                                .font(.rounded(13)).foregroundStyle(Color.inkSoft)
                                .accessibilityHidden(true)
                        }
                        ForEach(-calendar.leadingBlanks(year: id.year, month: id.month)..<0, id: \.self) { _ in Color.clear }
                        ForEach(1...calendar.dayCount(year: id.year, month: id.month), id: \.self) { number in
                            cell(Day(year: id.year, month: id.month, day: number))
                        }
                    }
                    VStack(alignment: .leading, spacing: 12) {
                        Text(calendar.date(for: selected), format: .dateTime.weekday(.wide).day().month(.wide))
                            .font(.rounded(20, .heavy)).foregroundStyle(Color.ink)
                        LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible())], spacing: 12) {
                            ForEach(Department.allCases, id: \.self) { department in
                                let isOn = log.departments(on: selected).contains(department)
                                Button { FilmingStore.shared.toggle(department, on: selected) } label: {
                                    DepartmentLabel(department: department, isOn: isOn).frame(height: 52)
                                }
                                .buttonStyle(.plain)
                                .accessibilityAddTraits(isOn ? .isSelected : [])
                            }
                        }
                    }
                }
                .padding(20)
            }
            .background { Scanlines.menu.ignoresSafeArea() }
            .navigationTitle("\(calendar.monthSymbols[id.month - 1]) \(String(id.year))")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
        }
        .preferredColorScheme(.light)
    }

    private func cell(_ day: Day) -> some View {
        let logged = log.departments(on: day)
        let departments = Department.allCases.filter(logged.contains)
        let isFuture = day > today
        return Button { selected = day } label: {
            Canvas { context, size in
                DaySquare.draw(departments, in: CGRect(origin: .zero, size: size), radius: 7, isFuture: isFuture, isFlat: false, context: context)
            }
            .frame(height: 44)
            .overlay {
                // On a pill, so the number reads over any mix of colours.
                Text("\(day.day)")
                    .font(.rounded(15, .heavy))
                    .foregroundStyle(isFuture ? Color(hex: 0x6B7579) : Color.ink)
                    .padding(.horizontal, 5)
                    .background(departments.isEmpty ? Color.clear : .white, in: .capsule)
            }
            .overlay { if day == selected { FocusBrackets().padding(-2) } }
        }
        .buttonStyle(.plain)
        .disabled(isFuture)
        .accessibilityLabel(Text(calendar.date(for: day), format: .dateTime.day().month(.wide)))
        .accessibilityValue(departments.isEmpty ? "Nothing logged" : departments.map(\.name).joined(separator: ", "))
        .accessibilityAddTraits(day == selected ? .isSelected : [])
    }
}
