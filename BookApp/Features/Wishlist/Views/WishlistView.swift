#if Deseos
import SwiftUI

struct WishlistView: View {
    let wishlist: WishlistPlugin
    let addBook: (String, String) -> Void

    @State private var title = ""
    @State private var author = ""
    @State private var note = ""

    var body: some View {
        LexiScreen(title: "Tu lista de deseos", subtitle: "Libros que quieres leer más adelante", withoutNavigationBar: true) {
            LexiSection("Añadir a deseos") {
                TextField("Título", text: $title)
                TextField("Autor (opcional)", text: $author)
                TextField("Nota", text: $note)
                Button("Añadir deseo", action: addWish)
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .lexiPrimaryButton()
            }

            LexiSection("Libros que quiero leer") {
                if wishlist.items.isEmpty {
                    Text("Todavía no hay deseos: añade el primero arriba.")
                        .bookCaption()
                }
                ForEach(wishlist.items) { item in
                    HStack(alignment: .top, spacing: LexiTheme.Spacing.md) {
                        BookCoverView(color: LexiTheme.coverColor(for: item.title))
                        VStack(alignment: .leading, spacing: LexiTheme.Spacing.sm) {
                            TextField("Título", text: binding(for: item, keyPath: \.title))
                                .font(.headline)
                            TextField("Autor", text: binding(for: item, keyPath: \.author))
                            TextField("Nota", text: binding(for: item, keyPath: \.note))
                            HStack(spacing: LexiTheme.Spacing.md) {
                                Button("Pasar a la biblioteca") {
                                    wishlist.promote(id: item.id, addBook: addBook)
                                }
                                Button("Eliminar") { wishlist.remove(id: item.id) }
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("Deseos")
        .fillsScreenOnWindows()
    }

    private func addWish() {
        wishlist.add(title: title, author: author, note: note)
        title = ""
        author = ""
        note = ""
    }

    private func binding(for item: WishItem, keyPath: WritableKeyPath<WishItem, String>) -> Binding<String> {
        Binding(
            get: { wishlist.items.first(where: { $0.id == item.id })?[keyPath: keyPath] ?? item[keyPath: keyPath] },
            set: { value in
                var updated = wishlist.items.first(where: { $0.id == item.id }) ?? item
                updated[keyPath: keyPath] = value
                wishlist.update(updated)
            }
        )
    }
}

#if os(macOS) || os(iOS)
#Preview("Deseos") {
    NavigationStack {
        WishlistView(
            wishlist: WishlistPlugin(config: PreviewData.config(), fileURL: PreviewData.temporaryFile()),
            addBook: { _, _ in }
        )
    }
    .frame(width: 700, height: 600)
    .lexiAppearance()
}
#endif
#endif
