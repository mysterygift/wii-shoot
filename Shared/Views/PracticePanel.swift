import SwiftUI
import WidgetKit

/// Today's exercise. Tapping it logs its department. The small widget, and part of the app.
struct PracticePanel: View {
    let log: FilmingLog
    let today: Day
    @Environment(\.widgetRenderingMode) private var mode
    private let calendar = Calendar.filming

    var body: some View {
        let practice = Practice.forDay(today, calendar: calendar)
        let isDone = log.departments(on: today).contains(practice.department)
        let active = log.lastWeek(today: today, calendar: calendar).filter(\.active).count
        Button(intent: ToggleDepartmentIntent(practice.department)) {
            GeometryReader { proxy in
                // Laid out at 158 points and scaled to the widget's real size.
                let scale = min(proxy.size.width, proxy.size.height) / 158
                ZStack(alignment: .topLeading) {
                    if !mode.isFlat { PracticeScene(department: practice.department) }
                    Text(practice.department.name)
                        .font(.rounded(13 * scale, .heavy)).italic()
                        .foregroundStyle(mode.isFlat ? .white : Color(hex: 0x17603A))
                        .offset(x: 14 * scale, y: 11 * scale)
                    check(isDone, scale: scale).offset(x: 13 * scale, y: 34 * scale)
                    week(active, scale: scale).offset(x: 12 * scale, y: 83 * scale)
                    Text(isDone ? "Logged. New practice tomorrow." : practice.line)
                        .font(.rounded(13 * scale, .heavy))
                        .foregroundStyle(mode.isFlat ? .white : Color(hex: 0x1D4A2A))
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                        .frame(width: 132 * scale, height: 36 * scale, alignment: .topLeading)
                        .offset(x: 14 * scale, y: 111 * scale)
                }
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(practice.department.name) practice. \(practice.line)")
        .accessibilityValue("\(isDone ? "Logged" : "Not logged"). \(active) of the last 7 days")
        .accessibilityAddTraits(.isButton)
    }

    private func check(_ isDone: Bool, scale: CGFloat) -> some View {
        Image(systemName: "checkmark")
            .font(.system(size: 17 * scale, weight: .heavy))
            .foregroundStyle(isDone ? .white : mode.isFlat ? .white.opacity(0.5) : Color(hex: 0xB9D9AB))
            .frame(width: 38 * scale, height: 38 * scale)
            .background {
                if mode.isFlat {
                    Circle().fill(.white.opacity(isDone ? 0.35 : 0.1))
                } else {
                    Circle().fill(isDone ? Color(hex: 0xF0600F) : .white)
                        .overlay { Circle().strokeBorder(Color(hex: isDone ? 0xC24400 : 0x6FAE52), lineWidth: 2.5) }
                        .shadow(color: Color(hex: 0x1E5028).opacity(0.3), radius: 1.5, y: 2)
                }
            }
    }

    private func week(_ active: Int, scale: CGFloat) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            Text("\(active)").font(.rounded(15 * scale, .heavy)).foregroundStyle(mode.isFlat ? .white : Color(hex: 0xC24400))
            Text("/7").font(.rounded(13 * scale, .heavy)).foregroundStyle(mode.isFlat ? .white : Color(hex: 0x33443A))
        }
        .padding(.horizontal, 6 * scale)
        .background(mode.isFlat ? Color.clear : .white, in: .capsule)
    }
}

/// A bright studio with the day's kit on a stand. Drawn on a 158 × 158 grid.
private struct PracticeScene: View {
    let department: Department

    var body: some View {
        Canvas { context, size in
            context.scaleBy(x: size.width / 158, y: size.height / 158)
            room(&context)
            // The kit is drawn with its feet at (97, 99), then set down on the mat.
            context.translateBy(x: 14.5, y: 15.8)
            context.scaleBy(x: 0.84, y: 0.84)
            stand(&context)
            switch department {
            case .producing: clipboard(&context)
            case .lighting: lamp(&context)
            case .cinematography: camera(&context)
            case .colour: monitor(&context)
            }
        }
        .accessibilityHidden(true)
    }

    private let steel = Color(hex: 0x59676B)
    private let edge = Color(hex: 0xAAB6B9)

    private func room(_ context: inout GraphicsContext) {
        context.fill(Path(CGRect(x: 0, y: 0, width: 158, height: 84)), with: .color(Color(hex: 0xC4ECB4)))
        for y in stride(from: 6.5, to: 84, by: 8) {
            context.fill(Path(CGRect(x: 0, y: y, width: 158, height: 3)), with: .color(Color(hex: 0xDCF6D1)))
        }
        context.fill(Path(CGRect(x: 0, y: 84, width: 158, height: 74)), with: .color(Color(hex: 0xF1F9EC)))
        context.fill(Path(CGRect(x: 0, y: 83, width: 158, height: 2)), with: .color(Color(hex: 0x9FD48A)))
        context.fill(polygon((52, 88), (140, 88), (158, 106), (34, 106)), with: .color(Color(hex: 0x86CF5E)))
        context.fill(Path(CGRect(x: 34, y: 106, width: 124, height: 3)), with: .color(Color(hex: 0x63AD3E)))
    }

