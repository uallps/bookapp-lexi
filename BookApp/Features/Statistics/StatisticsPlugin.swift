#if Estadisticas
import SwiftUI

/// Plugin F5 (Estadísticas). Solo aporta su fila: las cifras se calculan con los libros del Core,
/// así que no guarda nada ni necesita otras características.
final class StatisticsPlugin: LibraryPlugin {
    let name = "Estadísticas"
    private let config: AppConfig

    init(config: AppConfig) {
        self.config = config
    }

    var isEnabled: Bool { config.enableStatistics }
    var libraryPlace: LibraryPlace { .summary }

    func libraryView(for library: BookLibrary) -> some View {
        StatisticsRow(statistics: LibraryStatistics(books: library.books))
    }

    func settingsView() -> some View {
        Toggle("F5: Estadísticas", isOn: config.binding(\.enableStatistics))
    }
}
#endif
