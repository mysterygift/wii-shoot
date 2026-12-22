import SwiftUI
import WidgetKit

/// Today's departments, one tap each. The medium widget, and the top of the app.
struct LogPanel: View {
    let today: Set<Department>
    @Environment(\.widgetRenderingMode) private var mode

    var body: some View {
        VStack(spacing: 0) {
            header
            Grid(horizontalSpacing: 9, verticalSpacing: 9) {
                GridRow { button(.producing); button(.lighting) }
                GridRow { button(.cinematography); button(.colour) }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .frame(maxHeight: .infinity)
            .background { if !mode.isFlat { SwoopBackground() } }
        }
    }

    private func button(_ department: Department) -> some View {
        Button(intent: ToggleDepartmentIntent(department)) {
            DepartmentLabel(department: department, isOn: today.contains(department))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(today.contains(department) ? .isSelected : [])
    }

    private var header: some View {
        HStack {
            Text("Today’s filming")
                .foregroundStyle(.white)
                .padding(.leading, 18)
                .padding(.trailing, 30)
                .frame(height: 23)
                .background {
                    if !mode.isFlat {
                        TabShape().fill(LinearGradient(colors: [Color(hex: 0x858B8F), Color(hex: 0x6A7074)], startPoint: .top, endPoint: .bottom))
                    }
                }
            Spacer()
            Text(today.isEmpty ? "Tap what you did" : "\(today.count) logged")
                .foregroundStyle(mode.isFlat ? .white : Color.deepBlue)
                .padding(.trailing, 18)
        }
        .font(.rounded(13))
        .lineLimit(1)
        .padding(.top, 6)
        .frame(height: 31, alignment: .top)
        .background(mode.isFlat ? Color.clear : Color(hex: 0xF7F8F8))
    }

    private struct TabShape: Shape {
        func path(in rect: CGRect) -> Path {
            Path { path in
                path.move(to: .zero)
                path.addLine(to: CGPoint(x: rect.maxX - 18, y: 0))
                path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
                path.addLine(to: CGPoint(x: 0, y: rect.maxY))
                path.closeSubpath()
            }
        }
    }
}
