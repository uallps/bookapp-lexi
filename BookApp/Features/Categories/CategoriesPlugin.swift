#if Categorias
import SwiftUI
import Observation

/// Plugin F3 (Categorías). Guarda las categorías y sus libros en su propio fichero, filtra la lista
/// por categoría y, como plugin de datos, desasigna un libro cuando se borra.
@Observable
final class CategoriesPlugin: DataPlugin {
    /// Clave de su interruptor en Ajustes. La guarda `AppConfig` sin saber de quién es.
    static let settingKey = "enableCategories"

    let name = "Categorías"

    /// Las categorías guardadas, por orden alfabético. Cada cambio se guarda.
    private(set) var items: [BookCategory] = [] {
        didSet { save() }
    }

    /// Categoría por la que se filtra la lista (`nil`: todas). Es estado de pantalla: no se guarda.
    private(set) var selectedID: UUID?

    /// Lo escrito en «Nueva categoría» de cada libro. Es estado de pantalla: no se guarda.
    var newName: [UUID: String] = [:]

    @ObservationIgnored private let config: AppConfig
    @ObservationIgnored private let storage: JSONListStorage<BookCategory>
    @ObservationIgnored private var loaded = false

    /// El que usa el registro al cargar el manifiesto.
    convenience init(context: PluginContext) {
        self.init(config: context.config)
    }

    /// Por defecto guarda en categories.json; en pruebas se le pasa otro fichero.
    init(config: AppConfig, storage: JSONListStorage<BookCategory>? = nil) {
        self.config = config
        self.storage = storage ?? JSONListStorage(filename: "categories.json")
        _Concurrency.Task { await loadCategories() }
    }

    /// Carga las categorías guardadas, solo la primera vez.
    func loadCategories() async {
        guard !loaded else { return }
        loaded = true
        do {
            items = try await storage.load()
        } catch {
            print("\(name): no se han cargado las categorías: \(error)")
        }
    }

    // MARK: - Crear, asignar y eliminar

    /// Crea la categoría y le asigna el libro. Si ya existe (sin distinguir mayúsculas), solo lo asigna.
    func create(named text: String, assigning bookID: UUID) {
        let name = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }
        if let existing = items.first(where: { $0.name.lowercased() == name.lowercased() }) {
            setAssigned(true, bookID: bookID, to: existing.id)
        } else {
            items = (items + [BookCategory(name: name, bookIDs: [bookID])])
                .sorted { $0.name.lowercased() < $1.name.lowercased() }
        }
    }

    /// Crea la categoría escrita en «Nueva categoría» y vacía el campo.
    func createFromNewName(assigning bookID: UUID) {
        create(named: newName[bookID] ?? "", assigning: bookID)
        newName[bookID] = nil
    }

    func setAssigned(_ assigned: Bool, bookID: UUID, to categoryID: UUID) {
        guard let index = items.firstIndex(where: { $0.id == categoryID }),
              items[index].bookIDs.contains(bookID) != assigned else { return }
        if assigned {
            items[index].bookIDs.insert(bookID)
        } else {
            items[index].bookIDs.remove(bookID)
        }
    }

    func isAssigned(_ bookID: UUID, to categoryID: UUID) -> Bool {
        items.first { $0.id == categoryID }?.bookIDs.contains(bookID) ?? false
    }

    /// Elimina la categoría. Sus libros siguen en la biblioteca.
    func remove(id: UUID) {
        if selectedID == id { selectedID = nil }
        items.removeAll { $0.id == id }
    }

    /// Resumen para la fila: «Categorías: Clásicos, Novela».
    func summary(for bookID: UUID) -> String? {
        let names = items.filter { $0.bookIDs.contains(bookID) }.map(\.name)
        guard !names.isEmpty else { return nil }
        return (names.count == 1 ? "Categoría: " : "Categorías: ") + names.joined(separator: ", ")
    }

    // MARK: - Filtro de la lista

    /// «Novela», o «Todas» si no se filtra.
    var filterLabel: String {
        items.first { $0.id == selectedID }?.name ?? "Todas"
    }

    /// Pasa al filtro siguiente: Todas → cada categoría → Todas.
    func selectNext() {
        guard let index = items.firstIndex(where: { $0.id == selectedID }) else {
            selectedID = items.first?.id
            return
        }
        selectedID = index + 1 < items.count ? items[index + 1].id : nil
    }

    func matches(_ book: Book) -> Bool {
        guard let selectedID else { return true }
        return isAssigned(book.id, to: selectedID)
    }

    // MARK: - DataPlugin: el registro nos avisa al borrar un libro

    func willDeleteBook(_ book: Book) {
        guard items.contains(where: { $0.bookIDs.contains(book.id) }) else { return }
        items = items.map { category in
            var category = category
            category.bookIDs.remove(book.id)
            return category
        }
        print("\(name): quitado «\(book.title)» de sus categorías")
    }

    func didDeleteBook(id: UUID) {}

    private func save() {
        let items = items
        _Concurrency.Task {
            do {
                try await storage.save(items)
            } catch {
                print("\(name): no se han guardado las categorías: \(error)")
            }
        }
    }
}

// MARK: - LibraryPlugin: las vistas que aporta

extension CategoriesPlugin: LibraryPlugin {
    var isEnabled: Bool { config.isOn(Self.settingKey) }

    func bookRowView(for book: Book) -> (some View)? {
        summary(for: book.id).map { Text($0).lexiRowCaption() }
    }

    func bookDetailView(for book: Book) -> (some View)? {
        BookCategoriesSection(plugin: self, bookID: book.id)
            .inlinedOnWindows()
    }

    var libraryPlace: LibraryPlace { .filters }

    func libraryView(for library: BookLibrary) -> some View {
        CategoryFilterRow(plugin: self)
            .inlinedOnWindows()
    }

    func visibleBooks(_ books: [Book]) -> [Book] {
        books.filter(matches)
    }

    func settingsView() -> some View {
        Toggle("F3: Categorías", isOn: config.binding(forKey: Self.settingKey))
    }

    func settingsSection() -> (some View)? {
        CategorySettingsSection(plugin: self)
            .inlinedOnWindows()
    }
}
#endif
