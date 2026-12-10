#if Categorias
import SwiftUI

/// F3 (Categorías): sección del detalle para asignar el libro a categorías y crear otras nuevas.
struct BookCategoriesSection: View {
    let plugin: CategoriesPlugin
    let bookID: UUID

    var body: some View {
        LexiSection("Categorías") {
            ForEach(plugin.items) { category in
                Toggle(category.name, isOn: Binding(
                    get: { plugin.isAssigned(bookID, to: category.id) },
                    set: { plugin.setAssigned($0, bookID: bookID, to: category.id) }
                ))
            }
            HStack {
                TextField("Nueva categoría", text: Binding(
                    get: { plugin.newName[bookID] ?? "" },
                    set: { plugin.newName[bookID] = $0 }
                ))
                Button("Crear") { plugin.createFromNewName(assigning: bookID) }
            }
        }
    }
}

#if os(macOS) || os(iOS)
#Preview("Categorías del libro") {
    BookCategoriesSection(
        plugin: CategoriesPlugin(config: PreviewData.config(), storage: PreviewData.storage()),
        bookID: PreviewData.book.id
    )
    .lexiPreview()
}
#endif
#endif
