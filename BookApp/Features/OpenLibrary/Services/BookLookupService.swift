#if OpenLibrary
import Foundation
// En Linux y Windows, URLSession vive en un módulo aparte de Foundation.
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

/// De dónde salen los datos de un libro. El plugin solo conoce este protocolo: la app usa
/// el servicio de red y las pruebas un doble que no sale a internet.
protocol BookLookupService {
    /// El libro con ese ISBN; `nil` si el servicio no lo conoce.
    func book(isbn: String) async throws -> OpenLibraryBook?
}

/// El servidor ha respondido, pero ni con un 200 ni con un 404.
struct OpenLibraryError: Error, Equatable {
    let statusCode: Int
}

/// Pide los datos de un libro a la API pública de Open Library (https://openlibrary.org), sin clave:
///
///     GET https://openlibrary.org/isbn/9780451524935.json
///
/// El servidor redirige a la ficha de la edición; URLSession sigue la redirección sola.
final class OpenLibraryService: BookLookupService {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    /// La dirección de un ISBN, sin guiones ni espacios.
    static func url(isbn: String) -> URL {
        let digits = isbn.uppercased().filter { $0.isNumber || $0 == "X" }
        return URL(string: "https://openlibrary.org/isbn/\(digits).json")!
    }

    func book(isbn: String) async throws -> OpenLibraryBook? {
        var request = URLRequest(url: Self.url(isbn: isbn))
        // Sin respuesta en 15 segundos se da por perdida: la app no se queda esperando.
        request.timeoutInterval = 15
        // `await`: espera la respuesta sin bloquear la interfaz. `try`: sin red, lanza un error.
        let (data, response) = try await session.data(for: request)
        let statusCode = (response as? HTTPURLResponse)?.statusCode ?? 0
        switch statusCode {
        case 200: return try JSONDecoder().decode(OpenLibraryBook.self, from: data)
        case 404: return nil
        default: throw OpenLibraryError(statusCode: statusCode)
        }
    }
}
#endif
