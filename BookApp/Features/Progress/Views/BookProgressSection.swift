#if Progreso
import SwiftUI

/// F1 (Progreso): sección del detalle para ver y avanzar el progreso de un libro.
struct BookProgressSection: View {
    let plugin: ProgressPlugin
    let bookID: UUID

    var body: some View {
        LexiSection("Progreso") {
            if let progress = plugin.progress(for: bookID) {
                Text(progress.summary)
                    .font(.headline)
                if progress.totalPages > 0 {
                    LexiProgressBar(fraction: Double(progress.currentPage) / Double(progress.totalPages),
                                    track: LexiTheme.surfaceElevated)
                }
                HStack {
                    Button("-10 págs") { plugin.advance(bookID: bookID, by: -10) }
                    Button("+10 págs") { plugin.advance(bookID: bookID, by: 10) }
                }
                TextField("Total de páginas", text: Binding(
                    get: {
                        let total = plugin.progress(for: bookID)?.totalPages ?? 0
                        return total > 0 ? String(total) : ""
                    },
                    set: { plugin.setTotalPages($0, for: bookID) }
                ))
            } else {
                Button("Registrar progreso (300 págs)") { plugin.start(bookID: bookID) }
            }
        }
    }
}

#if os(macOS) || os(iOS)
#Preview("Progreso") {
    let book = PreviewData.book
    let storage = PreviewProgressStorage([BookProgress(bookID: book.id, totalPages: 300, currentPage: 174)])
    BookProgressSection(plugin: ProgressPlugin(config: PreviewData.config(), storageProvider: storage), bookID: book.id)
        .lexiPreview()
}
#endif
#endif
