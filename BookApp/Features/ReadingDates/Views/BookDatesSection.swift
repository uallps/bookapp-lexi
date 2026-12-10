#if FechasLectura
import SwiftUI

/// O10 (Fechas de lectura): sección del detalle para ver las fechas de un libro.
struct BookDatesSection: View {
    let plugin: ReadingDatesPlugin
    let bookID: UUID

    var body: some View {
        LexiSection("Fechas") {
            if let dates = plugin.dates(for: bookID) {
                Text(dates.summary)
            } else {
                Text("Sin fechas de lectura")
                    .bookCaption()
            }
        }
    }
}

#if os(macOS) || os(iOS)
#Preview("Fechas de lectura") {
    BookDatesSection(
        plugin: ReadingDatesPlugin(config: PreviewData.config(), storageProvider: PreviewReadingDatesStorage()),
        bookID: PreviewData.book.id
    )
    .lexiPreview()
}
#endif
#endif
