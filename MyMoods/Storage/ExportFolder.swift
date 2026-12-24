import Foundation

/// Holds the last exported file, for the share sheet to read.
struct ExportFolder {
    var url = URL.temporaryDirectory.appending(path: "Export")

    /// Replaces the file of the export before. It is not deleted sooner, because another app may still be reading it.
    func write(_ export: DayExport) throws -> URL {
        let data = try export.data()
        try? FileManager.default.removeItem(at: url)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        let file = url.appending(path: export.fileName)
        try data.write(to: file, options: .atomic)
        return file
    }
}
