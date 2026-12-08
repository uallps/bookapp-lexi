#if Estadisticas
import Testing
@testable import BookApp

@MainActor
@Suite("F5 · Estadísticas")
struct LibraryStatisticsTests {
    @Test("Cuenta el total y los libros de cada estado")
    func counts() {
        let statistics = LibraryStatistics(books: [
            Book(title: "A"), Book(title: "B"), Book(title: "C"),
            Book(title: "D", status: .reading), Book(title: "E", status: .reading),
            Book(title: "F", status: .finished)
        ])
        #expect(statistics.total == 6)
        #expect(statistics.pending == 3)
        #expect(statistics.reading == 2)
        #expect(statistics.finished == 1)
    }

    @Test("Una biblioteca vacía está a cero")
    func empty() {
        #expect(LibraryStatistics(books: []).total == 0)
    }
}
#endif
