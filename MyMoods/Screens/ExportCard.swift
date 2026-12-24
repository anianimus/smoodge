import SwiftUI
import UIKit

/// Hands every saved day to the share sheet, as a file in the format the user taps.
struct ExportCard: View {
    let entries: [DayKey: Entry]
    let today: DayKey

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
                VStack(spacing: 8) {
                    ForEach(DayExport.Format.allCases) { format in
                        FormatRow(format: format) { export(format) }
                    }
                }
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

    private func export(_ format: DayExport.Format) {
        do {
            file = ExportedFile(url: try ExportFolder().write(DayExport(format: format, entries: entries, today: today)))
        } catch {
            exportFailed = true
        }
    }
}

private struct ExportedFile: Identifiable {
    let url: URL
    var id: URL { url }
}

private struct FormatRow: View {
    let format: DayExport.Format
    let action: () -> Void

    private var title: String {
        switch format {
        case .csv: "Spreadsheet"
        case .txt: "Text"
        case .json: "Data"
        }
    }

    private var purpose: String {
        switch format {
        case .csv: "CSV for Excel, Numbers or Sheets"
        case .txt: "TXT to read, print or paste"
        case .json: "JSON for other apps and scripts"
        }
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(title).type(.pill)
                    Text(purpose)
                        .type(.sub)
                        .foregroundStyle(Color.soft)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                ShareIcon()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(.white, in: .rect(cornerRadius: 18, style: .circular))
            .contentShape(.rect(cornerRadius: 18, style: .circular))
        }
        .buttonStyle(PressableStyle())
        .accessibilityLabel("Export as \(title.lowercased())")
        .accessibilityHint(purpose)
        .accessibilityIdentifier("export-\(format.rawValue)")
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
