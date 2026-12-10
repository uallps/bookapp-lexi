#if OpenLibrary
import Foundation
import Testing
@testable import BookApp

/// Doble de Open Library: responde lo que le digamos y apunta qué ISBN le han pedido.
/// Ninguna prueba sale a internet.
final class StubLookupService: BookLookupService {
    var book: OpenLibraryBook?
    var error: Error?
    private(set) var requestedISBNs: [String] = []

    init(book: OpenLibraryBook? = nil, error: Error? = nil) {
        self.book = book
        self.error = error
    }

    func book(isbn: String) async throws -> OpenLibraryBook? {
        requestedISBNs.append(isbn)
        if let error { throw error }
        return book
    }
}

@MainActor
@Suite("Sesión 11 · Open Library")
struct OpenLibraryPluginTests {
    let book = Book(title: "Cien años de soledad", author: "Gabriel García Márquez")
    let isbn = "978-0-06-088328-7"
    let found = OpenLibraryBook(title: "One Hundred Years of Solitude", pages: 448,
                                publishDate: "February 21, 2006", publishers: ["Harper Perennial Modern Classics"])

    /// El plugin con un doble de la red, la edición en un fichero temporal y el interruptor
    /// en unos ajustes propios. Apunta las páginas que pasaría a F1.
    private func makePlugin(_ service: StubLookupService, isbn: String? = nil)
        async -> (OpenLibraryPlugin, EditionPlugin, PagesSpy) {
        let edition = EditionPlugin(config: .forTests(), storage: JSONListStorage(fileURL: temporaryFile()))
        await edition.loadEditions()
        edition.update(EditionInfo(bookID: book.id, isbn: isbn ?? self.isbn))
        let pages = PagesSpy()
        let plugin = OpenLibraryPlugin(edition: edition, service: service,
                                       defaults: UserDefaults(suiteName: "BookAppTests.\(UUID().uuidString)")!,
                                       foundPages: { pages.calls.append(($0, $1)) })
        return (plugin, edition, pages)
    }

    final class PagesSpy {
        var calls: [(UUID, Int)] = []
    }

    // MARK: - Respuesta del servidor

