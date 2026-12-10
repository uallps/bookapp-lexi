#if OpenLibrary
import Foundation

/// Los datos de un libro según Open Library: solo los campos que usa la app; el resto del JSON se ignora.
///
///     {"title": "1984", "number_of_pages": 328, "publish_date": "June 1, 1950", "publishers": ["Signet Classic"], …}
struct OpenLibraryBook: Decodable, Equatable {
    var title: String
    var pages: Int?
    var publishDate: String?
    var publishers: [String]

    /// Los nombres del JSON los eligió Open Library; en el código usamos los nuestros.
    enum CodingKeys: String, CodingKey {
        case title
        case pages = "number_of_pages"
        case publishDate = "publish_date"
        case publishers
    }

    init(title: String, pages: Int? = nil, publishDate: String? = nil, publishers: [String] = []) {
        self.title = title
        self.pages = pages
        self.publishDate = publishDate
        self.publishers = publishers
    }

    /// Algunas ediciones no traen editoriales o número de páginas: faltan, no es un error.
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        title = try container.decode(String.self, forKey: .title)
        pages = try container.decodeIfPresent(Int.self, forKey: .pages)
        publishDate = try container.decodeIfPresent(String.self, forKey: .publishDate)
        publishers = try container.decodeIfPresent([String].self, forKey: .publishers) ?? []
    }

    /// La primera editorial, si hay.
    var publisher: String? {
        publishers.first.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.flatMap { $0.isEmpty ? nil : $0 }
    }

    /// El año de la fecha, que llega en formatos distintos: "1950", "June 1, 1950", "2003-05-01".
    /// Es el primer grupo de cuatro cifras seguidas.
    var year: Int? {
        guard let publishDate else { return nil }
        var digits = ""
        for character in publishDate {
            if character.isASCII, character.isNumber {
                digits.append(character)
                if digits.count == 4 { return Int(digits) }
            } else {
                digits = ""
            }
        }
        return nil
    }

    /// Ejemplo: «328 páginas · Signet Classic (1950)». Vacío si no hay ninguno de los tres.
    var summary: String {
        var parts: [String] = []
        if let pages { parts.append("\(pages) páginas") }
        switch (publisher, year) {
        case (let publisher?, let year?): parts.append("\(publisher) (\(year))")
        case (let publisher?, nil): parts.append(publisher)
        case (nil, let year?): parts.append("Edición de \(year)")
        case (nil, nil): break
        }
        return parts.joined(separator: " · ")
    }
}

/// Cómo va la búsqueda de un libro en Open Library.
enum OpenLibraryLookup: Equatable {
    /// El ISBN de Edición está vacío o no es válido: no se llega a preguntar.
    case invalidISBN
    /// Esperando la respuesta.
    case searching
    /// Encontrado: sus datos ya están en Edición (y en Progreso, si el producto lo lleva).
    case found(OpenLibraryBook)
    /// El servidor responde, pero no conoce ese ISBN.
    case notFound
    /// Sin red, o el servidor falla: la app sigue funcionando y los datos se escriben a mano.
    case failed
}
#endif
