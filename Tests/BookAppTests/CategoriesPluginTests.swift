#if Categorias
import Foundation
import Testing
@testable import BookApp

@MainActor
@Suite("F3 · Categorías")
struct CategoriesPluginTests {
    let fileURL = FileManager.default.temporaryDirectory
        .appendingPathComponent("categories-\(UUID().uuidString).json")
    let book = Book(title: "Ficciones")
    let other = Book(title: "Pedro Páramo")

    private func makePlugin() async -> CategoriesPlugin {
        let plugin = CategoriesPlugin(storage: JSONListStorage(fileURL: fileURL))
        await plugin.loadCategories()
        return plugin
    }

    @Test("Crear una categoría le asigna el libro y vacía el campo")
    func create() async {
        let plugin = await makePlugin()

        plugin.newName[book.id] = "  Cuentos "
        plugin.createFromNewName(assigning: book.id)
        #expect(plugin.items.map(\.name) == ["Cuentos"])
        #expect(plugin.summary(for: book.id) == "Categoría: Cuentos")
        #expect(plugin.newName[book.id] == nil)
    }

    @Test("No se crean categorías sin nombre ni repetidas")
    func invalidNames() async {
        let plugin = await makePlugin()

        plugin.create(named: "   ", assigning: book.id)
        #expect(plugin.items.isEmpty)

        plugin.create(named: "Cuentos", assigning: book.id)
        plugin.create(named: "CUENTOS", assigning: other.id)
        #expect(plugin.items.count == 1)
        #expect(plugin.isAssigned(other.id, to: plugin.items[0].id))
    }

    @Test("Asignar y desasignar un libro")
    func assign() async {
        let plugin = await makePlugin()
        plugin.create(named: "Novela", assigning: other.id)
        plugin.create(named: "Clásicos", assigning: book.id)
        let novel = plugin.items[1].id

        plugin.setAssigned(true, bookID: book.id, to: novel)
        #expect(plugin.summary(for: book.id) == "Categorías: Clásicos, Novela")
        plugin.setAssigned(false, bookID: book.id, to: novel)
        #expect(plugin.summary(for: book.id) == "Categoría: Clásicos")
    }

    @Test("El filtro recorre Todas → cada categoría → Todas")
    func filter() async {
        let plugin = await makePlugin()
        let books = [book, other]
        plugin.create(named: "Cuentos", assigning: book.id)
        plugin.create(named: "Novela", assigning: other.id)

        #expect(plugin.filterLabel == "Todas")
        #expect(books.filter(plugin.matches).count == 2)
        plugin.selectNext()
        #expect(plugin.filterLabel == "Cuentos")
        #expect(books.filter(plugin.matches).map(\.id) == [book.id])
        plugin.selectNext()
        #expect(books.filter(plugin.matches).map(\.id) == [other.id])
        plugin.selectNext()
        #expect(plugin.filterLabel == "Todas")
    }

    @Test("Al eliminar la categoría del filtro se vuelve a ver todo")
    func removeSelected() async {
        let plugin = await makePlugin()
        plugin.create(named: "Cuentos", assigning: book.id)
        plugin.selectNext()

        plugin.remove(id: plugin.items[0].id)
        #expect(plugin.items.isEmpty)
        #expect([book, other].filter(plugin.matches).count == 2)
    }

    @Test("Al borrar un libro se desasigna, y la categoría se conserva")
    func deleteBook() async {
        let plugin = await makePlugin()
        plugin.create(named: "Cuentos", assigning: book.id)
        plugin.create(named: "Cuentos", assigning: other.id)

        plugin.willDeleteBook(book)
        #expect(plugin.items.map(\.bookIDs) == [[other.id]])
    }

    @Test("Las categorías se conservan al volver a abrir")
    func persistence() async throws {
        let saved = BookCategory(name: "Cuentos", bookIDs: [book.id])
        try await JSONListStorage<BookCategory>(fileURL: fileURL).save([saved])

        let reopened = await makePlugin()
        #expect(reopened.items == [saved])
        #expect(reopened.filterLabel == "Todas")
        try? FileManager.default.removeItem(at: fileURL)
    }
}
#endif
