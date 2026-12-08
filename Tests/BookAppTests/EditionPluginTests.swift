#if Edicion
import Foundation
import Testing
@testable import BookApp

@MainActor
@Suite("O9 · Datos de edición")
struct EditionPluginTests {
    let fileURL = FileManager.default.temporaryDirectory
        .appendingPathComponent("editions-\(UUID().uuidString).json")
    let book = Book(title: "1984")

    private func makePlugin() async -> EditionPlugin {
        let plugin = EditionPlugin(storage: JSONListStorage(fileURL: fileURL))
        await plugin.loadEditions()
        return plugin
    }

    @Test("ISBN válidos", arguments: ["978-0-306-40615-7", "9780306406157", "0-306-40615-2", "080442957X", "080442957x"])
    func validISBN(isbn: String) {
        #expect(ISBN.isValid(isbn))
    }

    @Test("ISBN no válidos", arguments: [
        "978-0-306-40615-8", "0-306-40615-3", "1234567890123", "97803064061", "X804429570", "978030640615X", "hola"
    ])
    func invalidISBN(isbn: String) {
        #expect(!ISBN.isValid(isbn))
    }

    @Test("Un ISBN incorrecto se guarda y se avisa; sin ISBN no hay aviso")
    func keepsInvalidISBN() async {
        let plugin = await makePlugin()
        #expect(!plugin.edition(for: book.id).hasInvalidISBN)

        plugin.update(EditionInfo(bookID: book.id, isbn: "123"))
        #expect(plugin.edition(for: book.id).isbn == "123")
        #expect(plugin.edition(for: book.id).hasInvalidISBN)
    }

    @Test("El año se escribe como texto y puede quedar vacío")
    func year() async {
        let plugin = await makePlugin()

        plugin.setYear("2019", for: book.id)
        plugin.setYear("2019a", for: book.id)
        #expect(plugin.edition(for: book.id).year == 2019)
        plugin.setYear("", for: book.id)
        #expect(plugin.edition(for: book.id).year == nil)
    }

    @Test("Años fuera de lo razonable", arguments: [(1449, true), (1450, false), (2027, false), (2028, true)])
    func yearRange(year: Int, invalid: Bool) {
        #expect(EditionInfo(bookID: book.id, year: year).hasInvalidYear(currentYear: 2026) == invalid)
    }

    @Test("Resumen de la fila")
    func summary() {
        #expect(EditionInfo(bookID: book.id, publisher: "Alianza", year: 2019).summary == "Alianza (2019)")
        #expect(EditionInfo(bookID: book.id, publisher: "Alianza", year: 20).summary == "Alianza")
        #expect(EditionInfo(bookID: book.id, year: 2019).summary == "Edición de 2019")
        #expect(EditionInfo(bookID: book.id, isbn: "9780306406157").summary == nil)
    }

    @Test("Vaciar todos los datos elimina el registro")
    func emptyRemoves() async {
        let plugin = await makePlugin()
        plugin.update(EditionInfo(bookID: book.id, publisher: "Alianza"))
        #expect(plugin.items.count == 1)
        plugin.update(EditionInfo(bookID: book.id))
        #expect(plugin.items.isEmpty)
    }

    @Test("Al borrar un libro se borra su edición y no la de otros")
    func deleteBook() async {
        let plugin = await makePlugin()
        let other = UUID()
        plugin.update(EditionInfo(bookID: book.id, publisher: "Alianza"))
        plugin.update(EditionInfo(bookID: other, publisher: "Cátedra"))

        plugin.willDeleteBook(book)
        #expect(plugin.items.map(\.bookID) == [other])
    }

    @Test("Los datos se conservan al volver a abrir")
    func persistence() async throws {
        let saved = EditionInfo(bookID: book.id, isbn: "9780306406157", publisher: "Alianza", year: 2019)
        try await JSONListStorage<EditionInfo>(fileURL: fileURL).save([saved])

        let reopened = await makePlugin()
        #expect(reopened.items == [saved])
        try? FileManager.default.removeItem(at: fileURL)
    }
}
#endif
