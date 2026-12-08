#if FechasLectura
import Foundation
import Testing
@testable import BookApp

/// Fechas en memoria, para que las pruebas no escriban en la carpeta Documentos.
private final class InMemoryDatesStorage: ReadingDatesStorageProvider {
    var stored: [ReadingDates] = []
    func loadDates() async throws -> [ReadingDates] { stored }
    func saveDates(_ dates: [ReadingDates]) async throws { stored = dates }
}

@MainActor
@Suite("O10 · Fechas de lectura")
struct ReadingDatesPluginTests {
    private func makePlugin() async -> ReadingDatesPlugin {
        let plugin = ReadingDatesPlugin(config: .forTests(), storageProvider: InMemoryDatesStorage())
        await plugin.loadDates()
        return plugin
    }

    @Test("Cambiar el estado desde la fila rellena las fechas, y volver a Pendiente las borra")
    func statusFromRow() async throws {
        let plugin = await makePlugin()
        let library = await makeLibrary([Book(title: "Rayuela", author: "Julio Cortázar")], plugins: [plugin])
        let id = try #require(library.books.first?.id)

        library.changeStatus(id: id)
        #expect(plugin.dates(for: id)?.startedAt != nil)
        #expect(plugin.dates(for: id)?.finishedAt == nil)
        library.changeStatus(id: id)
        #expect(plugin.dates(for: id)?.finishedAt != nil)
        library.changeStatus(id: id)
        #expect(plugin.dates(for: id) == nil)
    }

    @Test("Cambiar el estado desde el detalle también avisa; editar el título, no")
    func statusFromDetail() async throws {
        let plugin = await makePlugin()
        let library = await makeLibrary([Book(title: "Rayuela", author: "Julio Cortázar")], plugins: [plugin])
        var book = try #require(library.books.first)

        book.title = "Rayuela (1963)"
        library.updateBook(book)
        #expect(plugin.dates(for: book.id) == nil)

        book.status = .finished
        library.updateBook(book)
        #expect(plugin.dates(for: book.id)?.startedAt != nil)
        #expect(plugin.dates(for: book.id)?.finishedAt != nil)
    }

    @Test("Integración: al borrar un libro en la biblioteca se borran sus fechas")
    func deleteBook() async {
        let plugin = await makePlugin()
        let book = Book(title: "Rayuela")
        let library = await makeLibrary([book], plugins: [plugin])
        library.changeStatus(id: book.id)

        library.removeBook(id: book.id)
        #expect(plugin.items.isEmpty)
    }
}
#endif
