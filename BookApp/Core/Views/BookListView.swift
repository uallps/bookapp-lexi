import SwiftUI

/// Lista de libros. No conoce ninguna característica: pide al registro las filas de encima
/// de los libros y qué libros se ven.
struct BookListView: View {
    @State private var viewModel: BookListViewModel

    /// Quien crea la lista decide dónde se guardan los libros.
    init(storageProvider: BookStorageProvider = JSONStorageProvider()) {
        _viewModel = State(wrappedValue: BookListViewModel(storageProvider: storageProvider))
    }

    init(viewModel: BookListViewModel) {
        _viewModel = State(wrappedValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            List {
                // Punto de extensión: resúmenes, herramientas y filtros de los plugins activos.
                ForEach(PluginRegistry.shared.libraryViews(for: viewModel)) { pluginView in
                    pluginView.view
                }
                ForEach(PluginRegistry.shared.visibleBooks(viewModel.books)) { book in
                    bookRow(book: book)
                }
            }
            .toolbar {
                Button("Añadir libro") {
                    viewModel.addBook()
                }
            }
            .navigationTitle("Libros")
        }
        .fillsScreenOnWindows()
    }

    /// Una fila: enlace al detalle del libro, con menú contextual para borrarlo.
    private func bookRow(book: Book) -> some View {
        NavigationLink(destination: BookDetailView(book: binding(for: book))) {
            BookRowView(
                book: book,
                changeStatus: { viewModel.changeStatus(id: book.id) }
            )
            .contextMenu {
                Button("Eliminar libro") {
                    viewModel.removeBook(id: book.id)
                }
            }
        }
    }

    /// Un enlace (Binding) para que el detalle edite el libro. No toca los datos:
    /// leer y escribir se traducen a métodos del ViewModel.
    private func binding(for book: Book) -> Binding<Book> {
        Binding(
            get: { viewModel.book(id: book.id) ?? book },
            set: { viewModel.updateBook($0) }
        )
    }
}
