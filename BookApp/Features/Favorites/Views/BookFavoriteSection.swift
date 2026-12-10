#if Favoritos
import SwiftUI

/// O1 (Favoritos): sección del detalle con el interruptor para marcar el libro.
struct BookFavoriteSection: View {
    let plugin: FavoritesPlugin
    let bookID: UUID

    var body: some View {
        LexiSection("Favoritos") {
            Toggle("Favorito", isOn: Binding(
                get: { plugin.isFavorite(bookID) },
                set: { plugin.setFavorite($0, for: bookID) }
            ))
        }
    }
}

#if os(macOS) || os(iOS)
#Preview("Favorito del libro") {
    BookFavoriteSection(
        plugin: FavoritesPlugin(config: PreviewData.config(), storage: PreviewData.storage()),
        bookID: PreviewData.book.id
    )
    .lexiPreview()
}
#endif
#endif