    @Test("El JSON de Open Library se convierte con nuestros nombres (CodingKeys)")
    func decodes() throws {
        let json = """
        {"title": "1984", "number_of_pages": 328, "publish_date": "June 1, 1950",
         "publishers": ["Signet Classic"], "key": "/books/OL1M", "isbn_13": ["9780451524935"]}
        """
        let decoded = try JSONDecoder().decode(OpenLibraryBook.self, from: Data(json.utf8))
        #expect(decoded == OpenLibraryBook(title: "1984", pages: 328, publishDate: "June 1, 1950",
                                           publishers: ["Signet Classic"]))
    }

    @Test("Si faltan páginas o editoriales no es un error")
    func decodesMissingFields() throws {
        let decoded = try JSONDecoder().decode(OpenLibraryBook.self, from: Data(#"{"title": "1984"}"#.utf8))
        #expect(decoded.pages == nil)
        #expect(decoded.publisher == nil)
        #expect(decoded.year == nil)
    }

    @Test("El año sale de fechas con formatos distintos", arguments: [
        ("1961", 1961), ("June 1, 1950", 1950), ("2003-05-01", 2003), ("20 Luglio 2026", 2026), ("s. f.", nil),
    ] as [(String, Int?)])
    func year(date: String, expected: Int?) {
        #expect(OpenLibraryBook(title: "", publishDate: date).year == expected)
    }

    @Test("La dirección lleva el ISBN sin guiones")
    func url() {
        #expect(OpenLibraryService.url(isbn: "978-0-06-088328-7").absoluteString
                == "https://openlibrary.org/isbn/9780060883287.json")
        #expect(OpenLibraryService.url(isbn: "0-8044-2957-x").absoluteString
                == "https://openlibrary.org/isbn/080442957X.json")
    }

    // MARK: - Completar un libro

    @Test("Encontrado: rellena editorial y año en Edición y pasa las páginas a F1")
    func fillsMissingData() async {
        let (plugin, edition, pages) = await makePlugin(StubLookupService(book: found))
        await plugin.complete(bookID: book.id)

        #expect(plugin.lookup(for: book.id) == .found(found))
        #expect(edition.edition(for: book.id).publisher == "Harper Perennial Modern Classics")
        #expect(edition.edition(for: book.id).year == 2006)
        #expect(pages.calls.count == 1)
        #expect(pages.calls.first?.0 == book.id)
        #expect(pages.calls.first?.1 == 448)
    }

    @Test("Lo que ya ha escrito el usuario no se sobrescribe")
    func keepsUserData() async {
        let (plugin, edition, _) = await makePlugin(StubLookupService(book: found))
        edition.update(EditionInfo(bookID: book.id, isbn: isbn, publisher: "Debolsillo", year: 2015))
        await plugin.complete(bookID: book.id)

        #expect(edition.edition(for: book.id).publisher == "Debolsillo")
        #expect(edition.edition(for: book.id).year == 2015)
    }

    @Test("Un ISBN no válido no llega a preguntar a la red")
    func invalidISBN() async {
        let service = StubLookupService(book: found)
        let (plugin, edition, _) = await makePlugin(service, isbn: "123")
        await plugin.complete(bookID: book.id)

        #expect(plugin.lookup(for: book.id) == .invalidISBN)
        #expect(service.requestedISBNs.isEmpty)
        #expect(edition.edition(for: book.id).publisher.isEmpty)
    }

    @Test("Si Open Library no conoce el ISBN, se avisa y no se cambia nada")
    func notFound() async {
        let (plugin, edition, pages) = await makePlugin(StubLookupService(book: nil))
        await plugin.complete(bookID: book.id)

        #expect(plugin.lookup(for: book.id) == .notFound)
        #expect(edition.edition(for: book.id) == EditionInfo(bookID: book.id, isbn: isbn))
        #expect(pages.calls.isEmpty)
    }

    @Test("Sin red, la app sigue funcionando: se avisa y los datos quedan como estaban")
    func offline() async {
        let (plugin, edition, pages) = await makePlugin(StubLookupService(error: SimulatedError()))
        await plugin.complete(bookID: book.id)

        #expect(plugin.lookup(for: book.id) == .failed)
        #expect(edition.edition(for: book.id) == EditionInfo(bookID: book.id, isbn: isbn))
        #expect(pages.calls.isEmpty)

        // Se puede seguir escribiendo a mano.
        edition.setYear("1967", for: book.id)
        #expect(edition.edition(for: book.id).year == 1967)
    }

    @Test("Si el servidor falla (un 500), es como no tener red")
    func serverError() async {
        let (plugin, _, _) = await makePlugin(StubLookupService(error: OpenLibraryError(statusCode: 500)))
        await plugin.complete(bookID: book.id)
        #expect(plugin.lookup(for: book.id) == .failed)
    }

    @Test("Se pregunta por el ISBN que hay en Edición")
    func asksForEditionISBN() async {
        let service = StubLookupService(book: found)
        let (plugin, _, _) = await makePlugin(service)
        await plugin.complete(bookID: book.id)
        #expect(service.requestedISBNs == [isbn])
    }

    // MARK: - Ajustes y vistas

    @Test("Apagado por defecto; su interruptor se guarda y se ve aunque esté apagado")
    func setting() async {
        let defaults = UserDefaults(suiteName: "BookAppTests.\(UUID().uuidString)")!
        let config = AppConfig.forTests()
        config.setOn(true, forKey: EditionPlugin.settingKey)
        let edition = EditionPlugin(config: config, storage: JSONListStorage(fileURL: temporaryFile()))
        let plugin = OpenLibraryPlugin(edition: edition, service: StubLookupService(), defaults: defaults)
        #expect(!plugin.isEnabled)

        let registry = PluginRegistry()
        registry.register(plugin)
        #expect(registry.settingsViews().count == 1)
        #expect(registry.bookDetailViews(for: book).isEmpty)

        plugin.isOn = true
        #expect(defaults.bool(forKey: OpenLibraryPlugin.settingKey))
        #expect(registry.bookDetailViews(for: book).count == 1)

        // Sin la sección de Edición no hay ISBN: la de Open Library tampoco se ve.
        config.setOn(false, forKey: EditionPlugin.settingKey)
        #expect(!plugin.isEnabled)
    }

    @Test("El registro crea Open Library con el plugin de edición que requiere")
    func loadsWithEdition() throws {
        let registry = PluginRegistry()
        #expect(throws: PluginError.missingRequirement(plugin: "OpenLibraryPlugin", requires: "EditionPlugin")) {
            try registry.load([OpenLibraryPlugin.self], config: .forTests())
        }
    }
}
#endif
