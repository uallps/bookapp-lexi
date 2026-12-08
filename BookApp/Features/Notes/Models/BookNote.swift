#if Notas
import Foundation

/// F2 (Notas y citas): una anotación personal. Va aparte del libro y se une por su id:
/// un libro puede tener varias y no sabe que existen.
struct BookNote: Identifiable, Codable, Equatable {
    enum Kind: String, Codable {
        case note = "Nota"
        case quote = "Cita"
    }

    var id = UUID()
    var bookID: UUID
    var kind: Kind
    var text: String = ""

    /// Sin nada escrito todavía (o solo espacios).
    var isBlank: Bool {
        text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}
#endif
