#if Deseos
import Foundation
import Testing
@testable import BookApp

@MainActor
@Suite("O2 · Lista de deseos")
struct WishlistPluginTests {
    @Test("Pasar a la biblioteca crea un libro pendiente y quita el deseo")
    func promote() async throws {
        let fileURL = temporaryFile()
        defer { try? FileManager.default.removeItem(at: fileURL) }
        let library = await makeLibrary()
        let wishlist = WishlistPlugin(config: .forTests(), fileURL: fileURL)
        wishlist.add(title: " Solaris ", author: "Stanisław Lem", note: "")
        let wish = try #require(wishlist.items.first)

        wishlist.promote(id: wish.id, addBook: library.addBook)
        #expect(wishlist.items.isEmpty)
        #expect(library.books.last?.title == "Solaris")
        #expect(library.books.last?.status == .pending)
    }

    @Test("Se edita, se conserva al volver a abrir y no admite títulos vacíos")
    func persistence() throws {
        let fileURL = temporaryFile()
        defer { try? FileManager.default.removeItem(at: fileURL) }
        let wishlist = WishlistPlugin(config: .forTests(), fileURL: fileURL)
        wishlist.add(title: "   ", author: "Nadie", note: "")
        #expect(wishlist.items.isEmpty)

        wishlist.add(title: "Solaris", author: "Stanisław Lem", note: "")
        var wish = try #require(wishlist.items.first)
        wish.note = "Edición de bolsillo"
        wishlist.update(wish)
        #expect(WishlistPlugin(config: .forTests(), fileURL: fileURL).items.map(\.note) == ["Edición de bolsillo"])
    }
}
#endif
