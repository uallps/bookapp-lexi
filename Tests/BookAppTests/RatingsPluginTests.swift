#if Valoraciones
import Foundation
import Testing
@testable import BookApp

@MainActor
@Suite("F4 · Valoraciones y reseñas")
struct RatingsPluginTests {
    let fileURL = FileManager.default.temporaryDirectory
        .appendingPathComponent("ratings-\(UUID().uuidString).json")
    let book = Book(title: "La Regenta")

    private func makePlugin() async -> RatingsPlugin {
        let plugin = RatingsPlugin(storage: JSONListStorage(fileURL: fileURL))
        await plugin.loadRatings()
        return plugin
    }

    @Test("Cambiar las estrellas conserva la reseña")
    func modify() async {
        let plugin = await makePlugin()

        plugin.setStars(3, for: book.id)
        plugin.setReview("Vetusta es un personaje más", for: book.id)
        plugin.setStars(5, for: book.id)
        #expect(plugin.items == [BookRating(bookID: book.id, stars: 5, review: "Vetusta es un personaje más")])
    }

    @Test("Solo valen de 1 a 5 estrellas", arguments: [-1, 0, 6])
    func invalidStars(stars: Int) async {
        let plugin = await makePlugin()
        plugin.setStars(stars, for: book.id)
        #expect(plugin.rating(for: book.id) == nil)
    }

    @Test("Texto de las estrellas", arguments: [(1, "★☆☆☆☆"), (4, "★★★★☆"), (5, "★★★★★")])
    func starsText(stars: Int, text: String) {
        #expect(BookRating(bookID: book.id, stars: stars).starsText == text)
    }

    @Test("Un libro sin valorar no guarda reseña")
    func reviewNeedsStars() async {
        let plugin = await makePlugin()
        plugin.setReview("Sin estrellas", for: book.id)
        #expect(plugin.items.isEmpty)
    }

    @Test("Al borrar un libro se borra su valoración y no la de otros")
    func deleteBook() async {
        let plugin = await makePlugin()
        let other = UUID()
        plugin.setStars(4, for: book.id)
        plugin.setStars(2, for: other)

        plugin.willDeleteBook(book)
        #expect(plugin.items.map(\.bookID) == [other])
    }

    @Test("Las valoraciones se conservan al volver a abrir")
    func persistence() async throws {
        let saved = BookRating(bookID: book.id, stars: 4, review: "Para releer")
        try await JSONListStorage<BookRating>(fileURL: fileURL).save([saved])

        let reopened = await makePlugin()
        #expect(reopened.rating(for: book.id) == saved)
        try? FileManager.default.removeItem(at: fileURL)
    }
}
#endif
