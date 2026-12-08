#if Valoraciones
import Foundation

/// F4 (Valoraciones y reseñas): la valoración global de un libro. Va aparte del libro y se une por su id.
struct BookRating: Identifiable, Codable, Equatable {
    static let range = 1...5

    var bookID: UUID
    /// De 1 a 5.
    var stars: Int
    var review: String = ""

    var id: UUID { bookID }

    /// Ejemplo: «★★★★☆».
    var starsText: String {
        Self.range.map { $0 <= stars ? "★" : "☆" }.joined()
    }
}
#endif
