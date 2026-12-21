import SwiftUI

/// The reminder's hour and minute as columns to turn, in the user's clock.
struct TimeWheel: View {
    let reminder: Reminder
    private let clock = WheelClock()

    var body: some View {
        let hour = reminder.choice.hour, minute = reminder.choice.minute
        HStack(spacing: 0) {
            WheelColumn(name: "Hour", values: clock.hours, selected: clock.row(ofHour: hour)) {
                reminder.setTime(hour: clock.hour(atRow: $0, current: reminder.choice.hour), minute: reminder.choice.minute)
            }
            .accessibilityIdentifier("reminder-hour")
            Text(":")
                .type(.wheel)
                .offset(y: -1.5)
                .accessibilityHidden(true)
            WheelColumn(name: "Minute", values: clock.minutes, selected: minute / WheelClock.minuteStep) {
                reminder.setTime(hour: reminder.choice.hour, minute: $0 * WheelClock.minuteStep)
            }
            .accessibilityIdentifier("reminder-minute")
            if clock.hasPeriods {
                WheelColumn(name: "AM or PM", values: clock.periods, selected: hour / 12, wraps: false) {
                    reminder.setTime(hour: clock.hour(reminder.choice.hour, inPeriod: $0), minute: reminder.choice.minute)
                }
                .accessibilityIdentifier("reminder-period")
            }
        }
        .frame(maxWidth: .infinity)
        .background { WheelBand() }
        // The columns share one line, so the text stops growing where the day row's does.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }
}

/// The quiet band behind the chosen row.
private struct WheelBand: View {
    @ScaledMetric(relativeTo: .body) private var scale: CGFloat = 1

    var body: some View {
        Capsule(style: .circular)
            .fill(Color.quiet)
            .frame(height: WheelColumn.row(scale: scale))
    }
}

/// One column. The row in the middle is the chosen one.
private struct WheelColumn: View {
    let name: String
    let values: [String]
    let wraps: Bool
    let onChange: (Int) -> Void

    /// The row in the middle, kept up to date by the scroll view.
    @State private var middle: Int?
    @ScaledMetric(relativeTo: .body) private var scale: CGFloat = 1
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Turns of the values above and below the first one, more than anybody scrolls.
    private static let turns = 100

    static func row(scale: CGFloat) -> CGFloat { 44 * max(1, scale) }

    init(name: String, values: [String], selected: Int, wraps: Bool = true, onChange: @escaping (Int) -> Void) {
        self.name = name
        self.values = values
        self.wraps = wraps
        self.onChange = onChange
        _middle = State(initialValue: selected + (wraps ? Self.turns * values.count : 0))
    }

    private var rows: Range<Int> { 0..<values.count * (wraps ? 2 * Self.turns : 1) }
    /// Five rows show at once, so a column that ends has two empty ones on each side.
    private var shownRows: Range<Int> { wraps ? rows : -2..<rows.count + 2 }
    private var chosen: Int { middle ?? 0 }

    var body: some View {
        let height = Self.row(scale: scale)
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(shownRows, id: \.self) { row in
                    Text(rows.contains(row) ? values[row % values.count] : "")
                        .type(.wheel)
                        .lineLimit(1)
                        .foregroundStyle(color(of: row))
                        .frame(maxWidth: .infinity)
                        .frame(height: height)
                        .visualEffect { content, geometry in
                            let away = abs(geometry.frame(in: .scrollView).midY - 2.5 * height) / height
                            return content.scaleEffect(1 - min(away, 3) * 0.09)
                        }
                        .contentShape(.rect)
                        .onTapGesture { turn(to: row) }
                }
            }
            .scrollTargetLayout()
        }
        .scrollTargetBehavior(.viewAligned)
        .scrollPosition(id: $middle, anchor: .center)
        .scrollIndicators(.hidden)
        .frame(maxWidth: 104 * max(1, scale))
        .frame(height: 5 * height)
        .onChange(of: middle) { _, row in
            if let row, rows.contains(row) { onChange(row % values.count) }
        }
        .sensoryFeedback(.selection, trigger: middle)
        .accessibilityElement()
        .accessibilityLabel(name)
        .accessibilityValue(values[chosen % values.count])
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: turn(to: chosen + 1)
            case .decrement: turn(to: chosen - 1)
            @unknown default: break
            }
        }
    }

    private func color(of row: Int) -> Color {
        switch abs(row - chosen) {
        case 0: .black
        case 1: .soft
        default: .line
        }
    }

    private func turn(to row: Int) {
        guard rows.contains(row) else { return }
        withAnimation(reduceMotion ? nil : Flight.animation) { middle = row }
    }
}
