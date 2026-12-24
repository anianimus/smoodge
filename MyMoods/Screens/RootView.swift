import SwiftUI
import UIKit

/// Puts the calendar, the tab bar, the note step and the settings over the day and moves the character between them.
///
/// From back to front: day 0, calendar 1, tab bar 2, note step 3, settings 4. A day that is arriving is at 5 and
/// stops above the tab bar, so the bar is under the note step as that fades and never moves.
struct RootView: View {
    @Bindable var diary: Diary
    let reminder: Reminder
    let taps: ReminderTaps
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var frames = StageFrames()
    /// The character on the note step. It outlives the step while the screen moves away.
    @State private var noteMood: Mood?
    @State private var noteFlight: Flight?
    @State private var noteProgress: CGFloat = 1
    @State private var noteChrome = 1.0
    /// Hidden in the picker while it is in the air.
    @State private var flyingMood: Mood?
    @State private var cardFlight: Flight?
    /// True from saving until the card's surroundings start to fade in.
    @State private var isArriving = false
    @State private var dayBackdrop = 1.0
    @State private var isCalendarOpen = false
    @State private var isSettingsOpen = false
    /// Counts opened reminders. Each one starts the day screen afresh, scrolled to its day.
    @State private var reminded = 0
    @State private var picks = 0
    @State private var saves = 0

    init(diary: Diary, reminder: Reminder, taps: ReminderTaps) {
        self.diary = diary
        self.reminder = reminder
        self.taps = taps
        _noteMood = State(initialValue: diary.isWriting ? diary.draft?.mood : nil)
    }

    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            if !isCalendarOpen || isArriving {
                GeometryReader { geometry in
                    let screen = ScreenSize(geometry, hasTabBar: true)
                    DayScreen(diary: diary, screen: screen, frames: frames, flyingMood: flyingMood,
                              cardFlight: cardFlight, isArriving: isArriving, onPick: pick, onCardAppear: arrive,
                              onOpenSettings: openSettings)
                        .id(reminded)
                        .ignoresSafeArea()
                        .background(Color.white.opacity(dayBackdrop).padding(.bottom, screen.bar).ignoresSafeArea())
                }
                .ignoresSafeArea(.keyboard)
                .transition(.opacity)
                .accessibilityHidden(diary.isWriting || isSettingsOpen)
                // Another day opened during the flight would replay it.
                .allowsHitTesting(!diary.isWriting && cardFlight == nil)
                .zIndex(isArriving || cardFlight != nil ? 5 : 0)
            }

            if isCalendarOpen {
                GeometryReader { geometry in
                    CalendarScreen(diary: diary, screen: ScreenSize(geometry, hasTabBar: true),
                                   flyingDay: cardFlight == nil ? nil : diary.selected,
                                   onSelect: open)
                        .ignoresSafeArea()
                        .background(Color.white.ignoresSafeArea())
                }
                .transition(.opacity)
                .zIndex(1)
            }

            ZStack {
                if hasTabBar {
                    GeometryReader { geometry in
                        TabBar(isCalendar: isCalendarOpen, height: ScreenSize(geometry, hasTabBar: true).bar,
                               onDay: closeCalendar, onCalendar: openCalendar)
                            .frame(maxHeight: .infinity, alignment: .bottom)
                            .ignoresSafeArea()
                    }
                    .transition(.opacity)
                }
            }
            .animation(reduceMotion ? nil : Self.fading, value: hasTabBar)
            .ignoresSafeArea(.keyboard)
            .zIndex(2)

            if let noteMood {
                GeometryReader { geometry in
                    NoteScreen(diary: diary, mood: noteMood, screen: ScreenSize(geometry), frames: frames,
                               flight: noteFlight, progress: noteProgress, chrome: noteChrome,
                               onChange: change, onSave: save)
                }
                .transition(.asymmetric(insertion: .identity, removal: .opacity))
                .zIndex(3)
                .accessibilityHidden(!diary.isWriting)
            }

