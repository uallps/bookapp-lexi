import SwiftUI

/// Lista de libros. No conoce ninguna característica: pide al registro los resúmenes,
/// las herramientas y los filtros de encima de los libros, y qué libros se ven.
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
        let registry = PluginRegistry.shared
        let books = registry.visibleBooks(viewModel.books)
        NavigationStack {
            LexiScreen(title: "Tu estantería", subtitle: "Tu rincón de lectura") {
                // Puntos de extensión: los resúmenes, las herramientas y los filtros de los plugins activos.
                ForEach(registry.libraryViews(for: viewModel, in: .summary)) { pluginView in
                    pluginView.view
                }
                ForEach(registry.libraryViews(for: viewModel, in: .tools)) { pluginView in
                    pluginView.view
                }
                let filters = registry.libraryViews(for: viewModel, in: .filters)
                if !filters.isEmpty {
#if os(Linux)
                    // En GTK los filtros de una misma fila se montan unos encima de otros: van en columna.
                    VStack(alignment: .leading, spacing: LexiTheme.Spacing.sm) {
                        ForEach(filters) { pluginView in
                            pluginView.view
                        }
                    }
#else
                    HStack(spacing: LexiTheme.Spacing.md) {
                        ForEach(filters) { pluginView in
                            pluginView.view
                        }
                    }
#endif
                }

                if books.isEmpty {
                    emptyState
                }
                ForEach(books) { book in
                    bookRow(book: book)
                }
            }
            .toolbar {
                Button("Añadir libro") {
                    viewModel.addBook()
                }
                .lexiPrimaryButton()
            }
            .navigationTitle("Libros")
        }
        .fillsScreenOnWindows()
    }

    /// Lo que se ve cuando no hay libros, o cuando ninguno pasa los filtros.
    private var emptyState: some View {
        VStack(alignment: .leading, spacing: LexiTheme.Spacing.xs) {
            Text(viewModel.books.isEmpty ? "Tu estantería está vacía" : "Ningún libro coincide")
                .font(.lexiTitle)
                .foregroundColor(LexiTheme.textPrimary)
            Text(viewModel.books.isEmpty
                 ? "Pulsa «Añadir libro» para empezar."
                 : "Cambia la búsqueda o los filtros para ver más libros.")
                .lexiRowCaption()
        }
        .lexiCard()
    }

    /// Una fila: enlace al detalle del libro, con menú contextual para borrarlo.
    @ViewBuilder
    private func bookRow(book: Book) -> some View {
#if os(macOS) || os(iOS)
        bookLink(book: book)
#else
        // En Windows y Linux el enlace mide lo que su contenido: la tarjeta va alrededor (ver BookRowView).
        HStack(spacing: 0) {
            bookLink(book: book)
            Spacer(minLength: LexiTheme.Spacing.xs)
            BookRowChevron()
        }
        .lexiCard(padding: LexiTheme.Spacing.md)
#endif
    }

    private func bookLink(book: Book) -> some View {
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
        .buttonStyle(.plain)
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

#if os(macOS) || os(iOS)
#Preview("Lista de libros") {
    BookListView(viewModel: PreviewData.library())
        .frame(width: 700, height: 600)
        .lexiAppearance()
}
#endif
