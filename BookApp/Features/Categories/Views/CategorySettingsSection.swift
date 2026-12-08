#if Categorias
import SwiftUI

/// F3 (Categorías): sección de Ajustes para ver cuántos libros tiene cada categoría y eliminarla.
struct CategorySettingsSection: View {
    let plugin: CategoriesPlugin

    var body: some View {
        Section(header: Text("Categorías")) {
            if plugin.items.isEmpty {
                Text("Todavía no hay categorías")
                    .bookCaption()
            }
            ForEach(plugin.items) { category in
                HStack {
                    Text(category.name)
                    Text(category.bookIDs.count == 1 ? "1 libro" : "\(category.bookIDs.count) libros")
                        .bookCaption()
                    Spacer()
                    Button("Eliminar") { plugin.remove(id: category.id) }
                }
            }
        }
    }
}
#endif
