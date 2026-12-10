#if Importar
import SwiftUI
import Observation

/// Plugin O8 (Importar). Aporta el botón que lee un CSV con `LibraryImporter` y añade sus libros.
@Observable
final class ImportPlugin: LibraryPlugin {
    /// Clave de su interruptor en Ajustes. La guarda `AppConfig` sin saber de quién es.
    static let settingKey = "enableImport"

    let name = "Importar biblioteca"
    /// Resultado de la última importación. Es estado de pantalla: no se guarda.
    var message: String?
    @ObservationIgnored private let config: AppConfig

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
        ImportButton(existingBooks: library.books, addBooks: library.addBooks, message: Binding(
            get: { self.message },
            set: { self.message = $0 }
        ))
    }

    func settingsView() -> some View {
        Toggle("O8: Importar biblioteca", isOn: config.binding(forKey: Self.settingKey))
    }
}
#endif
