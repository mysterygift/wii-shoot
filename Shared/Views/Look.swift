import SwiftUI
import WidgetKit

extension Color {
    init(hex: UInt32) {
        self.init(.sRGB, red: Double(hex >> 16 & 0xFF) / 255, green: Double(hex >> 8 & 0xFF) / 255, blue: Double(hex & 0xFF) / 255)
    }

    static let ink = Color(hex: 0x2B3135)
    static let inkSoft = Color(hex: 0x4B565C)
    static let deepBlue = Color(hex: 0x0A6A92)
    static let glow = Color(hex: 0x35BDE8)
}

extension Department {
    var color: Color {
        switch self {
        case .producing: Color(hex: 0x5B3FA8)
        case .lighting: Color(hex: 0xF7B500)
        case .cinematography: Color(hex: 0x1288C4)
        case .colour: Color(hex: 0xE23D6D)
        }
    }

    /// Reads on top of `color`.
    var symbolColor: Color { self == .lighting ? Color(hex: 0x3D2C00) : .white }

    var symbol: String {
        switch self {
        case .producing: "list.clipboard.fill"
        case .lighting: "lightbulb.fill"
        case .cinematography: "video.fill"
        case .colour: "circle.righthalf.filled"
        }
    }
}

extension WidgetRenderingMode {
    /// Tinted Home Screens and the Lock Screen drop our colours, so views draw in white on clear.
    var isFlat: Bool { self != .fullColor }
}

extension Font {
    static func rounded(_ size: CGFloat, _ weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }
}

/// The department's icon on its colour. Doubles as the key for the year grid.
struct DepartmentChip: View {
    let department: Department
    var size: CGFloat = 28
    @Environment(\.widgetRenderingMode) private var mode

    var body: some View {
        Image(systemName: department.symbol)
            .font(.system(size: size * 0.54, weight: .semibold))
            .foregroundStyle(mode.isFlat ? .white : department.symbolColor)
            .frame(width: size, height: size)
            .background(mode.isFlat ? Color.white.opacity(0.2) : department.color, in: .rect(cornerRadius: size * 0.25))
            .accessibilityLabel(department.name)
    }
}

/// The glossy department button. Wrap it in a Button.
struct DepartmentLabel: View {
    let department: Department
    let isOn: Bool
    @Environment(\.widgetRenderingMode) private var mode

    var body: some View {
        HStack(spacing: 8) {
            DepartmentChip(department: department)
            Text(department.name)
                .font(.rounded(14))
                .foregroundStyle(mode.isFlat ? .white : Color.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            Spacer(minLength: 0)
        }
        .padding(.leading, 8)
        .padding(.trailing, 5)
        .frame(maxWidth: .infinity, minHeight: 44, maxHeight: .infinity)
        .background { gloss }
        .overlay { if isOn { FocusBrackets().padding(-3) } }
        .contentShape(.rect)
    }

    @ViewBuilder private var gloss: some View {
        let shape = RoundedRectangle(cornerRadius: 9)
        if mode.isFlat {
            shape.fill(.white.opacity(isOn ? 0.3 : 0.12))
        } else {
            shape
                .fill(LinearGradient(stops: isOn ? Self.onStops : Self.offStops, startPoint: .top, endPoint: .bottom))
                .overlay { shape.inset(by: 1.5).stroke(.white.opacity(0.75), lineWidth: 1.5) }
                .overlay { shape.strokeBorder(Color(hex: isOn ? 0x0F6F96 : 0x7D929B), lineWidth: 1.5) }
                .shadow(color: Color(hex: 0x002D46).opacity(0.35), radius: 1.5, y: 2)
        }
    }

    private static let offStops: [Gradient.Stop] = [
        .init(color: .white, location: 0), .init(color: Color(hex: 0xEAF1F3), location: 0.48),
        .init(color: Color(hex: 0xD6E2E6), location: 0.5), .init(color: Color(hex: 0xEEF5F6), location: 1),
    ]
    private static let onStops: [Gradient.Stop] = [
        .init(color: Color(hex: 0xD4F7FB), location: 0), .init(color: Color(hex: 0x8FE2EC), location: 0.48),
        .init(color: Color(hex: 0x6ED3E2), location: 0.5), .init(color: Color(hex: 0xA5ECF2), location: 1),
    ]
}

/// Viewfinder corners around whatever is selected.
struct FocusBrackets: View {
    @Environment(\.widgetRenderingMode) private var mode

    var body: some View {
        ZStack {
            if !mode.isFlat {
                BracketShape().stroke(Color(hex: 0x0B3F58), style: StrokeStyle(lineWidth: 4, lineCap: .round))
            }
            BracketShape().stroke(.white, style: StrokeStyle(lineWidth: 2, lineCap: .round))
        }
        .accessibilityHidden(true)
    }

