#if Busqueda
import SwiftUI

/// Plugin O6 (Búsqueda y ordenación). Busca y ordena la lista con `LibraryQuery`.
/// Es estado de pantalla: no guarda nada.
final class SearchPlugin: LibraryPlugin {
    /// Clave de su interruptor en Ajustes. La guarda `AppConfig` sin saber de quién es.
    static let settingKey = "enableBusqueda"

    let name = "Búsqueda y ordenación"
    let query = LibraryQuery()
    private let config: AppConfig

    /// El que usa el registro al cargar el manifiesto.
    convenience init(context: PluginContext) {
        self.init(config: context.config)
    }

    init(config: AppConfig) {
        self.config = config
    }

    var isEnabled: Bool { config.isOn(Self.settingKey) }
    var libraryPlace: LibraryPlace { .tools }

    func libraryView(for library: BookLibrary) -> some View {
        SearchBarView(query: query)
    }

    func visibleBooks(_ books: [Book]) -> [Book] {
        query.apply(to: books)
    }

    func settingsView() -> some View {
        Toggle("O6: Búsqueda y ordenación", isOn: config.binding(forKey: Self.settingKey))
    }
}
#endif
