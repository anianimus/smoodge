import SwiftUI

/// One day: the eleven characters to pick from, or the saved card.
struct DayScreen: View {
    let diary: Diary
    let screen: ScreenSize
    let frames: StageFrames
    let flyingMood: Mood?
    let cardFlight: Flight?
    let isArriving: Bool
    let onPick: (Mood) -> Void
    let onCardAppear: () -> Void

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
        ScrollView {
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
                        EntryCard(entry: entry, flight: cardFlight, onAppear: onCardAppear) {
                            fade { diary.edit() }
                        }
                        .padding(.top, 2)
                        .id(diary.selected)
                        .transition(.opacity)
                    } else {
                        MoodGrid(current: diary.draft?.mood, screen: screen, top: isEditing ? 126 : 170,
                                 frames: frames, flyingMood: flyingMood, onPick: onPick)
                            .padding(.top, isEditing ? 16 : 0)
                            .transition(.opacity)
                    }
                }
                .frame(maxHeight: .infinity, alignment: .top)
            }
            .padding(.top, screen.contentTop)
            .padding(.bottom, max(screen.bottom, 12) + 8)
            .frame(minHeight: screen.height, alignment: .top)
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
        .scrollClipDisabled()
    }

    private var backButton: some View {
        Button {
            fade { diary.cancelEdit() }
        } label: {
            Chevron()
                .frame(width: 44, height: 44)
                .background(Color.quiet, in: .circle)
        }
        .buttonStyle(PressableStyle())
        .accessibilityLabel("Cancel and go back")
        .accessibilityIdentifier("cancel-edit")
        .padding(.leading, 16)
        .padding(.bottom, 6)
    }

    private func header(isEditing: Bool) -> some View {
        let showsToday = !isEditing && diary.selected != diary.today
        return VStack(alignment: .leading, spacing: 4) {
            TitleText(words.headline(for: diary.selected, today: diary.today), .big)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("headline")
            Text(words.full(diary.selected, today: diary.today))
                .type(.sub)
                .foregroundStyle(Color.soft)
            if showsToday, typeSize.isAccessibilitySize { todayButton }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .bottomTrailing) {
            if showsToday, !typeSize.isAccessibilitySize { todayButton.offset(y: 15) }
        }
        .padding(.horizontal, 20)
        .opacity(isArriving ? 0 : 1)
    }

    private var todayButton: some View {
        Button {
            fade { diary.select(diary.today) }
        } label: {
            Text("Today")
                .type(.pill)
                .padding(.horizontal, 14)
                .padding(.vertical, 4)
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
