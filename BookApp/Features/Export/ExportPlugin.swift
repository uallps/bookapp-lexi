#if Exportar
import SwiftUI
import Observation

/// Plugin O7 (Exportar). Aporta el botón que escribe la biblioteca en un CSV con `LibraryExporter`.
@Observable
final class ExportPlugin: LibraryPlugin {
    /// Clave de su interruptor en Ajustes. La guarda `AppConfig` sin saber de quién es.
    static let settingKey = "enableExport"

    let name = "Exportar biblioteca"
    /// Resultado de la última exportación. Es estado de pantalla: no se guarda.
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
        ExportButton(books: library.books, message: Binding(
            get: { self.message },
            set: { self.message = $0 }
        ))
    }

    func settingsView() -> some View {
        Toggle("O7: Exportar biblioteca", isOn: config.binding(forKey: Self.settingKey))
    }
}
#endif
