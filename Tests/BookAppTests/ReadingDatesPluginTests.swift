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
        let plugin = ReadingDatesPlugin(storageProvider: InMemoryDatesStorage())
        await plugin.loadDates()
        return plugin
    }

    private func makeLibrary() async -> BookListViewModel {
        let library = BookListViewModel(storageProvider: MockStorageProvider())
        await library.loadBooks()
        library.books = [Book(title: "Rayuela", author: "Julio Cortázar")]
        return library
    }

    @Test("La app registra el plugin al arrancar")
    func registeredByTheApp() {
        let plugins = AppPlugins()
        #expect(PluginRegistry.shared.plugins.contains { $0 === plugins.readingDates })
    }

    @Test("Cambiar el estado desde la fila rellena las fechas, y volver a Pendiente las borra")
    func statusFromRow() async throws {
        let plugin = await makePlugin()
        PluginRegistry.shared.register(plugin)
        let library = await makeLibrary()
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
        PluginRegistry.shared.register(plugin)
        let library = await makeLibrary()
        var book = try #require(library.books.first)

        book.title = "Rayuela (1963)"
        library.updateBook(book)
        #expect(plugin.dates(for: book.id) == nil)

        book.status = .finished
        library.updateBook(book)
        #expect(plugin.dates(for: book.id)?.startedAt != nil)
        #expect(plugin.dates(for: book.id)?.finishedAt != nil)

        library.removeBook(id: book.id)
        #expect(plugin.dates(for: book.id) == nil)
    }
}
#endif
