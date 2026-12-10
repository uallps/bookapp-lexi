#if Estadisticas
import SwiftUI

/// Plugin F5 (Estadísticas). Solo aporta su fila: las cifras se calculan con los libros del Core,
/// así que no guarda nada ni necesita otras características.
final class StatisticsPlugin: LibraryPlugin {
    /// Clave de su interruptor en Ajustes. La guarda `AppConfig` sin saber de quién es.
    static let settingKey = "enableStatistics"

    let name = "Estadísticas"
    private let config: AppConfig

    /// El que usa el registro al cargar el manifiesto.
    convenience init(context: PluginContext) {
        self.init(config: context.config)
    }

    init(config: AppConfig) {
        self.config = config
    }

    var isEnabled: Bool { config.isOn(Self.settingKey) }
    var libraryPlace: LibraryPlace { .summary }

    func libraryView(for library: BookLibrary) -> some View {
        StatisticsRow(statistics: LibraryStatistics(books: library.books))
    }

    func settingsView() -> some View {
        Toggle("F5: Estadísticas", isOn: config.binding(forKey: Self.settingKey))
    }
}
#endif
