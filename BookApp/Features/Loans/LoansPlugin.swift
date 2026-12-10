#if Prestamos
import SwiftUI
import Observation

/// Plugin O4 (Préstamos). Guarda el último préstamo de cada libro en su propio fichero
/// y, como plugin de datos, lo borra cuando se borra el libro.
@Observable
final class LoansPlugin: DataPlugin {
    /// Clave de su interruptor en Ajustes. La guarda `AppConfig` sin saber de quién es.
    static let settingKey = "enableLoans"

    let name = "Préstamos"

    /// Los préstamos guardados, uno por libro. Cada cambio se guarda.
    private(set) var items: [Loan] = [] {
        didSet { save() }
    }

    /// Lo escrito en «Prestado a» de cada libro. Es estado de pantalla: no se guarda.
    var newPerson: [UUID: String] = [:]

    @ObservationIgnored private let config: AppConfig
    @ObservationIgnored private let storage: JSONListStorage<Loan>
    @ObservationIgnored private var loaded = false

    /// El que usa el registro al cargar el manifiesto.
    convenience init(context: PluginContext) {
        self.init(config: context.config)
    }

    /// Por defecto guarda en loans.json; en pruebas se le pasa otro fichero.
    init(config: AppConfig, storage: JSONListStorage<Loan>? = nil) {
        self.config = config
        self.storage = storage ?? JSONListStorage(filename: "loans.json")
        _Concurrency.Task { await loadLoans() }
    }

    /// Carga los préstamos guardados, solo la primera vez.
    func loadLoans() async {
        guard !loaded else { return }
        loaded = true
        do {
            items = try await storage.load()
        } catch {
            print("\(name): no se han cargado los préstamos: \(error)")
        }
    }

    /// El préstamo de un libro que todavía no se ha devuelto.
    func activeLoan(for bookID: UUID) -> Loan? {
        items.first { $0.bookID == bookID && !$0.returned }
    }

    /// Presta el libro. No hace nada si el nombre está vacío o si el libro ya está prestado.
    func lend(_ bookID: UUID, to person: String, on date: Date = .now) {
        let person = person.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !person.isEmpty, activeLoan(for: bookID) == nil else { return }
        items = items.filter { $0.bookID != bookID } + [Loan(bookID: bookID, person: person, date: date)]
    }

    /// Presta el libro a la persona escrita en «Prestado a» y vacía el campo.
    func lendToNewPerson(_ bookID: UUID) {
        lend(bookID, to: newPerson[bookID] ?? "")
        newPerson[bookID] = nil
    }

    func markReturned(_ bookID: UUID) {
        guard let index = items.firstIndex(where: { $0.bookID == bookID && !$0.returned }) else { return }
        items[index].returned = true
    }

    // MARK: - DataPlugin: el registro nos avisa al borrar un libro

    func willDeleteBook(_ book: Book) {
        guard items.contains(where: { $0.bookID == book.id }) else { return }
        items.removeAll { $0.bookID == book.id }
        print("\(name): borrado el préstamo de «\(book.title)»")
    }

    func didDeleteBook(id: UUID) {}

    private func save() {
        let items = items
        _Concurrency.Task {
            do {
                try await storage.save(items)
            } catch {
                print("\(name): no se han guardado los préstamos: \(error)")
            }
        }
    }
}

// MARK: - ViewPlugin: las vistas que aporta

extension LoansPlugin: ViewPlugin {
    var isEnabled: Bool { config.isOn(Self.settingKey) }

    func bookRowView(for book: Book) -> (some View)? {
        activeLoan(for: book.id).map { Text($0.summary).lexiRowCaption() }
    }

    func bookDetailView(for book: Book) -> (some View)? {
        BookLoanSection(plugin: self, bookID: book.id)
            .inlinedOnWindows()
    }

    func settingsView() -> some View {
        Toggle("O4: Préstamos", isOn: config.binding(forKey: Self.settingKey))
    }
}
#endif
