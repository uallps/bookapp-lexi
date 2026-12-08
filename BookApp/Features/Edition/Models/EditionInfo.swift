#if Edicion
import Foundation

/// O9 (Datos de edición): ISBN, editorial y año de un libro. Van aparte del libro y se unen por su id.
/// Se guarda lo que escribe el usuario aunque no sea válido: solo se le avisa.
struct EditionInfo: Codable, Equatable {
    var bookID: UUID
    var isbn: String = ""
    var publisher: String = ""
    var year: Int?

    var isEmpty: Bool {
        isbn.isBlank && publisher.isBlank && year == nil
    }

    /// Sin ISBN no hay nada que avisar.
    var hasInvalidISBN: Bool {
        !isbn.isBlank && !ISBN.isValid(isbn)
    }

    /// Un año razonable: desde la imprenta hasta el año que viene (novedades ya anunciadas).
    func hasInvalidYear(currentYear: Int = Calendar.current.component(.year, from: Date())) -> Bool {
        guard let year else { return false }
        return !(1450...(currentYear + 1)).contains(year)
    }

    /// Ejemplo: «Alianza (2019)». Si falta un dato se muestra el otro; un año no válido no se muestra.
    var summary: String? {
        let publisher = publisher.trimmingCharacters(in: .whitespacesAndNewlines)
        let year = hasInvalidYear() ? nil : year
        switch (publisher.isEmpty, year) {
        case (false, let year?): return "\(publisher) (\(year))"
        case (false, nil): return publisher
        case (true, let year?): return "Edición de \(year)"
        case (true, nil): return nil
        }
    }
}

private extension String {
    var isBlank: Bool { trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
}
#endif
