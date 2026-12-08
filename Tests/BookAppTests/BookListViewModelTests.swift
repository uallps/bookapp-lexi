import Foundation
import Testing
@testable import BookApp

@MainActor
@Suite("Core · Biblioteca")
struct BookListViewModelTests {
    private func makeViewModel() async -> BookListViewModel {
        let viewModel = BookListViewModel(storageProvider: MockStorageProvider())
        await viewModel.loadBooks()
        return viewModel
    }

    @Test("Añadir un libro limpia los espacios y exige título")
    func add() async {
        let viewModel = await makeViewModel()
        viewModel.addBook(title: "  Rayuela ", author: " Julio Cortázar ")
        viewModel.addBook(title: "   ", author: "Nadie")
        #expect(viewModel.books.count == 3)
        #expect(viewModel.books.last?.title == "Rayuela")
        #expect(viewModel.books.last?.author == "Julio Cortázar")
    }

    @Test("Editar un libro; con el título vacío conserva el que tenía")
    func update() async {
        let viewModel = await makeViewModel()
        var book = viewModel.books[0]
        book.title = "Otro título"
        viewModel.updateBook(book)
        book.title = "  "
        book.author = "Otro autor"
        viewModel.updateBook(book)
        #expect(viewModel.books[0].title == "Otro título")
        #expect(viewModel.books[0].author == "Otro autor")
    }

    @Test("El estado pasa por Pendiente → Leyendo → Leído → Pendiente")
    func changeStatus() async {
        let viewModel = await makeViewModel()
        let id = viewModel.books[0].id
        var seen: [ReadingStatus] = []
        for _ in 1...3 {
            viewModel.changeStatus(id: id)
            seen.append(viewModel.books[0].status)
        }
        #expect(seen == [.reading, .finished, .pending])
    }

    @Test("Borrar un libro lo quita solo a él")
    func remove() async {
        let viewModel = await makeViewModel()
        let kept = viewModel.books[1].id
        viewModel.removeBook(id: viewModel.books[0].id)
        #expect(viewModel.books.map(\.id) == [kept])
    }

#if Notas
    @Test("Integración: al borrar en la biblioteca, el registro avisa al plugin y este borra lo suyo")
    func removeNotifiesPlugins() async {
        let fileURL = FileManager.default.temporaryDirectory.appendingPathComponent("notes-\(UUID().uuidString).json")
        let notes = NotesPlugin(storage: JSONListStorage(fileURL: fileURL))
        await notes.loadNotes()
        PluginRegistry.shared.register(notes)
        let viewModel = await makeViewModel()
        let id = viewModel.books[0].id
        notes.add(.note, to: id)

        viewModel.removeBook(id: id)
        #expect(notes.items.isEmpty)
    }
#endif
}
