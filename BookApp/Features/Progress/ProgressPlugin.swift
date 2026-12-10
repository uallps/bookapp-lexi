#if Progreso
import SwiftUI
import Observation

/// Plugin F1 (Progreso). Guarda el progreso de cada libro en su propio fichero y,
/// como plugin de datos, lo borra cuando se borra el libro.
@Observable
final class ProgressPlugin: DataPlugin {
    /// Clave de su interruptor en Ajustes. La guarda `AppConfig` sin saber de quién es.
    static let settingKey = "enableProgress"

    let name = "Progreso de lectura"

    /// Los progresos guardados. Cada cambio se guarda.
    private(set) var items: [BookProgress] = [] {
        didSet { save() }
    }

    @ObservationIgnored private let config: AppConfig
    @ObservationIgnored private let storageProvider: ProgressStorageProvider
    @ObservationIgnored private var loaded = false

    /// El que usa el registro al cargar el manifiesto.
    convenience init(context: PluginContext) {
        self.init(config: context.config)
    }

    init(config: AppConfig, storageProvider: ProgressStorageProvider = JSONProgressStorageProvider()) {
        self.config = config
        self.storageProvider = storageProvider
        _Concurrency.Task { await loadProgress() }
    }

    /// Carga el progreso guardado, solo la primera vez. Si no hay fichero, no hay progreso.
    func loadProgress() async {
        guard !loaded else { return }
        loaded = true
        do {
            items = try await storageProvider.loadProgress()
        } catch {
            print("No se ha cargado el progreso: \(error)")
        }
    }

    /// El progreso de un libro, si tiene.
    func progress(for bookID: UUID) -> BookProgress? {
        items.first { $0.bookID == bookID }
    }

    /// Empieza a registrar el progreso de un libro, en la página 0.
    func start(bookID: UUID, totalPages: Int = 300) {
        guard progress(for: bookID) == nil else { return }
        items.append(BookProgress(bookID: bookID, totalPages: totalPages, currentPage: 0))
    }

    /// El total se escribe como texto: vacío es «sin total» (0) y lo que no es un número se ignora.
    /// No cambia la página actual, para no perderla mientras se escribe.
    func setTotalPages(_ text: String, for bookID: UUID) {
        let text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let total = text.isEmpty ? 0 : Int(text), (0...100_000).contains(total),
              let index = items.firstIndex(where: { $0.bookID == bookID }),
              items[index].totalPages != total else { return }
        items[index].totalPages = total
    }

    /// Suma (o resta) páginas, sin salirse de 0...totalPages. Sin total no hay máximo.
    func advance(bookID: UUID, by pages: Int) {
        guard let index = items.firstIndex(where: { $0.bookID == bookID }) else { return }
        let page = items[index].currentPage + pages
        let total = items[index].totalPages
        items[index].currentPage = min(max(page, 0), total > 0 ? total : .max)
    }

    // MARK: - DataPlugin: el registro nos avisa al borrar un libro

    func willDeleteBook(_ book: Book) {
        guard progress(for: book.id) != nil else { return }
        items.removeAll { $0.bookID == book.id }
        print("\(name): borrado el progreso de «\(book.title)»")
    }

    func didDeleteBook(id: UUID) {
        print("\(name): el libro \(id) ya no existe")
    }

    private func save() {
        let items = items
        _Concurrency.Task {
            do {
                try await storageProvider.saveProgress(items)
            } catch {
                print("No se ha guardado el progreso: \(error)")
            }
        }
    }
}

// MARK: - ViewPlugin: las vistas que aporta

extension ProgressPlugin: ViewPlugin {
    var isEnabled: Bool { config.isOn(Self.settingKey) }

    func bookRowView(for book: Book) -> (some View)? {
        progress(for: book.id).map { Text($0.summary).lexiRowCaption() }
    }

    func bookDetailView(for book: Book) -> (some View)? {
        BookProgressSection(plugin: self, bookID: book.id)
            .inlinedOnWindows()
    }

    func settingsView() -> some View {
        Toggle("F1: Mostrar progreso de lectura", isOn: config.binding(forKey: Self.settingKey))
    }
}
#endif
