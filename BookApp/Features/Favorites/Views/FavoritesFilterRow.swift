#if Favoritos
import SwiftUI

/// O1 (Favoritos): filtro de la lista con el botón que muestra solo los favoritos.
struct FavoritesFilterRow: View {
    let plugin: FavoritesPlugin
    /// Cuántos libros de la biblioteca son favoritos.
    let favoriteCount: Int

    var body: some View {
        HStack(spacing: LexiTheme.Spacing.sm) {
            Button("Solo favoritos: \(plugin.onlyFavorites ? "Sí" : "No")") {
                plugin.onlyFavorites.toggle()
            }
            Text("★ \(favoriteCount)")
                .lexiRowCaption(color: .favoriteStar)
        }
    }
}

extension Color {
    /// Color de la estrella de los favoritos.
    static let favoriteStar = LexiTheme.amber
}

#if os(macOS) || os(iOS)
#Preview("Filtro de favoritos") {
    FavoritesFilterRow(
        plugin: FavoritesPlugin(config: PreviewData.config(), storage: PreviewData.storage()),
        favoriteCount: 2
    )
    .lexiPreview()
}
#endif
#endif
