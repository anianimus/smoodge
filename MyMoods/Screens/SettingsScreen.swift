import SwiftUI
import UIKit

/// One card per setting. The daily reminder's card unfolds to choose a time and folds up once that is saved.
struct SettingsScreen: View {
    let diary: Diary
    let reminder: Reminder
    let screen: ScreenSize
    let onClose: () -> Void

    /// True while the wheel is open. What it shows only counts once it is saved.
    @State private var isChoosing = false
    @State private var hour = 0
    @State private var minute = 0
    @State private var isSaving = false
    @State private var saves = 0
    @FocusState private var isNaming: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.openURL) private var openURL
    private let clock = WheelClock()

    private var isRefused: Bool { reminder.permission == .refused }
    private var hasKeyboard: Bool { screen.bottom > 150 }

    var body: some View {
        ScrollViewReader { reader in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    header
                    reminderCard
                        .padding(.top, 28)
                    NamesCard(diary: diary, isTyping: $isNaming)
                        .padding(.vertical, 12)
                        .id("names")
                    ExportCard(entries: diary.entries, today: diary.today, names: diary.names)
                }
                .padding(.horizontal, 20)
                .padding(.top, screen.contentTop)
                .padding(.bottom, hasKeyboard ? 12 : screen.contentBottom + 8)
                .frame(maxWidth: .infinity, minHeight: screen.height, alignment: .topLeading)
                .animation(motion, value: isChoosing)
                .animation(motion, value: reminder.isOn)
                .animation(motion, value: isRefused)
            }
            .onChange(of: hasKeyboard) { _, isUp in
                // The whole card stays above the keyboard, with the bar for the next name.
                if isUp { withAnimation(motion) { reader.scrollTo("names", anchor: .bottom) } }
            }
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
        .scrollDismissesKeyboard(.interactively)
        .accessibilityAction(.escape, onClose)
        .sensoryFeedback(.success, trigger: saves)
        .onChange(of: isRefused) { isChoosing = false }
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

    private var reminderCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            if isRefused {
                refused.transition(.opacity)
            } else {
                reminderRow.transition(.opacity)
                if isChoosing {
                    chooser.transition(.opacity)
                } else if reminder.isOn {
                    SavedTime(time: clock.text(hour: reminder.choice.hour, minute: reminder.choice.minute),
                              isNew: saves > 0, onChange: choose)
                        .padding(.top, 20)
                        .transition(.opacity)
                }
            }
        }
        .settingsCard()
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

    private var chooser: some View {
        VStack(spacing: 14) {
            TimeWheel(hour: $hour, minute: $minute)
            BlackButton(title: "Save reminder", action: save)
                .accessibilityIdentifier("save-reminder")
        }
        .padding(.top, 14)
    }

    /// The switch opens the wheel. The reminder itself is on once its time is saved.
    private var isOn: Binding<Bool> {
        Binding { isChoosing || reminder.isOn } set: { isOn in
            if isOn {
                choose()
            } else {
                isChoosing = false
                reminder.turnOff()
            }
        }
    }

    private func choose() {
        hour = reminder.choice.hour
        minute = reminder.choice.minute
        isChoosing = true
    }

    private func save() {
        guard !isSaving else { return }
        isSaving = true
        Task {
            await reminder.save(hour: hour, minute: minute)
            isSaving = false
            isChoosing = false
            guard reminder.isOn else { return }
            saves += 1
            let time = clock.text(hour: reminder.choice.hour, minute: reminder.choice.minute)
            AccessibilityNotification.Announcement("Reminder saved for \(time)").post()
        }
    }

    private var refused: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Notifications are off for Smoodge")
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

extension View {
    /// The quiet block around one setting.
    func settingsCard() -> some View {
        padding(.horizontal, 20)
            .padding(.top, 14)
            .padding(.bottom, 18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.quiet)
            // Whatever fades out stays inside the card while that folds.
            .clipShape(.rect(cornerRadius: 28, style: .circular))
    }
}

/// The time that is saved and a way to change it.
private struct SavedTime: View {
    let time: String
    /// True right after saving, which draws the check.
    let isNew: Bool
    let onChange: () -> Void

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) {
                result
                Spacer(minLength: 0)
                change
            }
            // Narrow screens and large text.
            VStack(alignment: .leading, spacing: 10) {
                result.minimumScaleFactor(0.5)
                change
            }
        }
    }

    private var result: some View {
        HStack(spacing: 12) {
            SavedBadge(isNew: isNew)
            Text(time)
                .type(.phrase)
                .lineLimit(1)
        }
        .accessibilityElement()
        .accessibilityLabel("Reminder time")
        .accessibilityValue(time)
        .accessibilityIdentifier("reminder-time")
    }

    private var change: some View {
        Button(action: onChange) {
            Text("Change")
                .type(.pill)
                .lineLimit(1)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .frame(minHeight: 44)
                .background(.white, in: Capsule(style: .circular))
                .contentShape(.capsule)
        }
        .buttonStyle(PressableStyle())
        .accessibilityLabel("Change reminder time")
        .accessibilityIdentifier("change-reminder")
    }
}

/// A white check on black. A new one pops up and draws itself.
private struct SavedBadge: View {
    @State private var isDrawn: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(isNew: Bool) {
        _isDrawn = State(initialValue: !isNew)
    }

    var body: some View {
        Check(drawn: isDrawn ? 1 : 0)
            .foregroundStyle(.white)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.3).delay(0.15), value: isDrawn)
            .frame(width: 34, height: 34)
            .background(.black, in: .circle)
            .scaleEffect(isDrawn || reduceMotion ? 1 : 0.6)
            .animation(reduceMotion ? nil : Flight.animation, value: isDrawn)
            .onAppear { isDrawn = true }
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
