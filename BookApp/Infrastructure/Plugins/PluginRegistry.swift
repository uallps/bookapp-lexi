import SwiftUI

/// Registro de plugins. El núcleo habla con el registro, nunca con un plugin concreto.
final class PluginRegistry {
    /// El registro de la app (patrón Singleton). Las pruebas crean el suyo.
    static let shared = PluginRegistry()

    /// Los plugins registrados, en el orden en que se registraron.
    private(set) var plugins: [FeaturePlugin] = []

    /// No es privado: cada prueba crea su propio registro vacío y no comparte
    /// los plugins con las demás pruebas ni con la app.
    init() {}

    /// Añade un plugin ya creado. Registrar dos veces el mismo no hace nada.
    func register(_ plugin: FeaturePlugin) {
        guard !plugins.contains(where: { $0 === plugin }) else { return }
        plugins.append(plugin)
        print("Plugin registrado: \(plugin.name)")
    }

    // MARK: - Carga del manifiesto

    /// Crea y registra los plugins de un producto a partir de sus tipos (el manifiesto),
    /// en el orden que da `creationOrder(of:)`. Si el producto no es válido, no crea ninguno.
    func load(_ manifest: [any FeaturePlugin.Type], config: AppConfig) throws {
        let context = PluginContext(config: config, registry: self)
        for pluginType in try Self.creationOrder(of: manifest) where !isLoaded(pluginType) {
            register(pluginType.init(context: context))
        }
    }

    /// El orden en que hay que crear los plugins de un manifiesto, sin crear ninguno.
    /// Primero comprueba que el producto es válido: cada plugin tiene los que requiere.
    /// Después ordena: un plugin va detrás de los que requiere y, si no, en el orden del manifiesto.
    static func creationOrder(of manifest: [any FeaturePlugin.Type]) throws -> [any FeaturePlugin.Type] {
        // 1. Cada plugin requerido tiene que estar en el manifiesto.
        for pluginType in manifest {
            for required in pluginType.requires where !manifest.contains(where: { $0 == required }) {
                throw PluginError.missingRequirement(plugin: "\(pluginType)", requires: "\(required)")
            }
        }

        // 2. En cada vuelta pasa al orden el primer plugin cuyos requeridos ya están en él.
        var order: [any FeaturePlugin.Type] = []
        var pending = manifest
        while !pending.isEmpty {
            let ready = pending.firstIndex { pluginType in
                pluginType.requires.allSatisfy { required in order.contains { $0 == required } }
            }
            guard let index = ready else {
                // Quedan plugins, pero todos esperan a otro: se requieren en círculo.
                throw PluginError.circularRequirement(plugins: pending.map { "\($0)" })
            }
            let pluginType = pending.remove(at: index)
            // Un tipo repetido en el manifiesto se crea una sola vez.
            if !order.contains(where: { $0 == pluginType }) {
                order.append(pluginType)
            }
        }
        return order
    }

    /// Si ya hay un plugin de ese tipo.
    private func isLoaded(_ pluginType: any FeaturePlugin.Type) -> Bool {
        plugins.contains { type(of: $0) == pluginType }
    }

    /// El plugin registrado de un tipo, si lo hay. Así un plugin llega a otro del que
    /// depende sin que ninguno de los dos pase por el núcleo.
    func plugin<P: FeaturePlugin>(_ type: P.Type) -> P? {
        plugins.lazy.compactMap { $0 as? P }.first
    }

    // MARK: - DataPlugin: aviso al borrar un libro

    /// Los plugins que quieren saber cuándo se borra un libro.
    private var dataPlugins: [DataPlugin] {
        plugins.compactMap { $0 as? DataPlugin }
    }

    /// Avisa a los plugins de datos de que un libro se va a borrar.
    func notifyBookWillBeDeleted(_ book: Book) {
        for plugin in dataPlugins {
            plugin.willDeleteBook(book)
        }
    }

    /// Avisa a los plugins de datos de que un libro se ha borrado.
    func notifyBookDidDelete(id: UUID) {
        for plugin in dataPlugins {
            plugin.didDeleteBook(id: id)
        }
    }

