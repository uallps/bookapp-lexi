#if Notas
import Foundation
import Testing
@testable import BookApp

@MainActor
@Suite("F2 · Notas y citas")
struct NotesPluginTests {
    let fileURL = temporaryFile()
    let book = Book(title: "Rayuela")

    private func makePlugin() async -> NotesPlugin {
        let plugin = NotesPlugin(config: .forTests(), storage: JSONListStorage(fileURL: fileURL))
        await plugin.loadNotes()
        return plugin
    }

    @Test("Crear, editar y eliminar una nota")
    func createEditRemove() async throws {
        let plugin = await makePlugin()

        plugin.add(.note, to: book.id)
        let note = try #require(plugin.notes(for: book.id).first)
        plugin.setText("Releer el capítulo 7", id: note.id)
        #expect(plugin.notes(for: book.id).map(\.text) == ["Releer el capítulo 7"])

        plugin.remove(id: note.id)
        #expect(plugin.notes(for: book.id).isEmpty)
    }

    @Test("Mientras haya una nota vacía no se crea otra")
    func singleBlankNote() async {
        let plugin = await makePlugin()

        plugin.add(.note, to: book.id)
        plugin.add(.note, to: book.id)
        plugin.add(.quote, to: book.id)
        #expect(plugin.notes(for: book.id).map(\.kind) == [.note, .quote])
    }

    @Test("El resumen cuenta notas y citas escritas")
    func summary() async {
        let plugin = await makePlugin()
        #expect(plugin.summary(for: book.id) == nil)

        for (kind, text) in [(BookNote.Kind.note, "Una"), (.note, "Otra"), (.quote, "Andábamos sin buscarnos")] {
            plugin.add(kind, to: book.id)
            plugin.setText(text, id: plugin.items.last!.id)
        }
        plugin.add(.quote, to: book.id)
        #expect(plugin.summary(for: book.id) == "2 notas · 1 cita")
    }

    @Test("Integración: al borrar un libro en la biblioteca se borran sus notas y no las de otros")
    func deleteBook() async {
        let plugin = await makePlugin()
        let other = UUID()
        plugin.add(.note, to: book.id)
        plugin.add(.note, to: other)

        await makeLibrary([book], plugins: [plugin]).removeBook(id: book.id)
        #expect(plugin.items.map(\.bookID) == [other])
    }

    @Test("Las notas se conservan al volver a abrir, salvo las vacías")
    func persistence() async throws {
        let saved = BookNote(bookID: book.id, kind: .quote, text: "Andábamos sin buscarnos")
        try await JSONListStorage<BookNote>(fileURL: fileURL)
            .save([saved, BookNote(bookID: book.id, kind: .note, text: "  ")])

        let reopened = await makePlugin()
        #expect(reopened.items == [saved])
        try? FileManager.default.removeItem(at: fileURL)
    }
}
#endif
