import SwiftUI

/// A saved day: its character, name and note.
struct EntryCard: View {
    let entry: Entry
    let name: String
    let onAppear: () -> Void
    let onEdit: () -> Void

    private let flight: Flight?
    @State private var progress: CGFloat
    @State private var chrome: Double

    init(entry: Entry, name: String, flight: Flight?, onAppear: @escaping () -> Void, onEdit: @escaping () -> Void) {
        self.entry = entry
        self.name = name
        self.flight = flight
        self.onAppear = onAppear
        self.onEdit = onEdit
        _progress = State(initialValue: flight == nil ? 1 : 0)
        _chrome = State(initialValue: flight == nil ? 1 : 0)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            FlyingHero(mood: entry.mood, flight: flight, progress: progress)
                .frame(minHeight: 110, maxHeight: .infinity)
            VStack(alignment: .leading, spacing: 0) {
                TitleText(name, .big)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("saved-phrase")
                    .padding(.top, 14)
                if let note = entry.note {
                    Text(note)
                        .type(.note)
                        .lineSpacing(2.75)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("saved-note")
                        .padding(.top, 8)
                }
                BlackButton(title: "Edit", isSmall: true, action: onEdit)
                    .accessibilityIdentifier("edit")
                    .padding(.top, 16)
            }
            .opacity(chrome)
        }
        .padding(20)
        .frame(maxWidth: .infinity, minHeight: 380, maxHeight: .infinity, alignment: .leading)
        .background {
            FlyingBlock(color: entry.mood.color, topRadius: 28, bottomRadius: 28, flight: flight, progress: progress)
        }
        .padding(.horizontal, 20)
        .onAppear {
            onAppear()
            guard progress == 0 else { return }
            withAnimation(Flight.animation) { progress = 1 }
            withAnimation(.easeOut(duration: 0.2).delay(0.15)) { chrome = 1 }
        }
    }
}
