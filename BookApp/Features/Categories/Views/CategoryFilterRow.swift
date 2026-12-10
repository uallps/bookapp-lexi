#if Categorias
import SwiftUI

/// F3 (Categorías): filtro de la lista. El botón pasa a la siguiente categoría.
struct CategoryFilterRow: View {
    let plugin: CategoriesPlugin

    var body: some View {
        HStack(spacing: LexiTheme.Spacing.sm) {
            Button("Categoría: \(plugin.filterLabel)") { plugin.selectNext() }
            if plugin.items.isEmpty {
                Text("Crea la primera en el detalle de un libro")
                    .lexiRowCaption()
            }
        }
    }
}

#if os(macOS) || os(iOS)
#Preview("Filtro de categoría") {
    CategoryFilterRow(plugin: CategoriesPlugin(config: PreviewData.config(), storage: PreviewData.storage()))
        .lexiPreview()
}
#endif
#endif
