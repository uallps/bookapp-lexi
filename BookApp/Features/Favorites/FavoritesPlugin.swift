#if Favoritos
import SwiftUI
import Observation

/// Plugin O1 (Favoritos). Guarda qué libros son favoritos en su propio fichero, filtra
/// la lista si se pide y, como plugin de datos, olvida el favorito cuando se borra el libro.
@Observable
final class FavoritesPlugin: DataPlugin {
    /// Clave de su interruptor en Ajustes. La guarda `AppConfig` sin saber de quién es.
    static let settingKey = "enableFavorites"

    let name = "Favoritos"

    /// Los favoritos guardados. Cada cambio se guarda.
    private(set) var items: [FavoriteBook] = [] {
        didSet { save() }
    }

    /// Mostrar solo los favoritos. Es estado de pantalla: no se guarda.
    var onlyFavorites = false

    @ObservationIgnored private let config: AppConfig
    @ObservationIgnored private let storage: JSONListStorage<FavoriteBook>
    @ObservationIgnored private var loaded = false

    /// El que usa el registro al cargar el manifiesto.
    convenience init(context: PluginContext) {
        self.init(config: context.config)
    }

    /// Por defecto guarda en favorites.json; en pruebas se le pasa otro fichero.
    init(config: AppConfig, storage: JSONListStorage<FavoriteBook>? = nil) {
        self.config = config
        self.storage = storage ?? JSONListStorage(filename: "favorites.json")
        _Concurrency.Task { await loadFavorites() }
    }

    /// Carga los favoritos guardados, solo la primera vez.
    func loadFavorites() async {
        guard !loaded else { return }
        loaded = true
        do {
            items = try await storage.load()
        } catch {
            print("\(name): no se han cargado los favoritos: \(error)")
        }
    }

    func isFavorite(_ bookID: UUID) -> Bool {
        items.contains { $0.bookID == bookID }
    }

    /// Marca el libro si no lo era y lo desmarca si lo era.
    func toggle(_ bookID: UUID) {
        setFavorite(!isFavorite(bookID), for: bookID)
    }

    /// Marca o desmarca un libro. Marcar dos veces no lo duplica.
    func setFavorite(_ favorite: Bool, for bookID: UUID) {
        guard favorite != isFavorite(bookID) else { return }
        if favorite {
            items.append(FavoriteBook(bookID: bookID))
        } else {
            items.removeAll { $0.bookID == bookID }
        }
    }

    /// Filtro de la lista: con «Solo favoritos» activo, solo pasan los favoritos.
    func matches(_ book: Book) -> Bool {
        !onlyFavorites || isFavorite(book.id)
    }

    /// Cuántos de esos libros son favoritos (para el botón del filtro).
    func count(in books: [Book]) -> Int {
        books.filter { isFavorite($0.id) }.count
    }

    // MARK: - DataPlugin: el registro nos avisa al borrar un libro

    func willDeleteBook(_ book: Book) {
        guard isFavorite(book.id) else { return }
        items.removeAll { $0.bookID == book.id }
        print("\(name): quitado «\(book.title)» de favoritos")
    }

    func didDeleteBook(id: UUID) {}

    private func save() {
        let items = items
        _Concurrency.Task {
            do {
                try await storage.save(items)
            } catch {
                print("\(name): no se han guardado los favoritos: \(error)")
            }
        }
    }
}

// MARK: - LibraryPlugin: las vistas que aporta

extension FavoritesPlugin: LibraryPlugin {
    var isEnabled: Bool { config.isOn(Self.settingKey) }

    func bookRowView(for book: Book) -> (some View)? {
        isFavorite(book.id) ? Text("★ Favorito").lexiRowCaption(color: LexiTheme.amber) : nil
    }

    func bookDetailView(for book: Book) -> (some View)? {
        BookFavoriteSection(plugin: self, bookID: book.id)
            .inlinedOnWindows()
    }

    var libraryPlace: LibraryPlace { .filters }

    func libraryView(for library: BookLibrary) -> some View {
        FavoritesFilterRow(plugin: self, favoriteCount: count(in: library.books))
            .inlinedOnWindows()
    }

    func visibleBooks(_ books: [Book]) -> [Book] {
        books.filter(matches)
    }

    func settingsView() -> some View {
        Toggle("O1: Favoritos", isOn: config.binding(forKey: Self.settingKey))
    }
}
#endif
