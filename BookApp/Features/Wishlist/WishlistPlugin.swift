#if Deseos
import SwiftUI
import Observation

/// Datos persistentes de la lista de deseos, independientes de la biblioteca.
@Observable
final class WishlistPlugin: FeaturePlugin {
    /// Clave de su interruptor en Ajustes. La guarda `AppConfig` sin saber de quién es.
    static let settingKey = "enableWishlist"

    let name = "Lista de deseos"

    private(set) var items: [WishItem] = [] {
        didSet { save() }
    }

    @ObservationIgnored private let config: AppConfig
    @ObservationIgnored private let fileURL: URL

    /// El que usa el registro al cargar el manifiesto.
    convenience init(context: PluginContext) {
        self.init(config: context.config)
    }

    /// Por defecto guarda en wishlist.json; en pruebas se le pasa otro fichero.
    init(config: AppConfig, fileURL: URL? = nil) {
        self.config = config
        self.fileURL = fileURL ?? JSONListStorage<WishItem>(filename: "wishlist.json").fileURL
        load()
    }

    func add(title: String, author: String, note: String) {
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanTitle.isEmpty else { return }
        items.append(WishItem(
            title: cleanTitle,
            author: author.trimmingCharacters(in: .whitespacesAndNewlines),
            note: note.trimmingCharacters(in: .whitespacesAndNewlines)
        ))
    }

    func update(_ item: WishItem) {
        guard let index = items.firstIndex(where: { $0.id == item.id }) else { return }
        items[index] = item
    }

    func remove(id: UUID) {
        items.removeAll { $0.id == id }
    }

    /// Promueve el deseo a la biblioteca y lo elimina de la lista.
    func promote(id: UUID, addBook: (String, String) -> Void) {
        guard let item = items.first(where: { $0.id == id }) else { return }
        addBook(item.title, item.author)
        remove(id: id)
    }

    private func load() {
        do {
            let data = try Data(contentsOf: fileURL)
            items = try JSONDecoder().decode([WishItem].self, from: data)
        } catch {
            items = []
        }
    }

    private func save() {
        do {
            try FileManager.default.createDirectory(
                at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
            try JSONEncoder().encode(items).write(to: fileURL, options: .atomic)
        } catch {
            print("No se ha guardado la lista de deseos: \(error)")
        }
    }
}

// MARK: - ScreenPlugin: las vistas que aporta

extension WishlistPlugin: ScreenPlugin {
    var isEnabled: Bool { config.isOn(Self.settingKey) }

    var screenTitle: String { "Deseos" }
    var screenIcon: String { "heart" }

    func screenView(for library: BookLibrary) -> some View {
        WishlistView(wishlist: self, addBook: library.addBook)
    }

    func settingsView() -> some View {
        Toggle("O2: Mostrar lista de deseos", isOn: config.binding(forKey: Self.settingKey))
    }
}
#endif
