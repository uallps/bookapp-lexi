#if Estadisticas
import Foundation

/// F5 (Estadísticas): recuento de la biblioteca. Se calcula con los libros del Core:
/// no guarda nada ni necesita otras características.
struct LibraryStatistics: Equatable {
    let total: Int
    let pending: Int
    let reading: Int
    let finished: Int

    init(books: [Book]) {
        total = books.count
        pending = books.filter { $0.status == .pending }.count
        reading = books.filter { $0.status == .reading }.count
        finished = books.filter { $0.status == .finished }.count
    }
}
#endif
