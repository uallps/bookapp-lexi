#if Notas
import SwiftUI
import Observation

/// Plugin F2 (Notas y citas). Guarda las anotaciones de todos los libros en su propio fichero
/// y, como plugin de datos, borra las de un libro cuando se borra el libro.
@Observable
final class NotesPlugin: DataPlugin {
    /// Clave de su interruptor en Ajustes. La guarda `AppConfig` sin saber de quién es.
    static let settingKey = "enableNotes"

    let name = "Notas y citas"

    /// Las anotaciones guardadas, en el orden en que se crearon. Cada cambio se guarda.
    private(set) var items: [BookNote] = [] {
        didSet { save() }
    }

    @ObservationIgnored private let config: AppConfig
    @ObservationIgnored private let storage: JSONListStorage<BookNote>
    @ObservationIgnored private var loaded = false

    /// El que usa el registro al cargar el manifiesto.
    convenience init(context: PluginContext) {
        self.init(config: context.config)
    }

    /// Por defecto guarda en notes.json; en pruebas se le pasa otro fichero.
    init(config: AppConfig, storage: JSONListStorage<BookNote>? = nil) {
        self.config = config
        self.storage = storage ?? JSONListStorage(filename: "notes.json")
        _Concurrency.Task { await loadNotes() }
    }

    /// Carga las anotaciones guardadas, solo la primera vez. Las que se quedaron en blanco se descartan.
    func loadNotes() async {
        guard !loaded else { return }
        loaded = true
        do {
            items = try await storage.load().filter { !$0.isBlank }
        } catch {
            print("\(name): no se han cargado las notas: \(error)")
        }
    }

    /// Las anotaciones de un libro.
    func notes(for bookID: UUID) -> [BookNote] {
        items.filter { $0.bookID == bookID }
    }

    /// Crea una anotación vacía, que se escribe en el propio detalle.
    /// Si ya hay una vacía del mismo tipo, se usa esa.
    func add(_ kind: BookNote.Kind, to bookID: UUID) {
        guard !notes(for: bookID).contains(where: { $0.kind == kind && $0.isBlank }) else { return }
        items.append(BookNote(bookID: bookID, kind: kind))
    }

    func setText(_ text: String, id: UUID) {
        guard let index = items.firstIndex(where: { $0.id == id }), items[index].text != text else { return }
        items[index].text = text
    }

    func remove(id: UUID) {
        items.removeAll { $0.id == id }
    }

    /// Resumen para la fila: «2 notas · 1 cita». Sin nada escrito no hay resumen.
    func summary(for bookID: UUID) -> String? {
        let written = notes(for: bookID).filter { !$0.isBlank }
        let notes = written.filter { $0.kind == .note }.count
        let quotes = written.count - notes
        var parts: [String] = []
        if notes > 0 { parts.append(notes == 1 ? "1 nota" : "\(notes) notas") }
        if quotes > 0 { parts.append(quotes == 1 ? "1 cita" : "\(quotes) citas") }
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }

    // MARK: - DataPlugin: el registro nos avisa al borrar un libro

    func willDeleteBook(_ book: Book) {
        guard items.contains(where: { $0.bookID == book.id }) else { return }
        items.removeAll { $0.bookID == book.id }
        print("\(name): borradas las notas de «\(book.title)»")
    }

    func didDeleteBook(id: UUID) {}

    private func save() {
        let items = items
        _Concurrency.Task {
            do {
                try await storage.save(items)
            } catch {
                print("\(name): no se han guardado las notas: \(error)")
            }
        }
    }
}

// MARK: - ViewPlugin: las vistas que aporta

extension NotesPlugin: ViewPlugin {
    var isEnabled: Bool { config.isOn(Self.settingKey) }

    func bookRowView(for book: Book) -> (some View)? {
        summary(for: book.id).map { Text($0).lexiRowCaption() }
    }

    func bookDetailView(for book: Book) -> (some View)? {
        BookNotesSection(plugin: self, bookID: book.id)
            .inlinedOnWindows()
    }

    func settingsView() -> some View {
        Toggle("F2: Notas y citas", isOn: config.binding(forKey: Self.settingKey))
    }
}
#endif
