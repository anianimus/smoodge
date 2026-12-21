import SwiftUI

extension Color {
    static let soft = Color(hex: 0x5E5E66)
    static let line = Color(hex: 0x8E8E96)
    static let quiet = Color(hex: 0xF3F3F5)
}

/// The full screen and its safe area, measured once per screen.
struct ScreenSize: Equatable {
    var width: CGFloat
    var height: CGFloat
    var top: CGFloat
    var bottom: CGFloat

    init(_ geometry: GeometryProxy) {
        top = geometry.safeAreaInsets.top
        bottom = geometry.safeAreaInsets.bottom
        width = geometry.size.width
        height = geometry.size.height + top + bottom
    }

    /// Space above the first content: the safe area, or a little more on phones with a Home button.
    var contentTop: CGFloat { max(top, 30) }
}

struct PressableStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.94 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

struct BlackButton: View {
    let title: String
    var isSmall = false
    let action: () -> Void
    @ScaledMetric(relativeTo: .body) private var scale: CGFloat = 1

    /// The design's height, or more once larger text needs it.
    static func height(isSmall: Bool = false, scale: CGFloat) -> CGFloat {
        max(isSmall ? 48 : 56, 22 * scale + (isSmall ? 20 : 24))
    }

    var body: some View {
        Button(action: action) {
            Text(title)
                .type(isSmall ? .smallButton : .button)
                .foregroundStyle(.white)
                .padding(.horizontal, 28)
                .frame(maxWidth: isSmall ? nil : .infinity, minHeight: Self.height(isSmall: isSmall, scale: scale))
                .background(.black, in: Capsule(style: .circular))
                .contentShape(.capsule)
        }
        .buttonStyle(PressableStyle())
    }
}

/// A quiet circle with an icon.
struct RoundButton<Icon: View>: View {
    let label: String
    let action: () -> Void
    @ViewBuilder let icon: Icon

    var body: some View {
        Button(action: action) {
            icon
                .frame(width: 44, height: 44)
                .background(Color.quiet, in: .circle)
        }
        .buttonStyle(PressableStyle())
        .accessibilityLabel(label)
    }
}

struct Chevron: View {
    var body: some View {
        Path { path in
            path.move(13.5, 5)
            path.line(7.5, 11)
            path.line(13.5, 17)
        }
        .stroke(.black, style: StrokeStyle(lineWidth: 2.4, lineCap: .round, lineJoin: .round))
        .frame(width: 22, height: 22)
        .accessibilityHidden(true)
    }
}

struct Cross: View {
    var body: some View {
        Path { path in
            path.move(6, 6)
            path.line(16, 16)
            path.move(16, 6)
            path.line(6, 16)
        }
        .stroke(.black, style: StrokeStyle(lineWidth: 2.4, lineCap: .round, lineJoin: .round))
        .frame(width: 22, height: 22)
        .accessibilityHidden(true)
    }
}

struct CalendarIcon: View {
    var body: some View {
        Path { path in
            path.addRoundedRect(in: CGRect(x: 3.5, y: 5, width: 15, height: 13.8), cornerSize: CGSize(width: 4, height: 4))
            path.move(3.5, 10.2)
            path.line(18.5, 10.2)
            path.move(7.6, 2.6)
            path.line(7.6, 5)
            path.move(14.4, 2.6)
            path.line(14.4, 5)
        }
        .stroke(.black, style: StrokeStyle(lineWidth: 2.2, lineCap: .round, lineJoin: .round))
        .frame(width: 22, height: 22)
        .accessibilityHidden(true)
    }
}
