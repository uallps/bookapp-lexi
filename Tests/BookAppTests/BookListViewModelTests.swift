import Foundation
import Testing
@testable import BookApp

@MainActor
@Suite("Core · Biblioteca")
struct BookListViewModelTests {
    let first = Book(title: "Rayuela", author: "Julio Cortázar")
    let second = Book(title: "Solaris", author: "Stanisław Lem", status: .finished)

    // MARK: - Cargar

    @Test("Al cargar, los libros guardados sustituyen a los de ejemplo, y solo la primera vez")
    func load() async {
        let storage = SpyBookStorage(booksToLoad: [first])
        let library = await makeLibrary(storage: storage)
        #expect(library.books.map(\.id) == [first.id])

        storage.booksToLoad = [second]
        await library.loadBooks()
        #expect(library.books.map(\.id) == [first.id])
    }

    @Test("Si falla la carga, se quedan los libros de ejemplo")
    func failedLoad() async {
        let storage = SpyBookStorage()
        storage.failsOnLoad = true
        let library = await makeLibrary(storage: storage)
        #expect(library.books.map(\.title) == ["Don Quijote de la Mancha", "Cien años de soledad", "1984"])
    }

    @Test("Los libros de ejemplo tienen el mismo id al volver a abrir: conservan los datos de los plugins")
    func sampleBooksKeepTheirID() async {
        let storage = SpyBookStorage()
        storage.failsOnLoad = true
        let first = await makeLibrary(storage: storage)
        let second = await makeLibrary(storage: storage)
        #expect(first.books.map(\.id) == second.books.map(\.id))
        #expect(Set(first.books.map(\.id)).count == 3)
    }

    // MARK: - Cambiar la biblioteca

    @Test("Añadir un libro limpia los espacios y exige título")
    func add() async {
        let library = await makeLibrary([first])
        library.addBook(title: "  Niebla ", author: " Miguel de Unamuno ")
        library.addBook(title: "   ", author: "Nadie")
        #expect(library.books.map(\.title) == ["Rayuela", "Niebla"])
        #expect(library.books.last?.author == "Miguel de Unamuno")
    }

    @Test("Editar un libro cambia ese y no los demás; con el título vacío conserva el que tenía")
    func update() async {
        let library = await makeLibrary([first, second])
        var book = first
        book.title = "Otro título"
        library.updateBook(book)
        book.title = "  "
        book.author = "Otro autor"
        library.updateBook(book)
        #expect(library.books.map(\.title) == ["Otro título", "Solaris"])
        #expect(library.books.map(\.author) == ["Otro autor", "Stanisław Lem"])
    }

    @Test("El estado da la vuelta: Pendiente → Leyendo → Leído → Pendiente", arguments: [
        (1, ReadingStatus.reading), (2, .finished), (3, .pending),
    ])
    func changeStatus(times: Int, expected: ReadingStatus) async {
        let library = await makeLibrary([first])
        for _ in 0..<times { library.changeStatus(id: first.id) }
        #expect(library.book(id: first.id)?.status == expected)
    }

    @Test("Borrar un libro lo quita solo a él")
    func remove() async {
        let library = await makeLibrary([first, second])
        library.removeBook(id: first.id)
        #expect(library.books.map(\.id) == [second.id])
        #expect(library.book(id: first.id) == nil)
    }

    @Test("Con un id que no existe, nada cambia")
    func unknownID() async {
        let library = await makeLibrary([first])
        library.changeStatus(id: UUID())
        library.updateBook(Book(title: "No está"))
        library.removeBook(id: UUID())
        #expect(library.books.map(\.title) == ["Rayuela"])
        #expect(library.books.map(\.status) == [.pending])
    }

    // MARK: - Guardar y avisar

    @Test("Añadir, editar, cambiar el estado y borrar se guardan")
    func saves() async {
        let storage = SpyBookStorage()
        let library = await makeLibrary([first], storage: storage)
        var edited = first
        edited.title = "Rayuela (1963)"

        library.addBook()
        await library.lastSave?.value
        #expect(storage.savedLists.last?.count == 2)
        library.updateBook(edited)
        await library.lastSave?.value
        #expect(storage.savedLists.last?.first?.title == "Rayuela (1963)")
        library.changeStatus(id: first.id)
        await library.lastSave?.value
        #expect(storage.savedLists.last?.first?.status == .reading)
        library.removeBook(id: first.id)
        await library.lastSave?.value
        #expect(storage.savedLists.last?.map(\.title) == ["Libro de ejemplo"])
    }

    @Test("Avisa a los plugins del cambio de estado, y antes y después de borrar")
    func notifiesPlugins() async {
        let spy = SpyPlugin()
        let library = await makeLibrary([first], plugins: [spy])
        library.changeStatus(id: first.id)
        library.removeBook(id: first.id)
        #expect(spy.events == ["«Rayuela» pasa a Leyendo", "antes de borrar «Rayuela»", "después de borrar"])
    }
}
