#if Valoraciones
import SwiftUI
import Observation

/// Plugin F4 (Valoraciones y reseñas). Guarda una valoración por libro en su propio fichero
/// y, como plugin de datos, la borra cuando se borra el libro.
@Observable
final class RatingsPlugin: DataPlugin {
    /// Clave de su interruptor en Ajustes. La guarda `AppConfig` sin saber de quién es.
    static let settingKey = "enableRatings"

    let name = "Valoraciones y reseñas"

    /// Las valoraciones guardadas. Cada cambio se guarda.
    private(set) var items: [BookRating] = [] {
        didSet { save() }
    }

    @ObservationIgnored private let config: AppConfig
    @ObservationIgnored private let storage: JSONListStorage<BookRating>
    @ObservationIgnored private var loaded = false

    /// El que usa el registro al cargar el manifiesto.
    convenience init(context: PluginContext) {
        self.init(config: context.config)
    }

    /// Por defecto guarda en ratings.json; en pruebas se le pasa otro fichero.
    init(config: AppConfig, storage: JSONListStorage<BookRating>? = nil) {
        self.config = config
        self.storage = storage ?? JSONListStorage(filename: "ratings.json")
        _Concurrency.Task { await loadRatings() }
    }

    /// Carga las valoraciones guardadas, solo la primera vez.
    func loadRatings() async {
        guard !loaded else { return }
        loaded = true
        do {
            items = try await storage.load()
        } catch {
            print("\(name): no se han cargado las valoraciones: \(error)")
        }
    }

    /// La valoración de un libro, si tiene.
    func rating(for bookID: UUID) -> BookRating? {
        items.first { $0.bookID == bookID }
    }

    /// Pone o cambia las estrellas y conserva la reseña. Fuera de 1 a 5 no hace nada.
    func setStars(_ stars: Int, for bookID: UUID) {
        guard BookRating.range.contains(stars) else { return }
        if let index = items.firstIndex(where: { $0.bookID == bookID }) {
            items[index].stars = stars
        } else {
            items.append(BookRating(bookID: bookID, stars: stars))
        }
    }

    /// Cambia la reseña de un libro ya valorado.
    func setReview(_ review: String, for bookID: UUID) {
        guard let index = items.firstIndex(where: { $0.bookID == bookID }), items[index].review != review else { return }
        items[index].review = review
    }

    /// Quita la valoración y su reseña.
    func remove(for bookID: UUID) {
        items.removeAll { $0.bookID == bookID }
    }

    // MARK: - DataPlugin: el registro nos avisa al borrar un libro

    func willDeleteBook(_ book: Book) {
        guard rating(for: book.id) != nil else { return }
        remove(for: book.id)
        print("\(name): borrada la valoración de «\(book.title)»")
    }

    func didDeleteBook(id: UUID) {}

    private func save() {
        let items = items
        _Concurrency.Task {
            do {
                try await storage.save(items)
            } catch {
                print("\(name): no se han guardado las valoraciones: \(error)")
            }
        }
    }
}

// MARK: - ViewPlugin: las vistas que aporta

extension RatingsPlugin: ViewPlugin {
    var isEnabled: Bool { config.isOn(Self.settingKey) }

    func bookRowView(for book: Book) -> (some View)? {
        rating(for: book.id).map { Text($0.starsText).lexiRowCaption(color: LexiTheme.amber) }
    }

    func bookDetailView(for book: Book) -> (some View)? {
        BookRatingSection(plugin: self, bookID: book.id)
            .inlinedOnWindows()
    }

    func settingsView() -> some View {
        Toggle("F4: Valoraciones", isOn: config.binding(forKey: Self.settingKey))
    }
}
#endif
