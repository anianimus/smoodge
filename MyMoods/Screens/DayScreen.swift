import SwiftUI

/// One day: the characters to choose from, or the saved card.
struct DayScreen: View {
    let diary: Diary
    let screen: ScreenSize
    let frames: StageFrames
    let flyingMood: Mood?
    let cardFlight: Flight?
    let isArriving: Bool
    let onPick: (Mood) -> Void
    let onCardAppear: () -> Void
    let onOpenSettings: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    private let words = DayWords()

    var body: some View {
        ZStack {
            if diary.isEditing {
                page(isEditing: true).transition(.opacity)
            } else {
                page(isEditing: false).transition(.opacity)
            }
        }
    }

    private func page(isEditing: Bool) -> some View {
        let screen = isEditing ? screen.withoutTabBar : screen
        return ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if isEditing { backButton }
                header(isEditing: isEditing)
                if !isEditing {
                    DayStrip(diary: diary, words: words) { day in
                        fade { diary.select(day) }
                    }
                    .padding(.top, 6)
                    .padding(.bottom, 8)
                    .opacity(isArriving ? 0 : 1)
                }
                ZStack(alignment: .top) {
                    if !isEditing, let entry = diary.entry {
                        EntryCard(entry: entry, name: diary.names[entry.mood], flight: cardFlight,
                                  onAppear: onCardAppear) {
                            fade { diary.edit() }
                        }
                        .padding(.top, 2)
                        .id(diary.selected)
                        .transition(.opacity)
                    } else {
                        MoodPicker(start: diary.draft?.mood ?? .normalDay, names: diary.names, frames: frames,
                                   flyingMood: flyingMood, onPick: onPick)
                            .padding(.top, isEditing ? 16 : 0)
                            // Without the tab bar the button is where the note step has its own.
                            .padding(.bottom, isEditing ? 0 : 20)
                            .id(diary.selected)
                            .transition(.opacity)
                    }
                }
                .frame(maxHeight: .infinity, alignment: .top)
            }
            .padding(.top, screen.contentTop)
            .padding(.bottom, screen.contentBottom + 8)
            .frame(minHeight: screen.height, alignment: .top)
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
        .scrollClipDisabled()
        // During a flight the day is in front of the tab bar.
        .clipShape(AboveTabBar(bar: screen.bar))
    }

    private var backButton: some View {
        RoundButton(label: "Cancel and go back") {
            fade { diary.cancelEdit() }
        } icon: {
            Chevron()
        }
        .accessibilityIdentifier("cancel-edit")
        .padding(.leading, 16)
        .padding(.bottom, 6)
    }

    private func header(isEditing: Bool) -> some View {
        let showsToday = !isEditing && diary.selected != diary.today
        return VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .top, spacing: 12) {
                TitleText(words.headline(for: diary.selected, today: diary.today), .big)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("headline")
                    .frame(maxWidth: .infinity, alignment: .leading)
                if !isEditing { settingsButton }
            }
            HStack(spacing: 12) {
                Text(words.full(diary.selected, today: diary.today))
                    .type(.sub)
                    .foregroundStyle(Color.soft)
                // The button is taller than the date, so it gives the extra height back.
                if showsToday, !typeSize.isAccessibilitySize { todayButton.fixedSize().padding(.vertical, -14) }
            }
            // Keeps the button clear of a "y" in the headline.
            .offset(y: typeSize.isAccessibilitySize ? 0 : 3)
            if showsToday, typeSize.isAccessibilitySize { todayButton }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .opacity(isArriving ? 0 : 1)
    }

    private var settingsButton: some View {
        RoundButton(label: "Open settings", action: onOpenSettings) { SlidersIcon() }
            .accessibilityIdentifier("open-settings")
            // Centered on the headline's first line without making it taller.
            .padding(.vertical, -4)
    }

    private var todayButton: some View {
        Button {
            fade { diary.select(diary.today) }
        } label: {
            Text("Today")
                .type(.pill)
                .padding(.horizontal, 14)
                .padding(.vertical, 3)
                .background(Color.quiet, in: Capsule(style: .circular))
                .frame(minHeight: 44)
                .contentShape(.rect)
        }
        .buttonStyle(PressableStyle())
        .accessibilityLabel("Go to today")
        .accessibilityIdentifier("go-to-today")
    }

    private func fade(_ change: () -> Void) {
        if reduceMotion { change() } else { withAnimation(.easeOut(duration: 0.16), change) }
    }
}
