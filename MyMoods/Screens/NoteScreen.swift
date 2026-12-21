import SwiftUI

/// The chosen character on its color, an optional note and "Save day".
struct NoteScreen: View {
    let diary: Diary
    let mood: Mood
    /// The whole screen. Its bottom inset includes the keyboard while that is up.
    let screen: ScreenSize
    let frames: StageFrames
    let flight: Flight?
    let progress: CGFloat
    /// Opacity of everything except the moving character and its color.
    let chrome: Double
    let onChange: () -> Void
    let onSave: () -> Void

    @FocusState private var isTyping: Bool
    @ScaledMetric(relativeTo: .body) private var scale: CGFloat = 1
    private let words = DayWords()

    private var hasKeyboard: Bool { screen.bottom > 150 }
    private var editorHeight: CGFloat { max(88, 88 * scale) }
    private var saveHeight: CGFloat { 56 * max(1, scale * 0.8) }
    private var saveBottom: CGFloat { hasKeyboard ? 12 : max(42 - screen.bottom, 8) }
    /// Height of the part above "Save day".
    private var contentHeight: CGFloat { max(0, screen.height - screen.bottom - saveHeight - saveBottom) }

    /// The design's share of the screen, or less when the keyboard leaves no room for that.
    private var blockHeight: CGFloat {
        let form = 20 + 22 * scale + 10 + editorHeight + 14
        return min(max(0.587 * screen.height, hasKeyboard ? 0 : 380), max(0, contentHeight - form))
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollViewReader { reader in
                ScrollView {
                    VStack(spacing: 0) {
                        block.frame(minHeight: blockHeight)
                        form
                    }
                    .frame(minHeight: contentHeight)
                }
                .scrollIndicators(.hidden)
                .scrollBounceBehavior(.basedOnSize)
                .scrollClipDisabled()
                .onChange(of: hasKeyboard) { _, isUp in
                    if isUp { withAnimation { reader.scrollTo("note", anchor: .bottom) } }
                }
            }
            BlackButton(title: "Save day", action: onSave)
                .accessibilityIdentifier("save-day")
                .padding(.horizontal, 20)
                .padding(.bottom, saveBottom)
                .background(.white)
                .opacity(chrome)
        }
        .ignoresSafeArea(.container, edges: .top)
        .background(Color.white.opacity(chrome).ignoresSafeArea())
    }

    private var block: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button(action: onChange) {
                HStack(spacing: 6) {
                    Chevron()
                    Text("Change character").type(.pill)
                }
                .padding(.leading, 12)
                .padding(.trailing, 18)
                .frame(minHeight: 44)
                .background(.white, in: Capsule(style: .circular))
                .contentShape(.capsule)
            }
            .buttonStyle(PressableStyle())
            .accessibilityIdentifier("change-character")
            .opacity(chrome)
            FlyingHero(mood: mood, flight: flight, progress: progress) { frames.noteHero = $0 }
                .frame(minHeight: hasKeyboard ? 0 : 110, maxHeight: .infinity)
                .padding(.top, hasKeyboard ? 0 : 8)
            VStack(alignment: .leading, spacing: 4) {
                Text(words.full(diary.selected, today: diary.today)).type(.when)
                TitleText(mood.phrase, .phrase)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("note-phrase")
            }
            .padding(.top, 12)
            .opacity(chrome)
        }
        .padding(.horizontal, 20)
        .padding(.top, screen.top + (screen.top < 30 ? 10 : 0))
        .padding(.bottom, 22)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background {
            FlyingBlock(color: mood.color, topRadius: 0, bottomRadius: 32, flight: flight, progress: progress)
                .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { frames.noteBlock = $0 }
        }
        .contentShape(.rect)
        .onTapGesture { isTyping = false }
    }

    private var form: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(words.noteQuestion(for: diary.selected, today: diary.today))
                .type(.label)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityHidden(true)
            editor.id("note")
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .padding(.bottom, 14)
        .opacity(chrome)
    }

    private var editor: some View {
        TextEditor(text: Binding(get: { diary.draft?.note ?? "" }, set: { diary.write($0) }))
            .type(.note)
            .lineSpacing(2.75)
            .scrollContentBackground(.hidden)
            .focused($isTyping)
            .tint(.black)
            .accessibilityLabel(words.noteQuestion(for: diary.selected, today: diary.today))
            .accessibilityHint("Optional")
            .accessibilityIdentifier("note")
            // TextEditor adds its own insets of 5 and 8 points.
            .padding(.horizontal, 11)
            .padding(.vertical, 6)
            .overlay(alignment: .topLeading) {
                if diary.draft?.note.isEmpty ?? true {
                    Text("Optional")
                        .type(.note)
                        .foregroundStyle(Color.soft)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
            }
            .frame(minHeight: editorHeight, maxHeight: .infinity)
            .background(Color.quiet, in: .rect(cornerRadius: 20, style: .circular))
    }
}
