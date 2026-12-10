#if os(macOS) || os(iOS)
import SwiftUI

/// Datos para las vistas previas de Xcode (`#Preview`). No escriben en Documentos ni tocan
/// los ajustes de la app: cada vista previa usa sus propios ajustes y ficheros temporales.
enum PreviewData {
    static let books = [
        Book(title: "Cien años de soledad", author: "Gabriel García Márquez", status: .reading),
        Book(title: "1984", author: "George Orwell"),
        Book(title: "Don Quijote de la Mancha", author: "Miguel de Cervantes", status: .finished),
    ]

    static var book: Book { books[0] }

    /// Ajustes vacíos, separados de los de la app, con las características indicadas encendidas.
    static func config(enabling keys: [String] = []) -> AppConfig {
        let defaults = UserDefaults(suiteName: "LexiPreviews.\(UUID().uuidString)")!
        for key in keys { defaults.set(true, forKey: key) }
        return AppConfig(defaults: defaults)
    }

    /// Un fichero temporal que todavía no existe.
    static func temporaryFile() -> URL {
        FileManager.default.temporaryDirectory
            .appendingPathComponent("LexiPreviews")
            .appendingPathComponent("\(UUID().uuidString).json")
    }

    /// Almacenamiento de un plugin en un fichero temporal.
    static func storage<Item: Codable>(_ type: Item.Type = Item.self) -> JSONListStorage<Item> {
        JSONListStorage(fileURL: temporaryFile())
    }

    /// Una biblioteca en memoria con los libros de ejemplo.
    static func library() -> BookListViewModel {
        BookListViewModel(storageProvider: PreviewBookStorage(), registry: PluginRegistry())
    }
}

extension View {
    /// Marco de las vistas previas de una pieza: fondo verde y modo oscuro, como en la app.
    func lexiPreview() -> some View {
        padding(24)
            .frame(width: 560, alignment: .leading)
            .background(LexiTheme.background)
            .lexiAppearance()
    }
}

/// Libros de las vistas previas, en memoria.
final class PreviewBookStorage: BookStorageProvider {
    private var stored = PreviewData.books

    func loadBooks() async throws -> [Book] { stored }
    func saveBooks(books: [Book]) async throws { stored = books }
}

#if Progreso
/// Progreso de las vistas previas, en memoria.
final class PreviewProgressStorage: ProgressStorageProvider {
    private var stored: [BookProgress]

    init(_ stored: [BookProgress] = []) { self.stored = stored }

    func loadProgress() async throws -> [BookProgress] { stored }
    func saveProgress(_ progress: [BookProgress]) async throws { stored = progress }
}
#endif

#if FechasLectura
/// Fechas de lectura de las vistas previas, en memoria.
final class PreviewReadingDatesStorage: ReadingDatesStorageProvider {
    private var stored: [ReadingDates] = []

    func loadDates() async throws -> [ReadingDates] { stored }
    func saveDates(_ dates: [ReadingDates]) async throws { stored = dates }
}
#endif
#endif
