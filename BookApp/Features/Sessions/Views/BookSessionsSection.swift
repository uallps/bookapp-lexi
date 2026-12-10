#if Sesiones && Progreso
import SwiftUI

/// O5 (Sesiones): sección del detalle para registrar sesiones de hoy y ver la racha.
struct BookSessionsSection: View {
    let plugin: SessionsPlugin
    let bookID: UUID

    var body: some View {
        LexiSection("Sesiones") {
            Text(plugin.summary(for: bookID))
                .monospacedDigit()
            HStack {
                Button("+10 págs") { plugin.log(pages: 10, for: bookID) }
                Button("+25 págs") { plugin.log(pages: 25, for: bookID) }
            }
            if let last = plugin.sessions(for: bookID).last {
                Text("Última sesión: \(last.date.formatted(date: .abbreviated, time: .omitted)) · \(last.pages) págs")
                    .bookCaption()
            }
        }
    }
}

#if os(macOS) || os(iOS)
#Preview("Sesiones") {
    let config = PreviewData.config()
    let progress = ProgressPlugin(config: config, storageProvider: PreviewProgressStorage())
    BookSessionsSection(
        plugin: SessionsPlugin(config: config, progress: progress, storage: PreviewData.storage()),
        bookID: PreviewData.book.id
    )
    .lexiPreview()
}
#endif
#endif
