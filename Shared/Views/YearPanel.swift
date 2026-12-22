import SwiftUI
import WidgetKit

/// Twelve months laid out as channels, with a console underneath. The large widget, and the middle of the app.
struct YearPanel: View {
    let log: FilmingLog
    let year: Int
    let today: Day
    let filter: Department?
    /// Set in the app, where a month opens for editing. Widgets leave it out.
    var openMonth: ((Int) -> Void)?

    @Environment(\.widgetRenderingMode) private var mode
    private let calendar = Calendar.filming

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 6) {
                ForEach(0..<3, id: \.self) { row in
                    HStack(spacing: 6) {
                        ForEach(1...4, id: \.self) { column in month(row * 4 + column) }
                    }
                }
            }
            .padding([.horizontal, .top], 12)
            .padding(.bottom, 5)
            console
        }
        .background { if !mode.isFlat { Scanlines.menu } }
    }

    @ViewBuilder private func month(_ month: Int) -> some View {
        let tile = MonthTile(log: log, year: year, month: month, today: today, filter: filter, calendar: calendar)
        if let openMonth {
            Button { openMonth(month) } label: { tile }
                .buttonStyle(.plain)
                .disabled((year, month) > (today.year, today.month))
        } else {
            tile
        }
    }

    private var console: some View {
        ZStack(alignment: .top) {
            if !mode.isFlat {
                ConsoleShape().fill(LinearGradient(colors: [Color(hex: 0xD7DCDF), Color(hex: 0xCBD1D5)], startPoint: .top, endPoint: .bottom))
            }
            ConsoleShape(edgeOnly: true).stroke(mode.isFlat ? Color.white.opacity(0.6) : Color.glow, lineWidth: 2.5)
            HStack(alignment: .bottom, spacing: 5) {
                SegmentNumber(value: log.activeDays(year: year, filter: filter), color: mode.isFlat ? .white : Color(hex: 0x5B666C))
                Text("days").font(.rounded(13, .heavy)).foregroundStyle(soft)
            }
            .padding(.top, 9)
            VStack(spacing: 3) {
                HStack(spacing: 7) {
                    if let filter {
                        DepartmentChip(department: filter, size: 24)
                        Text(filter.name).font(.rounded(16, .heavy)).foregroundStyle(mode.isFlat ? .white : Color.ink)
                            .lineLimit(1).minimumScaleFactor(0.7)
                    } else {
                        ForEach(Department.allCases, id: \.self) { DepartmentChip(department: $0, size: 24) }
                    }
                }
                .frame(height: 24)
                Text(note).font(.rounded(13)).foregroundStyle(soft).lineLimit(1).minimumScaleFactor(0.8)
            }
            .padding(.top, 46)
            .padding(.horizontal, 72)
            HStack {
                arrow("chevron.left", step: -1, label: "Previous department")
                Spacer()
                arrow("chevron.right", step: 1, label: "Next department")
            }
            .padding(.top, 28)
            .padding(.horizontal, 16)
        }
        .frame(height: 104, alignment: .top)
    }

    private var soft: Color { mode.isFlat ? .white.opacity(0.8) : .inkSoft }

    private var note: String {
        if filter == nil, year == today.year {
            let streak = log.streak(today: today, calendar: calendar)
            return streak == 0 ? "Log today to start a streak" : "\(streak)-day streak"
        }
        guard let month = log.busiestMonth(year: year, filter: filter) else { return "Nothing logged yet" }
        return "Busiest month: \(calendar.shortMonthSymbols[month - 1])"
    }

    private func arrow(_ symbol: String, step: Int, label: String) -> some View {
        Button(intent: StepFilterIntent(step: step)) {
            Image(systemName: symbol)
                .font(.system(size: 20, weight: .heavy))
                .foregroundStyle(mode.isFlat ? .white : Color(hex: 0x5C676D))
                .frame(width: 52, height: 52)
                .background {
                    if mode.isFlat {
                        Circle().fill(.white.opacity(0.15))
                    } else {
                        Circle()
                            .fill(LinearGradient(colors: [.white, Color(hex: 0xDFE4E6)], startPoint: .top, endPoint: .bottom))
                            .overlay { Circle().strokeBorder(Color.glow, lineWidth: 2.5) }
                            .shadow(color: Color(hex: 0x283C46).opacity(0.35), radius: 2, y: 2)
                    }
                }
                .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

/// High shoulders for the buttons, dipping in the middle under the day count.
private struct ConsoleShape: Shape {
    var edgeOnly = false

    func path(in rect: CGRect) -> Path {
        let high = rect.minY + 4, low = rect.minY + 42, width = rect.width
        var path = Path()
        path.move(to: CGPoint(x: 0, y: high))
        path.addLine(to: CGPoint(x: width * 0.166, y: high))
        path.addCurve(to: CGPoint(x: width * 0.379, y: low), control1: CGPoint(x: width * 0.272, y: high), control2: CGPoint(x: width * 0.272, y: low))
        path.addLine(to: CGPoint(x: width * 0.621, y: low))
        path.addCurve(to: CGPoint(x: width * 0.834, y: high), control1: CGPoint(x: width * 0.728, y: low), control2: CGPoint(x: width * 0.728, y: high))
        path.addLine(to: CGPoint(x: width, y: high))
        if !edgeOnly {
            path.addLine(to: CGPoint(x: width, y: rect.maxY))
            path.addLine(to: CGPoint(x: 0, y: rect.maxY))
            path.closeSubpath()
        }
        return path
    }
}

/// One month: a square per day, in the colours of the departments logged.
struct MonthTile: View {
    let log: FilmingLog
    let year: Int
    let month: Int
    let today: Day
    let filter: Department?
    let calendar: Calendar
    @Environment(\.widgetRenderingMode) private var mode

    private var isFuture: Bool { (year, month) > (today.year, today.month) }
    private var isCurrent: Bool { (year, month) == (today.year, today.month) }

    var body: some View {
        let count = log.activeDays(year: year, month: month, filter: filter)
        VStack(spacing: 2) {
            HStack(spacing: 0) {
                Text(calendar.shortMonthSymbols[month - 1])
                    .foregroundStyle(mode.isFlat ? .white : isFuture ? Color(hex: 0x525C61) : Color.ink)
                Spacer(minLength: 2)
                if !isFuture { Text("\(count)").foregroundStyle(mode.isFlat ? .white : Color.deepBlue) }
            }
            .font(.rounded(11, .heavy))
            .lineLimit(1)
            .frame(height: 14)
            Canvas(renderer: draw)
        }
        .padding(.horizontal, 6)
        .padding(.top, 5)
        .padding(.bottom, 4)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background { ground }
        .accessibilityElement()
        .accessibilityLabel(calendar.monthSymbols[month - 1])
        .accessibilityValue(isFuture ? "Not started" : "\(count) days")
    }

    @ViewBuilder private var ground: some View {
        let shape = RoundedRectangle(cornerRadius: 11)
        if mode.isFlat {
            shape.fill(.white.opacity(isCurrent ? 0.18 : isFuture ? 0.04 : 0.1))
        } else {
            Group { if isFuture { Scanlines.empty } else { Color.white } }
                .clipShape(shape)
                .overlay { shape.strokeBorder(isCurrent ? Color.glow : Color(hex: 0xB4BBBF), lineWidth: isCurrent ? 2.5 : 1.5) }
                .shadow(color: isCurrent ? Color.glow.opacity(0.8) : Color(hex: 0x3C505A).opacity(0.18), radius: isCurrent ? 3 : 1, y: isCurrent ? 0 : 1)
        }
    }

    private func draw(in context: inout GraphicsContext, size: CGSize) {
        let gap: CGFloat = 2
        let cell = CGSize(width: (size.width - 6 * gap) / 7, height: (size.height - 5 * gap) / 6)
        let blanks = calendar.leadingBlanks(year: year, month: month)
        for number in 1...calendar.dayCount(year: year, month: month) {
            let index = blanks + number - 1
            let rect = CGRect(x: CGFloat(index % 7) * (cell.width + gap), y: CGFloat(index / 7) * (cell.height + gap), width: cell.width, height: cell.height)
            let day = Day(year: year, month: month, day: number)
            DaySquare.draw(departments(on: day), in: rect, radius: 1, isFuture: day > today, isFlat: mode.isFlat, context: context)
            if day == today {
                context.stroke(Path(rect.insetBy(dx: -1, dy: -1)), with: .color(mode.isFlat ? .white : Color(hex: 0x1F2A30)), lineWidth: 1.5)
            }
        }
    }

    private func departments(on day: Day) -> [Department] {
        let logged = log.departments(on: day)
        return Department.allCases.filter { logged.contains($0) && (filter == nil || filter == $0) }
    }
}

/// A day's square, shared between the departments logged that day.
enum DaySquare {
    static func draw(_ departments: [Department], in rect: CGRect, radius: CGFloat, isFuture: Bool, isFlat: Bool, context: GraphicsContext) {
        var context = context
        let shape = Path(roundedRect: rect, cornerRadius: radius)
        guard !departments.isEmpty else {
            let empty = isFlat ? Color.white.opacity(isFuture ? 0.08 : 0.2) : Color(hex: isFuture ? 0xECEFF0 : 0xD6DCDF)
            context.fill(shape, with: .color(empty))
            return
        }
        context.clip(to: shape)
        for (department, part) in zip(departments, split(rect, into: departments.count)) {
            context.fill(Path(part), with: .color(isFlat ? .white : department.color))
        }
    }

    /// Whole, halves, a half and two quarters, or quarters.
    private static func split(_ rect: CGRect, into count: Int) -> [CGRect] {
        let (left, right) = rect.divided(atDistance: rect.width / 2, from: .minXEdge)
        let (leftTop, leftBottom) = left.divided(atDistance: rect.height / 2, from: .minYEdge)
        let (rightTop, rightBottom) = right.divided(atDistance: rect.height / 2, from: .minYEdge)
        switch count {
        case 1: return [rect]
        case 2: return [left, right]
        case 3: return [left, rightTop, rightBottom]
        default: return [leftTop, rightTop, leftBottom, rightBottom]
        }
    }
}
