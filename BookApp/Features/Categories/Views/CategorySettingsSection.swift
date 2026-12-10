#if Categorias
import SwiftUI

/// F3 (Categorías): sección de Ajustes para ver cuántos libros tiene cada categoría y eliminarla.
struct CategorySettingsSection: View {
    let plugin: CategoriesPlugin

    var body: some View {
        LexiSection("Categorías") {
            if plugin.items.isEmpty {
                Text("Todavía no hay categorías")
                    .bookCaption()
            }
            ForEach(plugin.items) { category in
                HStack(spacing: LexiTheme.Spacing.md) {
                    Text(category.name)
                    Text(category.bookIDs.count == 1 ? "1 libro" : "\(category.bookIDs.count) libros")
                        .bookCaption()
                    Button("Eliminar") { plugin.remove(id: category.id) }
                }
            }
        }
    }
}

#if os(macOS) || os(iOS)
#Preview("Categorías en Ajustes") {
    CategorySettingsSection(plugin: CategoriesPlugin(config: PreviewData.config(), storage: PreviewData.storage()))
        .lexiPreview()
}
#endif
#endif
