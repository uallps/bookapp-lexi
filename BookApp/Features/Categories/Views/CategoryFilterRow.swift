#if Categorias
import SwiftUI

/// F3 (Categorías): fila de la lista con el botón que filtra la biblioteca por categoría.
struct CategoryFilterRow: View {
    let plugin: CategoriesPlugin

    var body: some View {
        HStack {
            Button("Categoría: \(plugin.filterLabel)") { plugin.selectNext() }
            if plugin.items.isEmpty {
                Text("Crea la primera en el detalle de un libro")
                    .bookCaption()
            }
        }
    }
}
#endif