    // MARK: - StatusPlugin: aviso al cambiar de estado

    /// Los plugins que quieren saber cuándo cambia el estado de un libro.
    private var statusPlugins: [StatusPlugin] {
        plugins.compactMap { $0 as? StatusPlugin }
    }

    /// Avisa a los plugins de estado de que un libro ha cambiado de estado.
    func notifyStatusChanged(of book: Book, to status: ReadingStatus) {
        for plugin in statusPlugins {
            plugin.didChangeStatus(of: book, to: status)
        }
    }

    // MARK: - ViewPlugin: fila, detalle y Ajustes

    private var viewPlugins: [any ViewPlugin] {
        plugins.compactMap { $0 as? any ViewPlugin }
    }

    /// Lo que añaden a la fila de un libro los plugins activos, en orden de registro.
    func bookRowViews(for book: Book) -> [PluginView] {
        viewPlugins.filter(\.isEnabled).compactMap { plugin in
            plugin.bookRowView(for: book).map { PluginView(id: plugin.name, view: AnyView($0)) }
        }
    }

    /// Lo que añaden al detalle de un libro los plugins activos.
    func bookDetailViews(for book: Book) -> [PluginView] {
        viewPlugins.filter(\.isEnabled).compactMap { plugin in
            plugin.bookDetailView(for: book).map { PluginView(id: plugin.name, view: AnyView($0)) }
        }
    }

    /// Los interruptores de todos los plugins, también de los apagados: así se pueden volver a encender.
    func settingsViews() -> [PluginView] {
        viewPlugins.map { plugin in
            PluginView(id: plugin.name, view: AnyView(plugin.settingsView()))
        }
    }

    /// Las secciones propias que los plugins activos añaden a Ajustes.
    func settingsSections() -> [PluginView] {
        viewPlugins.filter(\.isEnabled).compactMap { plugin in
            plugin.settingsSection().map { PluginView(id: plugin.name, view: AnyView($0)) }
        }
    }

    // MARK: - LibraryPlugin: la lista de libros

    private var libraryPlugins: [any LibraryPlugin] {
        plugins.compactMap { $0 as? any LibraryPlugin }.filter(\.isEnabled)
    }

    /// Las filas de encima de los libros: por grupos y, dentro de cada uno, en orden de registro.
    func libraryViews(for library: BookLibrary) -> [PluginView] {
        LibraryPlace.allCases.flatMap { libraryViews(for: library, in: $0) }
    }

    /// Las filas de un solo grupo, para que la lista las coloque juntas.
    func libraryViews(for library: BookLibrary, in place: LibraryPlace) -> [PluginView] {
        libraryPlugins.filter { $0.libraryPlace == place }.map { plugin in
            PluginView(id: plugin.name, view: AnyView(plugin.libraryView(for: library)))
        }
    }

    /// Los libros que se muestran. Los filtros se encadenan: un libro se ve si pasa todos.
    func visibleBooks(_ books: [Book]) -> [Book] {
        libraryPlugins.reduce(books) { books, plugin in plugin.visibleBooks(books) }
    }

    // MARK: - ScreenPlugin: pantallas propias

    /// Las pantallas de los plugins activos, para el menú principal.
    func screens(for library: BookLibrary) -> [PluginScreen] {
        plugins.compactMap { $0 as? any ScreenPlugin }.filter(\.isEnabled).map { plugin in
            PluginScreen(id: plugin.name, title: plugin.screenTitle, icon: plugin.screenIcon,
                         view: AnyView(plugin.screenView(for: library)))
        }
    }
}

/// Una vista aportada por un plugin, lista para un `ForEach`.
struct PluginView: Identifiable {
    /// El nombre del plugin: no hay dos iguales.
    let id: String
    /// Vistas de tipos distintos guardadas con un tipo común (borrado de tipo).
    let view: AnyView
}

/// Una pantalla aportada por un plugin.
struct PluginScreen: Identifiable {
    let id: String
    let title: String
    let icon: String
    let view: AnyView
}
