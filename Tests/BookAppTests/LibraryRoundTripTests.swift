#if Exportar && Importar
import Foundation
import Testing
@testable import BookApp

@MainActor
@Suite("O7 y O8 · Ida y vuelta")
struct LibraryRoundTripTests {
    @Test("Exportar, vaciar la biblioteca e importar deja los mismos libros")
    func roundTrip() {
        let books = [
            Book(title: "Rayuela", author: "Julio Cortázar", status: .reading),
            Book(title: "Yo, robot", author: "Isaac Asimov", status: .finished),
            Book(title: "Los \"otros\"", author: ""),
            Book(title: "Dos\nlíneas", author: "Anónimo")
        ]
        let result = LibraryImporter.parse(LibraryExporter.csv(for: books))
        #expect(result.ignored == 0)
        #expect(result.books.map(\.title) == books.map(\.title))
        #expect(result.books.map(\.author) == books.map(\.author))
        #expect(result.books.map(\.status) == books.map(\.status))
    }
}
#endif
