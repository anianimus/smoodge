import SwiftUI

/// Draws a character as large as fits, centered.
struct CharacterView: View {
    let mood: Mood
    var color: Color

    var body: some View {
        ZStack {
            LayersView(layers: CharacterArt.of(mood).body, bodyColor: color)
            LayersView(layers: CharacterArt.of(mood).face, bodyColor: color)
        }
        .accessibilityHidden(true)
    }
}

/// The face alone, cropped close, to put on its mood's color.
struct FaceView: View {
    let mood: Mood

    var body: some View {
        LayersView(layers: CharacterArt.of(mood).face, bodyColor: mood.color,
                   canvas: CGRect(origin: corner, size: CGSize(width: 52, height: 52)))
            .clipped()
            .accessibilityHidden(true)
    }

    /// Where the whole character is when its face fills `frame`.
    func character(around frame: CGRect) -> CGRect {
        let scale = frame.width / 52
        return CGRect(x: frame.minX - corner.x * scale, y: frame.minY - corner.y * scale,
                      width: 100 * scale, height: 100 * scale)
    }

    /// Where the face starts inside its body.
    private var corner: CGPoint {
        switch mood {
        case .absoluteDisaster, .lostInMyThoughts, .wonderfulDay, .bestDayOfMyLife: CGPoint(x: 24, y: 28)
        case .everythingWentWrong: CGPoint(x: 22, y: 35)
        case .barelyGotThrough: CGPoint(x: 22, y: 28)
        case .heavyDay: CGPoint(x: 24, y: 41)
        case .normalDay: CGPoint(x: 24, y: 30)
        case .calmAndSteady: CGPoint(x: 23, y: 37)
        case .productiveDay: CGPoint(x: 24, y: 27)
        case .reallyGoodDay: CGPoint(x: 24, y: 26)
        }
    }
}

private struct LayersView: View {
    let layers: [CharacterArt.Layer]
    let bodyColor: Color
    var canvas = CGRect(x: 0, y: 0, width: 100, height: 100)

    var body: some View {
        ZStack {
            ForEach(layers.indices, id: \.self) { index in
                let layer = layers[index]
                if let fill = layer.fill {
                    LayerShape(path: layer.path, canvas: canvas).fill(color(fill))
                }
                if let stroke = layer.stroke {
                    LayerShape(path: layer.path, canvas: canvas, strokeWidth: layer.width).fill(color(stroke))
                }
            }
        }
    }

    private func color(_ ink: CharacterArt.Ink) -> Color {
        switch ink {
        case .body: bodyColor
        case .black: .black
        case .white: .white
        }
    }
}

private struct LayerShape: Shape {
    let path: Path
    let canvas: CGRect
    var strokeWidth: CGFloat?

    func path(in rect: CGRect) -> Path {
        let scale = min(rect.width / canvas.width, rect.height / canvas.height)
        let fit = CGAffineTransform(translationX: rect.midX, y: rect.midY)
            .scaledBy(x: scale, y: scale)
            .translatedBy(x: -canvas.midX, y: -canvas.midY)
        guard let strokeWidth else { return path.applying(fit) }
        return path
            .strokedPath(StrokeStyle(lineWidth: strokeWidth, lineCap: .round, lineJoin: .round))
            .applying(fit)
    }
}
