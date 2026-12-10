import Foundation
@testable import BookApp

// Dobles de prueba: ocupan el lugar del disco, de los ajustes o de un plugin de verdad
// para que cada prueba controle lo que pasa y no toque los datos del usuario.

/// Un fallo inventado, para probar qué hace el código cuando algo va mal.
struct SimulatedError: Error {}

/// Espía de almacenamiento: devuelve los libros que le digamos y apunta cada guardado.
final class SpyBookStorage: BookStorageProvider {
    var booksToLoad: [Book]
    var failsOnLoad = false
    private(set) var savedLists: [[Book]] = []

    init(booksToLoad: [Book] = []) {
        self.booksToLoad = booksToLoad
    }

    func loadBooks() async throws -> [Book] {
        if failsOnLoad { throw SimulatedError() }
        return booksToLoad
    }

    func saveBooks(books: [Book]) async throws {
        savedLists.append(books)
    }
}

/// Espía de plugin: apunta los avisos del registro, en orden.
final class SpyPlugin: DataPlugin, StatusPlugin {
    let name = "Espía"
    private(set) var events: [String] = []

    init() {}
    convenience init(context: PluginContext) { self.init() }

    func willDeleteBook(_ book: Book) { events.append("antes de borrar «\(book.title)»") }
    func didDeleteBook(id: UUID) { events.append("después de borrar") }
    func didChangeStatus(of book: Book, to status: ReadingStatus) { events.append("«\(book.title)» pasa a \(status.rawValue)") }
}

/// Un fichero temporal que todavía no existe. Cada prueba usa el suyo.
func temporaryFile() -> URL {
    FileManager.default.temporaryDirectory
        .appendingPathComponent("BookAppTests")
        .appendingPathComponent("\(UUID().uuidString).json")
}

extension AppConfig {
    /// Unos ajustes vacíos, separados de los de la app.
    static func forTests() -> AppConfig {
        let suite = "BookAppTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        return AppConfig(defaults: defaults)
    }
}

/// Crea la biblioteca con esos libros y un registro propio, y espera a que cargue:
/// así la carga no llega a mitad de la prueba.
func makeLibrary(
    _ books: [Book] = [], storage: SpyBookStorage? = nil, plugins: [FeaturePlugin] = []
) async -> BookListViewModel {
    let storage = storage ?? SpyBookStorage()
    if !books.isEmpty { storage.booksToLoad = books }
    let registry = PluginRegistry()
    plugins.forEach(registry.register)
    let library = BookListViewModel(storageProvider: storage, registry: registry)
    await library.loadBooks()
    return library
}
