import SwiftUI

/// Every mood's color from harder to better. The shown one is wide and has its face. Slide along it for another one.
struct ColorBar: View {
    let mood: Mood
    /// The place on the scale to draw. It lies between two moods while a finger moves the characters.
    let position: CGFloat
    let onSlide: (Mood) -> Void

    var body: some View {
        VStack(spacing: 6) {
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
                .gesture(DragGesture(minimumDistance: 0).onChanged { onSlide(bar.mood(at: $0.location.x, shown: mood)) })
            }
            .frame(height: 56)
            HStack {
                Text("Harder")
                Spacer()
                Text("Better")
            }
            .type(.barEnd)
            .foregroundStyle(Color.soft)
            .padding(.horizontal, 4)
        }
    }
}

/// Draws its content again for every step of an animated move.
struct Moving<Content: View>: View, Animatable {
    var position: CGFloat
    @ViewBuilder let content: (CGFloat) -> Content

    nonisolated var animatableData: CGFloat {
        get { position }
        set { position = newValue }
    }

    var body: some View { content(position) }
}