    private func stand(_ context: inout GraphicsContext) {
        context.fill(Path(ellipseIn: CGRect(x: 63, y: 94, width: 68, height: 10)), with: .color(Color(hex: 0x4F9A30).opacity(0.55)))
        for x in [74.0, 97, 120] {
            line(&context, (97, 62), (x, x == 97 ? 96 : 99), steel, 4)
        }
        context.fill(Path(CGRect(x: 89, y: 56, width: 16, height: 8)), with: .color(steel))
    }

    private func camera(_ context: inout GraphicsContext) {
        for x in [86.0, 106] {
            plate(&context, Path(ellipseIn: CGRect(x: x - 9, y: 16, width: 18, height: 18)))
            context.fill(Path(ellipseIn: CGRect(x: x - 3, y: 22, width: 6, height: 6)), with: .color(edge))
        }
        context.fill(polygon((116, 41), (130, 35), (130, 55), (116, 49)), with: .color(Color(hex: 0x6D7B7F)))
        plate(&context, Path(roundedRect: CGRect(x: 75, y: 33, width: 42, height: 24), cornerRadius: 5))
        context.fill(Path(ellipseIn: CGRect(x: 80.5, y: 38.5, width: 5, height: 5)), with: .color(Color(hex: 0xF0600F)))
    }

    private func lamp(_ context: inout GraphicsContext) {
        context.fill(polygon((116, 30), (158, 14), (158, 78), (116, 52)), with: .color(Color(hex: 0xFFE9A0).opacity(0.75)))
        plate(&context, Path(roundedRect: CGRect(x: 76, y: 26, width: 34, height: 31), cornerRadius: 8))
        for y in [34.0, 41, 48] { line(&context, (83, y), (94, y), edge, 2) }
        context.fill(Path(roundedRect: CGRect(x: 108, y: 28, width: 8, height: 27), cornerRadius: 2), with: .color(Department.lighting.color))
        line(&context, (114, 27), (125, 17), steel, 3.5)
        line(&context, (114, 56), (125, 65), steel, 3.5)
    }

    private func clipboard(_ context: inout GraphicsContext) {
        context.fill(Path(roundedRect: CGRect(x: 74, y: 12, width: 46, height: 48), cornerRadius: 5), with: .color(Department.producing.color))
        context.fill(Path(CGRect(x: 79, y: 19, width: 36, height: 36)), with: .color(.white))
        for y in [27.0, 36, 45] {
            context.fill(Path(ellipseIn: CGRect(x: 83, y: y - 2.5, width: 5, height: 5)), with: .color(Color(hex: 0xF0600F)))
            line(&context, (92, y), (110, y), edge, 3)
        }
        context.fill(Path(roundedRect: CGRect(x: 87, y: 8, width: 20, height: 9), cornerRadius: 3), with: .color(steel))
    }

    private func monitor(_ context: inout GraphicsContext) {
        context.fill(Path(roundedRect: CGRect(x: 66, y: 18, width: 62, height: 40), cornerRadius: 5), with: .color(steel))
        let bars: [UInt32] = [0xF2F2F2, 0xF2D13C, 0x3EC4D6, 0x5CC24A, 0xC94FC0, 0xE23D4D, 0x2F55C8]
        for (index, bar) in bars.enumerated() {
            context.fill(Path(CGRect(x: 70 + Double(index) * 54 / 7, y: 22, width: 54 / 7 + 0.3, height: 32)), with: .color(Color(hex: bar)))
        }
    }

    private func plate(_ context: inout GraphicsContext, _ path: Path) {
        context.fill(path, with: .color(.white))
        context.stroke(path, with: .color(edge), lineWidth: 1.5)
    }

    private func line(_ context: inout GraphicsContext, _ start: (Double, Double), _ end: (Double, Double), _ color: Color, _ width: CGFloat) {
        let path = Path { $0.move(to: CGPoint(x: start.0, y: start.1)); $0.addLine(to: CGPoint(x: end.0, y: end.1)) }
        context.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: width, lineCap: .round))
    }

    private func polygon(_ points: (Double, Double)...) -> Path {
        Path { path in
            path.addLines(points.map { CGPoint(x: $0.0, y: $0.1) })
            path.closeSubpath()
        }
    }
}
