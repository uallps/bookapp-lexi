#if Categorias
import Foundation

/// F3 (Categorías): una categoría y los libros que tiene asignados. La asociación vive aquí,
/// no en el libro: un libro puede estar en varias categorías y no sabe que existen.
struct BookCategory: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var bookIDs: Set<UUID> = []
}
#endif
