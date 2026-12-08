import SwiftUI

struct BookListView: View {
    @State private var viewModel: BookListViewModel
    /// La configuración la crea la app y llega por el entorno: es la misma que edita Ajustes.
    @Environment(AppConfig.self) private var config
#if Metas
    @Environment(GoalsPlugin.self) private var goals
#endif
#if Progreso
    /// F1: el plugin de progreso llega por el entorno. Sus datos viven aparte del libro
    /// y de este ViewModel.
    @Environment(ProgressPlugin.self) private var progress
#endif
#if Notas
    /// F2: notas y citas de cada libro.
    @Environment(NotesPlugin.self) private var notes
#endif
#if Categorias
    /// F3: categorías y su filtro.
    @Environment(CategoriesPlugin.self) private var categories
#endif
#if Valoraciones
    /// F4: valoraciones y reseñas.
    @Environment(RatingsPlugin.self) private var ratings
#endif
#if Favoritos
    /// O1: favoritos y su filtro.
    @Environment(FavoritesPlugin.self) private var favorites
#endif
#if Sesiones && Progreso
    /// O5: sesiones de lectura (dependen de F1).
    @Environment(SessionsPlugin.self) private var sessions
#endif
#if Prestamos
    /// O4: préstamos.
    @Environment(LoansPlugin.self) private var loans
#endif
#if Edicion
    /// O9: ISBN, editorial y año.
    @Environment(EditionPlugin.self) private var edition
#endif
#if FechasLectura
    /// O10: el plugin de fechas de lectura llega por el entorno.
    @Environment(ReadingDatesPlugin.self) private var readingDates
#endif
#if Busqueda
    /// O6: estado de pantalla para búsqueda y orden. No es DataPlugin: no persiste entre sesiones.
    @State private var libraryQuery = LibraryQuery()
#endif
#if Exportar
    /// O7: resultado de la última exportación.
    @State private var exportMessage: String?
#endif
#if Importar
    /// O8: resultado de la última importación.
    @State private var importMessage: String?
#endif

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
                // Filas de las características (controles y resúmenes), antes de los libros.
#if Estadisticas
                if config.enableStatistics {
                    StatisticsRow(statistics: LibraryStatistics(books: viewModel.books))
                }
#endif
#if Metas
                if config.enableGoals {
                    GoalSummaryView(
                        goal: goals.goal(),
                        completedBooks: viewModel.books.filter { $0.status == .finished }.count
                    )
                }
#endif
#if Busqueda
                if config.enableBusqueda {
                    SearchBarView(query: libraryQuery)
                }
#endif
#if Exportar
                if config.enableExport {
                    ExportButton(books: viewModel.books, message: $exportMessage)
                }
#endif
#if Importar
                if config.enableImport {
                    ImportButton(existingBooks: viewModel.books, addBooks: viewModel.addBooks, message: $importMessage)
                }
#endif
#if Categorias
                if config.enableCategories {
                    CategoryFilterRow(plugin: categories)
                        .inlinedOnWindows()
                }
#endif
#if Favoritos
                if config.enableFavorites {
                    FavoritesFilterRow(plugin: favorites, favoriteCount: favorites.count(in: viewModel.books))
                        .inlinedOnWindows()
                }
#endif
                ForEach(visibleBooks) { book in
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
        NavigationLink(destination: BookDetailView(book: binding(for: book)) { detailSections(for: book) }) {
            BookRowView(
                book: book,
                extraInfo: extraInfo(for: book),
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

    // MARK: - Puntos de variación de las características
    // Cada característica se engancha aquí con su `#if` (compilación) y su flag (ejecución).

    /// Los libros que se muestran: los de la biblioteca que pasan todos los filtros activos.
    /// Los filtros se encadenan: un libro se ve solo si pasa cada uno de ellos.
    private var visibleBooks: [Book] {
        var books = viewModel.books
#if Categorias
        if config.enableCategories {
            books = books.filter(categories.matches)
        }
#endif
#if Favoritos
        if config.enableFavorites {
            books = books.filter(favorites.matches)
        }
#endif
#if Busqueda
        // O6: búsqueda y ordenación (filtro + orden)
        if config.enableBusqueda {
            books = libraryQuery.apply(to: books)
        }
#endif
        return books
    }

    /// Líneas extra de la fila de un libro, en el orden de las características.
    private func extraInfo(for book: Book) -> [String] {
        var info: [String] = []
#if Progreso
        if config.enableProgress, let summary = progress.progress(for: book.id)?.summary {
            info.append(summary)
        }
#endif
#if Valoraciones
        if config.enableRatings, let rating = ratings.rating(for: book.id) {
            info.append(rating.starsText)
        }
#endif
#if Categorias
        if config.enableCategories, let summary = categories.summary(for: book.id) {
            info.append(summary)
        }
#endif
#if Notas
        if config.enableNotes, let summary = notes.summary(for: book.id) {
            info.append(summary)
        }
#endif
#if Favoritos
        if config.enableFavorites, favorites.isFavorite(book.id) {
            info.append("★ Favorito")
        }
#endif
#if Prestamos
        if config.enableLoans, let loan = loans.activeLoan(for: book.id) {
            info.append(loan.summary)
        }
#endif
#if Edicion
        if config.enableEdition, let summary = edition.edition(for: book.id).summary {
            info.append(summary)
        }
#endif
        return info
    }

    /// Secciones extra del detalle de un libro.
    @ViewBuilder
    private func detailSections(for book: Book) -> some View {
#if Progreso
        if config.enableProgress {
            BookProgressSection(plugin: progress, bookID: book.id)
                .inlinedOnWindows()
        }
#endif
#if Notas
        if config.enableNotes {
            BookNotesSection(plugin: notes, bookID: book.id)
                .inlinedOnWindows()
        }
#endif
#if Categorias
        if config.enableCategories {
            BookCategoriesSection(plugin: categories, bookID: book.id)
                .inlinedOnWindows()
        }
#endif
#if Valoraciones
        if config.enableRatings {
            BookRatingSection(plugin: ratings, bookID: book.id)
                .inlinedOnWindows()
        }
#endif
#if Favoritos
        if config.enableFavorites {
            BookFavoriteSection(plugin: favorites, bookID: book.id)
                .inlinedOnWindows()
        }
#endif
#if Prestamos
        if config.enableLoans {
            BookLoanSection(plugin: loans, bookID: book.id)
                .inlinedOnWindows()
        }
#endif
#if Sesiones && Progreso
        // O5 requiere F1: con el progreso apagado, tampoco se ven las sesiones.
        if config.enableSessions && config.enableProgress {
            BookSessionsSection(plugin: sessions, bookID: book.id)
                .inlinedOnWindows()
        }
#endif
#if Edicion
        if config.enableEdition {
            BookEditionSection(plugin: edition, bookID: book.id)
                .inlinedOnWindows()
        }
#endif
#if FechasLectura
        if config.enableReadingDates {
            BookDatesSection(plugin: readingDates, bookID: book.id)
                .inlinedOnWindows()
        }
#endif
    }
}
