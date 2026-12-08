#if Progreso
import Foundation
import Testing
@testable import BookApp

/// Progreso en memoria, para que las pruebas no escriban en la carpeta Documentos.
private final class MemoryProgressStorage: ProgressStorageProvider {
    var stored: [BookProgress] = []
    func loadProgress() async throws -> [BookProgress] { stored }
    func saveProgress(_ progress: [BookProgress]) async throws { stored = progress }
}

@MainActor
@Suite("F1 · Progreso")
struct ProgressPluginTests {
    let book = Book(title: "Rayuela")

    private func makePlugin() async -> ProgressPlugin {
        let plugin = ProgressPlugin(config: .forTests(), storageProvider: MemoryProgressStorage())
        await plugin.loadProgress()
        plugin.start(bookID: book.id)
        return plugin
    }

    @Test("La página actual no se sale de 0 ni del total")
    func advance() async {
        let plugin = await makePlugin()
        plugin.advance(bookID: book.id, by: -10)
        #expect(plugin.progress(for: book.id)?.currentPage == 0)
        plugin.advance(bookID: book.id, by: 1000)
        #expect(plugin.progress(for: book.id)?.currentPage == 300)
    }

    @Test("Cambiar el total recalcula el porcentaje y conserva la página")
    func total() async {
        let plugin = await makePlugin()
        plugin.advance(bookID: book.id, by: 50)

        for text in ["2", "20", "200", "200x"] { plugin.setTotalPages(text, for: book.id) }
        #expect(plugin.progress(for: book.id)?.summary == "Progreso: 50/200 págs. (25%)")
    }

    @Test("Sin total no hay porcentaje ni máximo")
    func noTotal() async {
        let plugin = await makePlugin()
        plugin.setTotalPages("", for: book.id)
        plugin.advance(bookID: book.id, by: 350)
        #expect(plugin.progress(for: book.id)?.summary == "Progreso: 350 págs.")
    }

    @Test("Integración: al borrar un libro en la biblioteca se borra su progreso")
    func deleteBook() async {
        let plugin = await makePlugin()
        await makeLibrary([book], plugins: [plugin]).removeBook(id: book.id)
        #expect(plugin.items.isEmpty)
    }
}
#endif
