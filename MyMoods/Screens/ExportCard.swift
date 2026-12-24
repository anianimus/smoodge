import SwiftUI
import UIKit

/// Hands every saved day to the share sheet, as a file in the format the user picks.
struct ExportCard: View {
    let entries: [DayKey: Entry]
    let today: DayKey
    let names: MoodNames

    @State private var format = DayExport.Format.csv
    @State private var file: ExportedFile?
    @State private var exportFailed = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 3) {
                Text("Export your days")
                    .type(.label)
                    .accessibilityAddTraits(.isHeader)
                Text(entries.isEmpty ? "Save your first day, then export it here." : "One file with every day, mood and note.")
                    .type(.sub)
                    .foregroundStyle(Color.soft)
                    .accessibilityIdentifier("export-summary")
            }
            .fixedSize(horizontal: false, vertical: true)
            if !entries.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    FormatSwitch(format: $format)
                    Text(format.purpose)
                        .type(.sub)
                        .foregroundStyle(Color.soft)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("export-purpose")
                }
                BlackButton(title: "Export", action: export)
                    .accessibilityIdentifier("export")
            }
        }
        .padding(.top, 12)
        .padding(.bottom, entries.isEmpty ? 0 : 2)
        .settingsCard()
        .sheet(item: $file) { file in
            ShareSheet(file: file.url) { self.file = nil }
                .presentationDetents([.medium, .large])
                .ignoresSafeArea()
        }
        .alert("Your days were not exported", isPresented: $exportFailed) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Your iPhone could not make the file. Check that there is free storage, then try again.")
        }
    }

    private func export() {
        do {
            let export = DayExport(format: format, entries: entries, today: today, names: names)
            file = ExportedFile(url: try ExportFolder().write(export))
        } catch {
            exportFailed = true
        }
    }
}

private struct ExportedFile: Identifiable {
    let url: URL
    var id: URL { url }
}

private extension DayExport.Format {
    var purpose: String {
        switch self {
        case .csv: "For Excel, Numbers or Sheets."
        case .txt: "To read, print or paste."
        case .json: "For other apps and scripts."
        }
    }
}

/// The formats side by side. The chosen one is black, and that black slides to the next one.
private struct FormatSwitch: View {
    @Binding var format: DayExport.Format
    @Namespace private var track
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: 0) {
            ForEach(DayExport.Format.allCases) { option in
                let isChosen = option == format
                Button {
                    withAnimation(reduceMotion ? nil : Flight.animation) { format = option }
                } label: {
                    Text(option.rawValue.uppercased())
                        .type(.pill)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .foregroundStyle(isChosen ? .white : Color.soft)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 8)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .background {
                            if isChosen {
                                Capsule(style: .circular)
                                    .fill(.black)
                                    .matchedGeometryEffect(id: "chosen", in: track)
                            }
                        }
                        .contentShape(.capsule)
                }
                .buttonStyle(.plain)
                .accessibilityHint(option.purpose)
                .accessibilityAddTraits(isChosen ? .isSelected : [])
                .accessibilityIdentifier("export-\(option.rawValue)")
            }
        }
        .padding(4)
        .background(.white, in: Capsule(style: .circular))
        .sensoryFeedback(.selection, trigger: format)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Format")
    }
}

/// The share sheet of iOS, with everything that can take the file.
private struct ShareSheet: UIViewControllerRepresentable {
    let file: URL
    let onDone: () -> Void

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let sheet = UIActivityViewController(activityItems: [file], applicationActivities: nil)
        sheet.completionWithItemsHandler = { activity, isCompleted, _, _ in
            // Backing out of one app leaves the sheet open to pick another.
            if isCompleted || activity == nil { onDone() }
        }
        return sheet
    }

    func updateUIViewController(_ sheet: UIActivityViewController, context: Context) {}
}
