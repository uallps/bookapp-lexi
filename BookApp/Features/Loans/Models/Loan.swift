#if Prestamos
import Foundation

/// O4 (Préstamos): a quién se ha prestado un libro y desde cuándo. Va aparte del libro y se une por su id.
/// Se guarda uno por libro, el último; al devolverlo queda marcado como devuelto.
struct Loan: Codable, Equatable {
    var bookID: UUID
    var person: String
    var date: Date
    var returned = false

    /// Ejemplo: «Prestado a Ana desde el 3 nov 2026».
    var detail: String {
        "\(summary) desde el \(date.formatted(date: .abbreviated, time: .omitted))"
    }

    /// Ejemplo: «Prestado a Ana».
    var summary: String { "Prestado a \(person)" }
}
#endif
