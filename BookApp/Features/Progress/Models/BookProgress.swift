#if Progreso
import Foundation

/// F1 (Progreso): datos propios de la característica. Van aparte del libro:
/// el libro no sabe que existen, y se enlazan por su id.
struct BookProgress: Identifiable, Codable {
    var bookID: UUID
    var totalPages: Int
    var currentPage: Int

    var id: UUID { bookID }

    /// Ejemplo: «Progreso: 120/300 págs. (40%)».
    /// Sin un total válido no hay porcentaje: «Progreso: 120 págs.».
    var summary: String {
        guard totalPages > 0 else { return "Progreso: \(currentPage) págs." }
        let percent = min(currentPage * 100 / totalPages, 100)
        return "Progreso: \(currentPage)/\(totalPages) págs. (\(percent)%)"
    }
}
#endif
