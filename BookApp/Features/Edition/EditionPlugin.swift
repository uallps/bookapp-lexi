#if Edicion
import SwiftUI
import Observation

/// Plugin O9 (Datos de edición). Guarda los datos de edición de cada libro en su propio fichero
/// y, como plugin de datos, los borra cuando se borra el libro.
@Observable
final class EditionPlugin: DataPlugin {
    /// Clave de su interruptor en Ajustes. La guarda `AppConfig` sin saber de quién es.
    static let settingKey = "enableEdition"

    let name = "Datos de edición"

    /// Los datos guardados, como mucho uno por libro. Cada cambio se guarda.
    private(set) var items: [EditionInfo] = [] {
        didSet { save() }
    }

    @ObservationIgnored private let config: AppConfig
    @ObservationIgnored private let storage: JSONListStorage<EditionInfo>
    @ObservationIgnored private var loaded = false

    /// El que usa el registro al cargar el manifiesto.
    convenience init(context: PluginContext) {
        self.init(config: context.config)
    }

    /// Por defecto guarda en editions.json; en pruebas se le pasa otro fichero.
    init(config: AppConfig, storage: JSONListStorage<EditionInfo>? = nil) {
        self.config = config
        self.storage = storage ?? JSONListStorage(filename: "editions.json")
        _Concurrency.Task { await loadEditions() }
    }

    /// Carga los datos guardados, solo la primera vez.
    func loadEditions() async {
        guard !loaded else { return }
        loaded = true
        do {
            items = try await storage.load()
        } catch {
            print("\(name): no se han cargado las ediciones: \(error)")
        }
    }

    /// Los datos de un libro; vacíos si todavía no tiene.
    func edition(for bookID: UUID) -> EditionInfo {
        items.first { $0.bookID == bookID } ?? EditionInfo(bookID: bookID)
    }

    /// Guarda los datos de un libro. Si se han vaciado todos, elimina el registro.
    func update(_ edition: EditionInfo) {
        guard edition != self.edition(for: edition.bookID) else { return }
        if edition.isEmpty {
            items.removeAll { $0.bookID == edition.bookID }
        } else if let index = items.firstIndex(where: { $0.bookID == edition.bookID }) {
            items[index] = edition
        } else {
            items.append(edition)
        }
    }

    /// El año se escribe como texto: vacío es «sin año» y lo que no es un número se ignora.
    func setYear(_ text: String, for bookID: UUID) {
        let text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard text.isEmpty || Int(text) != nil else { return }
        var edition = edition(for: bookID)
        edition.year = Int(text)
        update(edition)
    }

    // MARK: - DataPlugin: el registro nos avisa al borrar un libro

    func willDeleteBook(_ book: Book) {
        guard items.contains(where: { $0.bookID == book.id }) else { return }
        items.removeAll { $0.bookID == book.id }
        print("\(name): borrada la edición de «\(book.title)»")
    }

    func didDeleteBook(id: UUID) {}

    private func save() {
        let items = items
        _Concurrency.Task {
            do {
                try await storage.save(items)
            } catch {
                print("\(name): no se han guardado las ediciones: \(error)")
            }
        }
    }
}

// MARK: - ViewPlugin: las vistas que aporta

extension EditionPlugin: ViewPlugin {
    var isEnabled: Bool { config.isOn(Self.settingKey) }

    func bookRowView(for book: Book) -> (some View)? {
        edition(for: book.id).summary.map { Text($0).lexiRowCaption() }
    }

    func bookDetailView(for book: Book) -> (some View)? {
        BookEditionSection(plugin: self, bookID: book.id)
            .inlinedOnWindows()
    }

    func settingsView() -> some View {
        Toggle("O9: Datos de edición", isOn: config.binding(forKey: Self.settingKey))
    }
}
#endif
