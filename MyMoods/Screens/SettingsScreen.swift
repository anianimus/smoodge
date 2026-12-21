import SwiftUI
import UIKit

/// The daily reminder: its switch and time, or the way to iPhone Settings when iOS refuses notifications.
struct SettingsScreen: View {
    let reminder: Reminder
    let screen: ScreenSize
    let onClose: () -> Void

    @State private var isChoosingTime = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.openURL) private var openURL

    private var isRefused: Bool { reminder.permission == .refused }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header
                Group {
                    if isRefused {
                        refused.transition(.opacity)
                    } else {
                        options.transition(.opacity)
                    }
                }
                .padding(.top, 28)
            }
            .padding(.horizontal, 20)
            .padding(.top, screen.contentTop)
            .padding(.bottom, screen.contentBottom + 8)
            .frame(maxWidth: .infinity, minHeight: screen.height, alignment: .topLeading)
            .animation(motion, value: reminder.isOn)
            .animation(motion, value: isRefused)
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
        .accessibilityAction(.escape, onClose)
        .onChange(of: reminder.isOn) { _, isOn in
            if !isOn { isChoosingTime = false }
        }
    }

    private var motion: Animation? { reduceMotion ? nil : Flight.animation }

    private var header: some View {
        HStack(alignment: .top, spacing: 12) {
            TitleText("Settings", .big)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("settings-title")
                .frame(maxWidth: .infinity, alignment: .leading)
            RoundButton(label: "Close settings", action: onClose) { Cross() }
                .accessibilityIdentifier("close-settings")
                // Centered on the title's first line without making it taller.
                .padding(.vertical, -4)
        }
    }

    private var options: some View {
        VStack(alignment: .leading, spacing: 0) {
            reminderRow
            if reminder.isOn {
                TimeRow(reminder: reminder, isOpen: isChoosingTime) {
                    withAnimation(motion) { isChoosingTime.toggle() }
                }
                .padding(.top, 20)
                .transition(.opacity)
                if isChoosingTime {
                    TimeWheel(reminder: reminder)
                        .padding(.top, 12)
                        .transition(.opacity)
                }
            }
        }
    }

    private var reminderRow: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text("Daily reminder").type(.label)
                Text("Only on days you have not saved yet.")
                    .type(.sub)
                    .foregroundStyle(Color.soft)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 12)
            // The switch says the same.
            .accessibilityHidden(true)
            Toggle("Daily reminder", isOn: isOn)
                .toggleStyle(SwitchStyle())
                .accessibilityHint("Only on days you have not saved yet.")
                .accessibilityIdentifier("reminder-switch")
        }
    }

    private var isOn: Binding<Bool> {
        Binding { reminder.isOn } set: { isOn in
            if isOn { Task { await reminder.turnOn() } } else { reminder.turnOff() }
        }
    }

    private var refused: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Notifications are off for My\u{A0}Moods")
                .type(.label)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("reminder-refused")
            BlackButton(title: "Open iPhone Settings", isSmall: true) {
                // With notifications allowed there, the reminder is on when the user comes back.
                reminder.want()
                if let url = URL(string: UIApplication.openNotificationSettingsURLString) { openURL(url) }
            }
            .accessibilityIdentifier("open-iphone-settings")
        }
        .padding(.top, 4)
    }
}

/// "Time" and a pill that opens the wheel.
private struct TimeRow: View {
    let reminder: Reminder
    let isOpen: Bool
    let action: () -> Void
    private let clock = WheelClock()

    var body: some View {
        let time = clock.text(hour: reminder.choice.hour, minute: reminder.choice.minute)
        HStack(spacing: 12) {
            Text("Time")
                .type(.label)
                .accessibilityHidden(true)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button(action: action) {
                Text(time)
                    .type(.pill)
                    .lineLimit(1)
                    .foregroundStyle(isOpen ? .white : .black)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(isOpen ? .black : Color.quiet, in: Capsule(style: .circular))
                    .frame(minHeight: 44)
                    .contentShape(.rect)
            }
            .buttonStyle(PressableStyle())
            .fixedSize()
            .accessibilityLabel("Reminder time")
            .accessibilityValue(time)
            .accessibilityHint(isOpen ? "Hides the wheel" : "Shows a wheel to change it")
            .accessibilityIdentifier("reminder-time")
        }
    }
}

/// A black and white switch.
private struct SwitchStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        let isOn = configuration.isOn
        Button { configuration.isOn.toggle() } label: {
            Capsule(style: .circular)
                .fill(isOn ? .black : .white)
                .strokeBorder(isOn ? .black : Color.line, lineWidth: 2)
                .frame(width: 52, height: 32)
                .overlay(alignment: .leading) {
                    Circle()
                        .fill(isOn ? .white : Color.line)
                        .frame(width: 20, height: 20)
                        .scaleEffect(isOn ? 1.2 : 1)
                        .offset(x: isOn ? 26 : 6)
                }
                .frame(height: 44)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityRepresentation {
            Toggle(isOn: configuration.$isOn) { configuration.label }.toggleStyle(.switch)
        }
    }
}