            if isSettingsOpen {
                GeometryReader { geometry in
                    SettingsScreen(diary: diary, reminder: reminder, screen: ScreenSize(geometry), onClose: closeSettings)
                        // The keyboard makes room for the name that is typed.
                        .ignoresSafeArea(.container)
                        .background(Color.white.ignoresSafeArea())
                }
                .transition(.opacity)
                .zIndex(4)
            }
        }
        .foregroundStyle(.black)
        .sensoryFeedback(.impact(weight: .light), trigger: picks)
        .sensoryFeedback(.success, trigger: saves)
        .onChange(of: scenePhase, initial: true) { _, phase in
            if phase == .active {
                diary.refreshToday()
                reminder.clearDeliveredAndRefresh()
            }
            if phase == .background { diary.keepUnsavedWork() }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in
            diary.refreshToday()
            reminder.refresh()
        }
        .onChange(of: taps.day, initial: true) { _, day in
            guard let day else { return }
            taps.day = nil
            openReminded(day)
        }
        .alert("This day was not saved", isPresented: $diary.saveFailed) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Your iPhone could not store it. What you wrote is still here. Check that there is free storage, then try again.")
        }
    }

    /// The bar leaves the screen under the note step and the settings. iOS can still list a bar that is only hidden.
    private var hasTabBar: Bool { !diary.isEditing && !diary.isWriting && !isSettingsOpen }

    private static let fading = Animation.easeOut(duration: 0.16)

    private func pick(_ mood: Mood) {
        guard !diary.isWriting, noteMood == nil else { return }
        let flight = reduceMotion ? nil : frames.flight(to: mood)
        picks += 1
        cardFlight = nil
        diary.pick(mood)
        noteFlight = flight
        noteProgress = flight == nil ? 1 : 0
        noteChrome = flight == nil ? 1 : 0
        flyingMood = flight == nil ? nil : mood
        noteMood = mood
        announceScreen()
        guard flight != nil else { return }
        // The note step has to be on screen at the far end first, so the move starts one step later.
        Task {
            withAnimation(.easeOut(duration: 0.2).delay(0.15)) { noteChrome = 1 }
            withAnimation(Flight.animation) { noteProgress = 1 } completion: { flyingMood = nil }
        }
    }

    private func change() {
        guard diary.isWriting, let mood = noteMood else { return }
        dismissKeyboard()
        diary.changeCharacter()
        announceScreen()
        guard !reduceMotion, let flight = frames.flight(to: mood) else {
            noteMood = nil
            return
        }
        noteFlight = flight
        flyingMood = mood
        withAnimation(.linear(duration: 0.1)) { noteChrome = 0 }
        withAnimation(Flight.animation) { noteProgress = 0 } completion: {
            flyingMood = nil
            noteMood = nil
        }
    }

    private func save() {
        guard diary.isWriting else { return }
        let flight = reduceMotion ? nil : frames.flightFromNote
        dismissKeyboard()
        guard diary.save() else { return }
        saves += 1
        reminder.clearDeliveredAndRefresh()
        announceScreen()
        guard let flight else {
            noteMood = nil
            return
        }
        cardFlight = flight
        isArriving = true
        dayBackdrop = 0
    }

    private func openCalendar() {
        guard !isCalendarOpen, noteMood == nil, cardFlight == nil else { return }
        fade { isCalendarOpen = true }
        announceScreen()
    }

    private func closeCalendar() {
        guard isCalendarOpen, cardFlight == nil else { return }
        fade { isCalendarOpen = false }
        announceScreen()
    }

    private func openSettings() {
        guard noteMood == nil else { return }
        fade { isSettingsOpen = true }
        announceScreen()
    }

    private func closeSettings() {
        dismissKeyboard()
        fade { isSettingsOpen = false }
        announceScreen()
    }

    /// Shows the day of a tapped reminder, or what is being written.
    private func openReminded(_ day: DayKey) {
        isSettingsOpen = false
        isCalendarOpen = false
        if diary.draft == nil {
            noteMood = nil
            cardFlight = nil
            isArriving = false
            dayBackdrop = 1
            reminded += 1
        }
        diary.openReminded(day)
        announceScreen()
    }

    /// Shows a day of the calendar. A logged one grows out of its chip.
    private func open(_ day: DayKey, from chip: CGRect) {
        guard !isArriving else { return }
        guard !reduceMotion, let mood = diary.entries[day]?.mood else {
            fade {
                diary.select(day)
                isCalendarOpen = false
            }
            announceScreen()
            return
        }
        diary.select(day)
        cardFlight = .chip(at: chip, mood: mood, isBlack: day == diary.today)
        isArriving = true
        dayBackdrop = 0
        announceScreen()
    }

    /// Runs once the card is on screen, right where the note step's color block or the calendar's chip was.
    private func arrive() {
        guard isArriving else { return }
        withAnimation(.easeOut(duration: 0.26)) {
            dayBackdrop = 1
            noteMood = nil
            isCalendarOpen = false
        }
        withAnimation(.easeOut(duration: 0.2).delay(0.15)) { isArriving = false } completion: { cardFlight = nil }
    }

    private func dismissKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    private func fade(_ change: () -> Void) {
        if reduceMotion { change() } else { withAnimation(Self.fading, change) }
    }

    private func announceScreen() {
        AccessibilityNotification.ScreenChanged().post()
    }
}
