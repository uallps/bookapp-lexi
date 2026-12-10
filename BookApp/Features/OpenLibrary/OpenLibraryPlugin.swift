#if OpenLibrary
import SwiftUI
import Observation

/// Característica de la sesión 11 (Open Library): completa los datos de un libro a partir de su ISBN,
/// preguntando por internet a Open Library (`BookLookupService`).
///
/// No guarda datos propios: el ISBN, la editorial y el año son de O9 (Datos de edición), así que
/// la requiere. Si el producto lleva F1 (Progreso), rellena también el total de páginas.
/// El núcleo no sabe que ninguno existe.
@Observable
final class OpenLibraryPlugin: ViewPlugin {
    /// «Open Library requiere O9»: el registro no carga un producto que lleve este plugin sin el
    /// de edición, y crea antes el de edición.
    static var requires: [any FeaturePlugin.Type] { [EditionPlugin.self] }

    /// Dónde guarda su interruptor. Es del plugin: lo guarda él, no `AppConfig`.
    static let settingKey = "enableOpenLibrary"

    let name = "Open Library"

    /// El interruptor de Ajustes. Apagado por defecto, como las demás características.
    var isOn: Bool {
        didSet {
            defaults.set(isOn, forKey: Self.settingKey)
            // En Linux y Windows, UserDefaults escribe en disco más tarde: lo forzamos ya.
            defaults.synchronize()
        }
    }

    /// Cómo va la búsqueda de cada libro. No se guarda: al volver a abrir la app empieza vacía.
    private(set) var lookups: [UUID: OpenLibraryLookup] = [:]

    @ObservationIgnored private let edition: EditionPlugin
    @ObservationIgnored private let service: BookLookupService
    @ObservationIgnored private let defaults: UserDefaults
    /// Lo que se hace con el número de páginas encontrado (F1, si el producto la lleva).
    @ObservationIgnored private let foundPages: (UUID, Int) -> Void

    /// El que usa el registro al cargar el manifiesto. El plugin de edición ya está creado:
    /// lo ha declarado en `requires`.
    convenience init(context: PluginContext) {
        guard let edition = context.plugin(EditionPlugin.self) else {
            fatalError("Open Library requiere el plugin de datos de edición (O9)")
        }
#if Progreso
        // F1 no es obligatoria: si el producto la lleva, se le pide al registro al usarla.
        // Solo se rellena el total si el libro aún no tiene progreso o no tiene total.
        let registry = context.registry
        self.init(edition: edition, foundPages: { bookID, pages in
            guard let progress = registry.plugin(ProgressPlugin.self) else { return }
            if let current = progress.progress(for: bookID) {
                guard current.totalPages == 0 else { return }
                progress.setTotalPages(String(pages), for: bookID)
            } else {
                progress.start(bookID: bookID, totalPages: pages)
            }
        })
#else
        self.init(edition: edition)
#endif
    }

    /// Las pruebas eligen el servicio (un doble) y dónde se guarda el interruptor.
    init(edition: EditionPlugin,
         service: BookLookupService = OpenLibraryService(),
         defaults: UserDefaults = .standard,
         foundPages: @escaping (UUID, Int) -> Void = { _, _ in }) {
        self.edition = edition
        self.service = service
        self.defaults = defaults
        self.foundPages = foundPages
        isOn = defaults.object(forKey: Self.settingKey) as? Bool ?? false
    }

    // MARK: - Búsqueda

    /// Cómo va la búsqueda de un libro; `nil` si no se ha buscado.
    func lookup(for bookID: UUID) -> OpenLibraryLookup? {
        lookups[bookID]
    }

    /// Busca el libro por el ISBN de Edición y rellena los datos que falten. Lo que ya ha
    /// escrito el usuario no se toca. Si falla (sin red, por ejemplo), la app sigue igual.
    func complete(bookID: UUID) async {
        let isbn = edition.edition(for: bookID).isbn
        guard ISBN.isValid(isbn) else {
            lookups[bookID] = .invalidISBN
            return
        }
        lookups[bookID] = .searching
        do {
            guard let book = try await service.book(isbn: isbn) else {
                lookups[bookID] = .notFound
                return
            }
            fill(bookID: bookID, with: book)
            lookups[bookID] = .found(book)
            print("\(name): encontrado «\(book.title)» (\(isbn))")
        } catch {
            lookups[bookID] = .failed
            print("\(name): no se ha podido consultar \(isbn): \(error)")
        }
    }

    /// Pasa a Edición la editorial y el año que falten, y a F1 el número de páginas.
    private func fill(bookID: UUID, with book: OpenLibraryBook) {
        var info = edition.edition(for: bookID)
        if info.publisher.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, let publisher = book.publisher {
            info.publisher = publisher
        }
        if info.year == nil, let year = book.year {
            info.year = year
        }
        edition.update(info)
        if let pages = book.pages, pages > 0 {
            foundPages(bookID, pages)
        }
    }

    // MARK: - ViewPlugin: las vistas que aporta

    /// Sin la sección de Edición no hay ISBN que consultar.
    var isEnabled: Bool { isOn && edition.isEnabled }

    func bookDetailView(for book: Book) -> (some View)? {
        BookOpenLibrarySection(plugin: self, bookID: book.id)
            .inlinedOnWindows()
    }

    func settingsView() -> some View {
        Toggle("Open Library: completar por ISBN", isOn: Binding(
            get: { self.isOn },
            set: { self.isOn = $0 }
        ))
    }
}
#endif
