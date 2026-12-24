import SwiftUI
import UIKit

/// Gives a day another name. The color bar picks the day, and what is typed counts at once.
struct NamesCard: View {
    let diary: Diary
    @FocusState.Binding var isTyping: Bool

    @State private var mood = Mood.normalDay
    /// What the field shows. It can be empty while the user types.
    @State private var text: String
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(diary: Diary, isTyping: FocusState<Bool>.Binding) {
        self.diary = diary
        _isTyping = isTyping
        _text = State(initialValue: diary.names[.normalDay])
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 3) {
                Text("Name your days")
                    .type(.label)
                    .accessibilityAddTraits(.isHeader)
                Text("Use your own words. Saved days change too.")
                    .type(.sub)
                    .foregroundStyle(Color.soft)
            }
            .fixedSize(horizontal: false, vertical: true)
            .accessibilitySortPriority(2)
            character
                .padding(.top, 14)
            field
                .padding(.top, 12)
            originalButton
            bar
                .padding(.top, 4)
        }
        .padding(.top, 12)
        .settingsCard()
        .accessibilityElement(children: .contain)
        .sensoryFeedback(.selection, trigger: mood)
        .onChange(of: text) { _, text in take(text) }
        .onChange(of: isTyping) { if !isTyping { text = diary.names[mood] } }
    }

    private var character: some View {
        CharacterView(mood: mood, color: mood.color)
            .frame(width: 156, height: 156)
            .id(mood)
            .transition(.asymmetric(insertion: reduceMotion ? .identity : .scale(scale: 0.8), removal: .identity))
            .frame(maxWidth: .infinity)
            .overlay { SidewaysSwipe { show(.nearest(to: CGFloat(mood.rawValue + $0))) } }
    }

    /// Every name is laid out, so the bar stays in place when one of them needs more lines.
    private var field: some View {
        ZStack {
            ForEach(Mood.allCases) { Text(diary.names[$0]).hidden() }
            // Upright, so a long name or large text gets more lines instead of being cut off.
            TextField("Name", text: $text, prompt: Text(mood.phrase).foregroundStyle(Color.soft), axis: .vertical)
                .focused($isTyping)
                .submitLabel(.done)
                .tint(.black)
                .accessibilityLabel("Name of this day")
                .accessibilityIdentifier("day-name")
        }
        .type(.name)
        .multilineTextAlignment(.center)
        // Leaves room for the pencil, and one line for the longest phrase on the narrowest iPhone.
        .padding(.horizontal, 38)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, minHeight: 56)
        .overlay(alignment: .trailing) { Pencil().padding(.trailing, 14) }
        .background(.white, in: .rect(cornerRadius: 28, style: .circular))
        .overlay {
            RoundedRectangle(cornerRadius: 28, style: .circular)
                .strokeBorder(.black, lineWidth: 2)
                .opacity(isTyping ? 1 : 0)
        }
        .contentShape(.rect)
        .onTapGesture { isTyping = true }
    }

    /// Its place stays empty while the day has the app's phrase, for the same reason.
    private var originalButton: some View {
        ZStack {
            ForEach(Mood.allCases) { originalLabel($0).hidden() }
            if diary.names.isOwn(mood) {
                Button {
                    text = mood.phrase
                } label: {
                    originalLabel(mood)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .contentShape(.rect)
                }
                .buttonStyle(PressableStyle())
                .accessibilityIdentifier("original-name")
            }
        }
        .frame(maxWidth: .infinity, minHeight: 44)
    }

    private func originalLabel(_ mood: Mood) -> some View {
        Text("Use “\(mood.phrase)” again")
            .underline(color: .line)
            .type(.pill)
            .multilineTextAlignment(.center)
    }

    private var bar: some View {
        ColorBar(mood: mood, position: CGFloat(mood.rawValue), onSlide: show)
            .accessibilityElement()
            .accessibilityLabel("Day to name")
            .accessibilityValue(diary.names.spokenLabel(mood))
            .accessibilityAdjustableAction { direction in
                switch direction {
                case .increment: show(.nearest(to: CGFloat(mood.rawValue + 1)))
                case .decrement: show(.nearest(to: CGFloat(mood.rawValue - 1)))
                @unknown default: break
                }
            }
            .accessibilityIdentifier("names-bar")
            // VoiceOver picks the day before it reads the name.
            .accessibilitySortPriority(1)
    }

    private func show(_ next: Mood) {
        guard next != mood else { return }
        withAnimation(reduceMotion ? nil : Flight.animation) { mood = next }
        text = diary.names[next]
    }

    private func take(_ typed: String) {
        // An upright field starts a new line instead of closing the keyboard.
        if typed.contains(where: \.isNewline) {
            diary.rename(mood, to: typed)
            text = diary.names[mood]
            isTyping = false
        } else if typed.count > MoodNames.longest {
            text = String(typed.prefix(MoodNames.longest))
        } else {
            diary.rename(mood, to: typed)
        }
    }
}

/// Reports a finger that moved sideways. A DragGesture here keeps the page from scrolling, even as a simultaneous one.
private struct SidewaysSwipe: UIViewRepresentable {
    /// Gets 1 after a move to the left, which brings the next one, and -1 after a move to the right.
    let onEnd: (Int) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(onEnd: onEnd) }

    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        let pan = UIPanGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.move))
        pan.delegate = context.coordinator
        view.addGestureRecognizer(pan)
        return view
    }

    func updateUIView(_ view: UIView, context: Context) { context.coordinator.onEnd = onEnd }

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        var onEnd: (Int) -> Void

        init(onEnd: @escaping (Int) -> Void) { self.onEnd = onEnd }

        @objc func move(_ pan: UIPanGestureRecognizer) {
            let way = pan.translation(in: pan.view).x
            guard pan.state == .ended, abs(way) >= 20 else { return }
            onEnd(way < 0 ? 1 : -1)
        }

        /// Every other direction belongs to the page.
        func gestureRecognizerShouldBegin(_ recognizer: UIGestureRecognizer) -> Bool {
            guard let pan = recognizer as? UIPanGestureRecognizer else { return true }
            let speed = pan.velocity(in: pan.view)
            return abs(speed.x) > abs(speed.y)
        }
    }
}
