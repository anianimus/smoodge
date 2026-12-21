import SwiftUI

/// The two tabs at the bottom. It covers whatever scrolls under it.
struct TabBar: View {
    let isCalendar: Bool
    let height: CGFloat
    let onDay: () -> Void
    let onCalendar: () -> Void

    nonisolated private static let content: CGFloat = 50

    /// The tabs and the space under them, which phones with a Home button need too.
    nonisolated static func height(aboveSafeArea bottom: CGFloat) -> CGFloat { content + max(bottom, 6) }

    var body: some View {
        HStack(spacing: 0) {
            tab("Day", isSelected: !isCalendar, action: onDay) { FaceIcon() }
                .accessibilityIdentifier("tab-day")
            tab("Calendar", isSelected: isCalendar, action: onCalendar) { CalendarIcon() }
                .accessibilityIdentifier("tab-calendar")
        }
        .frame(height: height, alignment: .top)
        .background(.white)
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isTabBar)
    }

    private func tab(_ title: String, isSelected: Bool, action: @escaping () -> Void,
                     @ViewBuilder icon: () -> some View) -> some View {
        let icon = icon()
        return Button(action: action) {
            VStack(spacing: 2) {
                icon
                Text(title).type(.tab).lineLimit(1)
            }
            // The bar keeps its height. Larger text shows in the large content viewer instead.
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
            .foregroundStyle(isSelected ? .black : Color.soft)
            .frame(maxWidth: .infinity)
            .frame(height: Self.content)
            .contentShape(.rect)
        }
        .buttonStyle(PressableStyle())
        .accessibilityLabel(title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityShowsLargeContentViewer {
            icon
            Text(title)
        }
    }
}

/// Everything above the tab bar, and as far as a flight goes on the other sides.
struct AboveTabBar: Shape {
    let bar: CGFloat

    func path(in rect: CGRect) -> Path {
        let far: CGFloat = 1000
        return Path(CGRect(x: rect.minX - far, y: rect.minY - far, width: rect.width + 2 * far,
                           height: rect.height + far - bar))
    }
}
