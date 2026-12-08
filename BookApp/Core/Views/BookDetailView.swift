import SwiftUI

/// Detalle de un libro. Recibe un enlace (@Binding) al libro de la lista:
/// lo que se edita aquí cambia el libro del ViewModel, sin copias.
/// Debajo, lo que añadan los plugins para este libro.
struct BookDetailView: View {
    @Binding var book: Book

    var body: some View {
        Form {
            TextField("Título del libro", text: $book.title)
            TextField("Autor", text: $book.author)
            Button("Estado de lectura: \(book.status.rawValue)") {
                book.status = book.status.next
            }
            // Punto de extensión: las secciones de los plugins activos.
            ForEach(PluginRegistry.shared.bookDetailViews(for: book)) { pluginView in
                pluginView.view
            }
        }
        .bookForm()
        .navigationTitle(book.title)
    }
}
