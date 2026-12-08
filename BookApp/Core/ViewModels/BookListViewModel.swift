import Foundation
import Observation

@Observable
final class BookListViewModel: BookLibrary {
    /// Cada cambio en la lista (estado, añadir, borrar o editar en el detalle) se guarda.
    var books = BookListViewModel.sampleBooks {
        didSet { save() }
    }

    /// Los libros de la primera vez que se abre la app. Su id es fijo: hasta el primer cambio no se guardan,
    /// y con otro id al volver a abrir perderían lo que los plugins ya hayan guardado de ellos.
    private static let sampleBooks = [
        Book(id: UUID(uuidString: "00000000-0000-4000-8000-000000000001")!,
             title: "Don Quijote de la Mancha", author: "Miguel de Cervantes", status: .reading),
        Book(id: UUID(uuidString: "00000000-0000-4000-8000-000000000002")!,
             title: "Cien años de soledad", author: "Gabriel García Márquez", status: .finished),
        Book(id: UUID(uuidString: "00000000-0000-4000-8000-000000000003")!,
             title: "1984", author: "George Orwell")
    ]

    @ObservationIgnored private let storageProvider: BookStorageProvider
    @ObservationIgnored private let registry: PluginRegistry
    @ObservationIgnored private var loaded = false
    /// El último guardado en marcha. Las pruebas esperan a que termine.
    @ObservationIgnored private(set) var lastSave: _Concurrency.Task<Void, Never>?

    /// Por defecto guarda en JSON y avisa a los plugins de la app; las pruebas pasan los suyos.
    init(storageProvider: BookStorageProvider = JSONStorageProvider(), registry: PluginRegistry = .shared) {
        self.storageProvider = storageProvider
        self.registry = registry
        _Concurrency.Task { await loadBooks() }
    }

    /// Carga los libros guardados, solo la primera vez que se llama.
    /// Si aún no hay fichero, se quedan los libros de ejemplo.
    func loadBooks() async {
        guard !loaded else { return }
        loaded = true
        do {
            books = try await storageProvider.loadBooks()
        } catch {
            print("No se han cargado libros: \(error)")
        }
    }

    /// Cambia el estado de lectura: Pendiente → Leyendo → Leído.
    func changeStatus(id: UUID) {
        guard let index = books.firstIndex(where: { $0.id == id }) else { return }
        let oldStatus = books[index].status
        books[index].status = books[index].status.next
        let newStatus = books[index].status
        if oldStatus != newStatus {
            registry.notifyStatusChanged(of: books[index], to: newStatus)
        }
    }

    func addBook() {
        books.append(Book(title: "Libro de ejemplo", author: "Autor desconocido"))
    }

    /// Añade un libro con los datos proporcionados (por ejemplo, desde Lista de deseos).
    func addBook(title: String, author: String) {
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanTitle.isEmpty else { return }
        books.append(Book(title: cleanTitle, author: author.trimmingCharacters(in: .whitespacesAndNewlines)))
    }

    /// Añade varios libros a la vez: una sola escritura en el almacenamiento
    /// (los `append` individuales dispararían un guardado por cada libro).
    func addBooks(_ books: [Book]) {
        guard !books.isEmpty else { return }
        self.books.append(contentsOf: books)
    }

    /// Borra un libro. El ViewModel no sabe qué plugins hay: avisa al registro
    /// antes y después, y el registro avisa a cada plugin de datos (observador).
    func removeBook(id: UUID) {
        guard let book = book(id: id) else { return }
        registry.notifyBookWillBeDeleted(book)
        books.removeAll { $0.id == id }
        registry.notifyBookDidDelete(id: id)
    }

    /// El libro con ese id, si sigue en la lista.
    func book(id: UUID) -> Book? {
        books.first { $0.id == id }
    }

    /// Sustituye el libro que tiene el mismo id (lo usa el detalle al editar).
    /// El título es obligatorio: si se deja vacío, el libro conserva el que tenía.
    func updateBook(_ book: Book) {
        guard let index = books.firstIndex(where: { $0.id == book.id }) else { return }
        var book = book
        if book.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            book.title = books[index].title
        }
        let oldStatus = books[index].status
        books[index] = book
        if oldStatus != book.status {
            registry.notifyStatusChanged(of: book, to: book.status)
        }
    }

    /// Guarda la lista completa. `_Concurrency.Task` es la tarea asíncrona de Swift.
    private func save() {
        let books = books
        lastSave = _Concurrency.Task {
            do {
                try await storageProvider.saveBooks(books: books)
            } catch {
                print("No se han guardado los libros: \(error)")
            }
        }
    }
}