    private struct BracketShape: Shape {
        func path(in rect: CGRect) -> Path {
            let radius: CGFloat = 8, arm: CGFloat = 14
            var path = Path()
            // Each corner: start on one side, round the corner, end on the other side.
            for (x, y, dx, dy) in [(rect.minX, rect.minY, 1.0, 1.0), (rect.maxX, rect.minY, -1, 1),
                                   (rect.maxX, rect.maxY, -1, -1), (rect.minX, rect.maxY, 1, -1)] {
                path.move(to: CGPoint(x: x, y: y + arm * dy))
                path.addLine(to: CGPoint(x: x, y: y + radius * dy))
                path.addQuadCurve(to: CGPoint(x: x + radius * dx, y: y), control: CGPoint(x: x, y: y))
                path.addLine(to: CGPoint(x: x + arm * dx, y: y))
            }
            return path
        }
    }
}

/// Blue ground with pale sweeps, behind the log panel and the app.
struct SwoopBackground: View {
    var top = Color(hex: 0x1B7FB0)
    var bottom = Color(hex: 0x58BBDD)

    var body: some View {
        Canvas { context, size in
            context.fill(Path(CGRect(origin: .zero, size: size)),
                         with: .linearGradient(Gradient(colors: [top, bottom]), startPoint: .zero, endPoint: CGPoint(x: 0, y: size.height)))
            func sweep(_ start: CGFloat, _ end: CGFloat, _ depth: CGFloat, _ opacity: Double) {
                func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x * size.width, y: y * size.height) }
                var path = Path()
                path.move(to: point(-0.05, start))
                path.addCurve(to: point(1.05, end), control1: point(0.3, start - 0.25), control2: point(0.7, end + 0.2))
                path.addLine(to: point(1.05, end + depth))
                path.addCurve(to: point(-0.05, start + depth * 1.2), control1: point(0.7, end + depth + 0.2), control2: point(0.3, start + depth - 0.2))
                path.closeSubpath()
                context.fill(path, with: .color(.white.opacity(opacity)))
            }
            sweep(0.5, 0.06, 0.16, 0.10)
            sweep(0.85, 0.48, 0.1, 0.13)
        }
        .accessibilityHidden(true)
    }
}

/// Fine horizontal lines, like a menu on an old television.
struct Scanlines: View {
    let base: Color
    let line: Color

    var body: some View {
        Canvas { context, size in
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(base))
            for y in stride(from: 2, to: size.height, by: 4) {
                context.fill(Path(CGRect(x: 0, y: y, width: size.width, height: 2)), with: .color(line))
            }
        }
        .accessibilityHidden(true)
    }

    static let menu = Scanlines(base: Color(hex: 0xF8F9F9), line: Color(hex: 0xEFF1F2))
    static let empty = Scanlines(base: Color(hex: 0xDDE1E3), line: Color(hex: 0xD3D8DA))
}

/// A number in seven-segment digits.
struct SegmentNumber: View {
    let value: Int
    var height: CGFloat = 24
    var color = Color(hex: 0x5B666C)

    var body: some View {
        let digits = String(value).compactMap(\.wholeNumberValue)
        HStack(spacing: height * 0.21) {
            ForEach(Array(digits.enumerated()), id: \.offset) { _, digit in
                Digit(digit: digit)
                    .stroke(color, style: StrokeStyle(lineWidth: height * 0.108, lineCap: .round))
                    .frame(width: height * 0.54, height: height)
            }
        }
        .accessibilityElement()
        .accessibilityLabel("\(value)")
    }

    private struct Digit: Shape {
        let digit: Int
        private static let lit = ["abcdef", "bc", "abged", "abgcd", "fgbc", "afgcd", "afgedc", "abc", "abcdefg", "abcdfg"]

        func path(in rect: CGRect) -> Path {
            // Drawn on a 12 × 24 grid.
            let segments: [Character: (CGPoint, CGPoint)] = [
                "a": (CGPoint(x: 3, y: 2), CGPoint(x: 9, y: 2)), "b": (CGPoint(x: 11, y: 4), CGPoint(x: 11, y: 10)),
                "c": (CGPoint(x: 11, y: 14), CGPoint(x: 11, y: 20)), "d": (CGPoint(x: 3, y: 22), CGPoint(x: 9, y: 22)),
                "e": (CGPoint(x: 1, y: 14), CGPoint(x: 1, y: 20)), "f": (CGPoint(x: 1, y: 4), CGPoint(x: 1, y: 10)),
                "g": (CGPoint(x: 3, y: 12), CGPoint(x: 9, y: 12)),
            ]
            var path = Path()
            for key in Self.lit[digit] {
                guard let (start, end) = segments[key] else { continue }
                path.move(to: start)
                path.addLine(to: end)
            }
            return path.applying(CGAffineTransform(scaleX: rect.width / 12, y: rect.height / 24))
        }
    }
}
