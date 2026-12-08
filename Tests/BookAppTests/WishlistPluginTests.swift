#if Deseos
import Foundation
import Testing
@testable import BookApp

@MainActor
@Suite("O2 · Lista de deseos")
struct WishlistPluginTests {
    @Test("Pasar a la biblioteca crea un libro pendiente y quita el deseo")
    func promote() async throws {
        let filename = "wishlist-\(UUID().uuidString).json"
        defer { removeFromDocuments(filename) }
        let library = BookListViewModel(storageProvider: MockStorageProvider())
        await library.loadBooks()
        let wishlist = WishlistPlugin(filename: filename)
        wishlist.add(title: " Solaris ", author: "Stanisław Lem", note: "")
        let wish = try #require(wishlist.items.first)

        wishlist.promote(id: wish.id, addBook: { library.addBook(title: $0, author: $1) })
        #expect(wishlist.items.isEmpty)
        #expect(library.books.last?.title == "Solaris")
        #expect(library.books.last?.status == .pending)
    }

    @Test("Se edita, se conserva al volver a abrir y no admite títulos vacíos")
    func persistence() throws {
        let filename = "wishlist-\(UUID().uuidString).json"
        defer { removeFromDocuments(filename) }
        let wishlist = WishlistPlugin(filename: filename)
        wishlist.add(title: "   ", author: "Nadie", note: "")
        #expect(wishlist.items.isEmpty)

        wishlist.add(title: "Solaris", author: "Stanisław Lem", note: "")
        var wish = try #require(wishlist.items.first)
        wish.note = "Edición de bolsillo"
        wishlist.update(wish)
        #expect(WishlistPlugin(filename: filename).items.map(\.note) == ["Edición de bolsillo"])
    }
}
#endif
