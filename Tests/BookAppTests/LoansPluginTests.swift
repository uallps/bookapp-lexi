#if Prestamos
import Foundation
import Testing
@testable import BookApp

@MainActor
@Suite("O4 · Préstamos")
struct LoansPluginTests {
    let fileURL = temporaryFile()
    let book = Book(title: "Rayuela")

    private func makePlugin() async -> LoansPlugin {
        let plugin = LoansPlugin(config: .forTests(), storage: JSONListStorage(fileURL: fileURL))
        await plugin.loadLoans()
        return plugin
    }

    @Test("Prestar, devolver y volver a prestar")
    func lendAndReturn() async {
        let plugin = await makePlugin()

        plugin.newPerson[book.id] = " Ana "
        plugin.lendToNewPerson(book.id)
        #expect(plugin.activeLoan(for: book.id)?.summary == "Prestado a Ana")
        #expect(plugin.newPerson[book.id] == nil)

        plugin.markReturned(book.id)
        #expect(plugin.activeLoan(for: book.id) == nil)

        plugin.lend(book.id, to: "Luis")
        #expect(plugin.items.map(\.person) == ["Luis"])
    }

    @Test("No se presta a un nombre vacío", arguments: ["", "   "])
    func emptyName(person: String) async {
        let plugin = await makePlugin()
        plugin.lend(book.id, to: person)
        #expect(plugin.items.isEmpty)
    }

    @Test("Un libro prestado no se presta otra vez")
    func alreadyLent() async {
        let plugin = await makePlugin()
        plugin.lend(book.id, to: "Ana")
        plugin.lend(book.id, to: "Luis")
        #expect(plugin.items.map(\.person) == ["Ana"])
    }

    @Test("Integración: al borrar un libro en la biblioteca se borra su préstamo y no el de otros")
    func deleteBook() async {
        let plugin = await makePlugin()
        let other = UUID()
        plugin.lend(book.id, to: "Ana")
        plugin.lend(other, to: "Luis")

        await makeLibrary([book], plugins: [plugin]).removeBook(id: book.id)
        #expect(plugin.items.map(\.bookID) == [other])
    }

    @Test("Los préstamos se conservan al volver a abrir")
    func persistence() async throws {
        let saved = Loan(bookID: book.id, person: "Ana", date: Date(timeIntervalSince1970: 1_795_716_000))
        try await JSONListStorage<Loan>(fileURL: fileURL).save([saved])

        let reopened = await makePlugin()
        #expect(reopened.activeLoan(for: book.id) == saved)
        try? FileManager.default.removeItem(at: fileURL)
    }
}
#endif
