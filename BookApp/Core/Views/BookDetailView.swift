import SwiftUI

/// Detalle de un libro. Recibe un enlace (@Binding) al libro de la lista:
/// lo que se edita aquí cambia el libro del ViewModel, sin copias.
/// Arriba, la portada con el título, el autor y el estado; debajo, lo que añadan los plugins.
struct BookDetailView: View {
    @Binding var book: Book

    var body: some View {
        LexiScreen(title: book.title.isEmpty ? "Libro sin título" : book.title, subtitle: "Ficha del libro") {
            HStack(alignment: .top, spacing: LexiTheme.Spacing.lg) {
                BookCoverView(color: LexiTheme.coverColor(for: book.id), width: 72, height: 104)
                VStack(alignment: .leading, spacing: LexiTheme.Spacing.sm) {
                    Text("TÍTULO Y AUTOR")
                        .lexiOverline()
                    TextField("Título del libro", text: $book.title)
                    TextField("Autor", text: $book.author)
                    HStack(spacing: LexiTheme.Spacing.sm) {
                        StatusBadgeView(status: book.status)
                        Button("Estado de lectura: \(book.status.rawValue)") {
                            book.status = book.status.next
                        }
                        .lexiPrimaryButton()
                    }
                }
            }
            .lexiPanel()

            // Punto de extensión: las secciones de los plugins activos.
            ForEach(PluginRegistry.shared.bookDetailViews(for: book)) { pluginView in
                pluginView.view
            }
        }
        .navigationTitle(book.title)
    }
}

#if os(macOS) || os(iOS)
#Preview("Detalle del libro") {
    NavigationStack {
        BookDetailView(book: .constant(PreviewData.book))
    }
    .frame(width: 700, height: 600)
    .lexiAppearance()
}
#endif
