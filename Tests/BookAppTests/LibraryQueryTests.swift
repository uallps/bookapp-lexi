#if Busqueda
import Testing
@testable import BookApp

@MainActor
@Suite("O6 · Búsqueda y ordenación")
struct LibraryQueryTests {
    let books = [
        Book(title: "Rayuela", author: "Julio Cortázar", status: .reading),
        Book(title: "1984", author: "George Orwell"),
        Book(title: "Ficciones", author: "Jorge Luis Borges", status: .finished)
    ]

    @Test("Con la búsqueda vacía se ve toda la biblioteca, ordenada por título")
    func emptyQuery() {
        #expect(LibraryQuery().apply(to: books).map(\.title) == ["1984", "Ficciones", "Rayuela"])
    }

    @Test("Busca por título o autor sin distinguir mayúsculas")
    func search() {
        let query = LibraryQuery()
        query.text = " ORWELL "
        #expect(query.apply(to: books).map(\.title) == ["1984"])
        query.text = "rayu"
        #expect(query.apply(to: books).map(\.title) == ["Rayuela"])
        query.text = "Galdós"
        #expect(query.apply(to: books).isEmpty)
    }

    @Test("El orden pasa por Título, Autor y Estado")
    func order() {
        let query = LibraryQuery()
        query.order = query.order.next
        #expect(query.order == .author)
        #expect(query.apply(to: books).map(\.title) == ["1984", "Ficciones", "Rayuela"])
        query.order = query.order.next
        #expect(query.order == .status)
        #expect(query.apply(to: books).last?.status == .pending)
        #expect(query.order.next == .title)
    }
}
#endif
