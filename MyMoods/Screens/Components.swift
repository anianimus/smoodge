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
    /// The height of the tab bar with the safe area under it, or 0 on screens without one.
    var bar: CGFloat = 0

    init(_ geometry: GeometryProxy, hasTabBar: Bool = false) {
        top = geometry.safeAreaInsets.top
        bottom = geometry.safeAreaInsets.bottom
        width = geometry.size.width
        height = geometry.size.height + top + bottom
        if hasTabBar { bar = TabBar.height(aboveSafeArea: bottom) }
    }

    /// Space above the first content: the safe area, or a little more on phones with a Home button.
    var contentTop: CGFloat { max(top, 30) }

    /// Space under the last content: the tab bar, or the safe area.
    var contentBottom: CGFloat { bar > 0 ? bar : max(bottom, 12) }

    var withoutTabBar: ScreenSize {
        var screen = self
        screen.bar = 0
        return screen
    }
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

/// A check in the color of the text around it, drawn as far as `drawn` from 0 to 1.
struct Check: View {
    var drawn: CGFloat = 1

    var body: some View {
        Path { path in
            path.move(5.2, 11.6)
            path.line(9.4, 15.8)
            path.line(16.8, 7.2)
        }
        .trim(from: 0, to: drawn)
        .stroke(.foreground, style: StrokeStyle(lineWidth: 2.6, lineCap: .round, lineJoin: .round))
        .frame(width: 22, height: 22)
        .accessibilityHidden(true)
    }
}

/// An arrow that leaves its box.
struct ShareIcon: View {
    var body: some View {
        Path { path in
            path.move(11, 13)
            path.line(11, 2.8)
            path.move(7.3, 6.3)
            path.line(11, 2.6)
            path.line(14.7, 6.3)
            path.move(7, 9.8)
            path.line(4.6, 9.8)
            path.line(4.6, 19)
            path.line(17.4, 19)
            path.line(17.4, 9.8)
            path.line(15, 9.8)
        }
        .stroke(.black, style: StrokeStyle(lineWidth: 2.2, lineCap: .round, lineJoin: .round))
        .frame(width: 22, height: 22)
        .accessibilityHidden(true)
    }
}

/// The two controls of the settings.
struct SlidersIcon: View {
    var body: some View {
        Path { path in
            path.move(3, 7)
            path.line(10.6, 7)
            path.move(16.4, 7)
            path.line(19, 7)
            path.circle(13.5, 7, 2.9)
            path.move(3, 15)
            path.line(5.6, 15)
            path.move(11.4, 15)
            path.line(19, 15)
            path.circle(8.5, 15, 2.9)
        }
        .stroke(.black, style: StrokeStyle(lineWidth: 2.2, lineCap: .round, lineJoin: .round))
        .frame(width: 22, height: 22)
        .accessibilityHidden(true)
    }
}

/// A smiling face in the color of the text around it.
struct FaceIcon: View {
    var body: some View {
        Path { path in
            path.circle(11, 11, 8.3)
            path.move(8.2, 8.7)
            path.line(8.2, 9.3)
            path.move(13.8, 8.7)
            path.line(13.8, 9.3)
            path.move(7.6, 13)
            path.quad(11, 16.2, 14.4, 13)
        }
        .stroke(.foreground, style: StrokeStyle(lineWidth: 2.2, lineCap: .round, lineJoin: .round))
        .frame(width: 22, height: 22)
        .accessibilityHidden(true)
    }
}

/// A calendar page in the color of the text around it.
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
        .stroke(.foreground, style: StrokeStyle(lineWidth: 2.2, lineCap: .round, lineJoin: .round))
        .frame(width: 22, height: 22)
        .accessibilityHidden(true)
    }
}
