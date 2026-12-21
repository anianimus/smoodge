import SwiftUI

/// All eleven characters, one at a time from worst to best. Swipe through them or slide along the color bar.
struct MoodPicker: View {
    let frames: StageFrames
    let flyingMood: Mood?
    let onPick: (Mood) -> Void

    @State private var mood: Mood
    /// How far a finger holds the characters away from their place, counted in characters.
    @GestureState(resetTransaction: Transaction(animation: Flight.animation)) private var pull: CGFloat = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(start: Mood, frames: StageFrames, flyingMood: Mood?, onPick: @escaping (Mood) -> Void) {
        self.frames = frames
        self.flyingMood = flyingMood
        self.onPick = onPick
        _mood = State(initialValue: start)
    }

    /// The place on the scale that is in the middle. The ends give a little.
    private var position: CGFloat { min(max(CGFloat(mood.rawValue) - pull, -0.25), 10.25) }
    private var shown: Mood { .nearest(to: position) }

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 0) {
                reel
                name
                    .padding(.top, 8)
                    .padding(.horizontal, 20)
                bar
                    .padding(.top, 20)
                    .padding(.horizontal, 20)
                HStack {
                    Text("Harder")
                    Spacer()
                    Text("Better")
                }
                .type(.barEnd)
                .foregroundStyle(Color.soft)
                .padding(.top, 6)
                .padding(.horizontal, 24)
            }
            .accessibilityElement()
            .accessibilityLabel("How the day was")
            .accessibilityValue(shown.spokenLabel)
            .accessibilityAdjustableAction { direction in
                switch direction {
                case .increment: show(.nearest(to: CGFloat(mood.rawValue + 1)))
                case .decrement: show(.nearest(to: CGFloat(mood.rawValue - 1)))
                @unknown default: break
                }
            }
            .accessibilityAction { onPick(shown) }
            .accessibilityIdentifier("mood-picker")
            BlackButton(title: "Choose") { onPick(shown) }
                .accessibilityIdentifier("choose")
                .padding(.top, 26)
                .padding(.horizontal, 20)
        }
        .sensoryFeedback(.selection, trigger: shown)
    }

    /// The characters side by side. The ones next to the middle are small and cut off by the edges of the screen.
    private var reel: some View {
        GeometryReader { geometry in
            let step = max(1, geometry.size.width / 2 - 10)
            let side = min(geometry.size.width * 0.65, geometry.size.height)
            Moving(position: position) { position in
                ZStack {
                    ForEach(Mood.allCases) { mood in
                        let away = CGFloat(mood.rawValue) - position
                        character(mood, side: side)
                            .scaleEffect(1 - 0.56 * min(abs(away), 1))
                            .offset(x: away * step, y: 14 * min(abs(away), 1))
                    }
                }
                .frame(width: geometry.size.width, height: geometry.size.height)
            }
            .contentShape(.rect)
            // Alongside the page's own scrolling, which larger text needs.
            .simultaneousGesture(
                DragGesture(minimumDistance: 10)
                    .updating($pull) { drag, pull, _ in pull = drag.translation.width / step }
                    .onEnded { drag in
                        let end = CGFloat(mood.rawValue) - drag.predictedEndTranslation.width / step
                        withAnimation(Flight.animation) { mood = .nearest(to: end) }
                    }
            )
        }
        .frame(minHeight: 120, maxHeight: .infinity)
    }

    private func character(_ mood: Mood, side: CGFloat) -> some View {
        CharacterView(mood: mood, color: mood.color)
            .frame(width: side, height: side)
            .opacity(flyingMood == mood ? 0 : 1)
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { frames.characters[mood] = $0 }
            .contentShape(.rect)
            .onTapGesture { mood == shown ? onPick(mood) : show(mood) }
    }

    /// Every phrase is laid out, so the bar stays in place when one of them needs more lines.
    private var name: some View {
        ZStack {
            ForEach(Mood.allCases) { mood in
                TitleText(mood.phrase, .big, centered: true).opacity(mood == shown ? 1 : 0)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var bar: some View {
        GeometryReader { geometry in
            let bar = MoodBar(width: geometry.size.width)
            Moving(position: position) { position in
                HStack(spacing: MoodBar.gap) {
                    ForEach(Mood.allCases) { mood in
                        mood.color
                            .overlay {
                                FaceView(mood: mood)
                                    .frame(width: 34, height: 34)
                                    .opacity(1 - 2 * abs(CGFloat(mood.rawValue) - position))
                            }
                            .clipShape(Capsule(style: .circular))
                            .frame(width: bar.width(of: mood, at: position))
                    }
                }
            }
            .contentShape(.rect)
            .gesture(DragGesture(minimumDistance: 0).onChanged { show(bar.mood(at: $0.location.x, shown: mood)) })
        }
        .frame(height: 56)
    }

    private func show(_ next: Mood) {
        guard next != mood else { return }
        withAnimation(reduceMotion ? nil : Flight.animation) { mood = next }
    }
}

/// Draws its content again for every step of an animated move.
private struct Moving<Content: View>: View, Animatable {
    var position: CGFloat
    @ViewBuilder let content: (CGFloat) -> Content

    nonisolated var animatableData: CGFloat {
        get { position }
        set { position = newValue }
    }

    var body: some View { content(position) }
}
