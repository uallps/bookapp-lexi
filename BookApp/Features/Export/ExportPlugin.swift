#if Exportar
import SwiftUI
import Observation

/// Plugin O7 (Exportar). Aporta el botón que escribe la biblioteca en un CSV con `LibraryExporter`.
@Observable
final class ExportPlugin: LibraryPlugin {
    let name = "Exportar biblioteca"
    /// Resultado de la última exportación. Es estado de pantalla: no se guarda.
    var message: String?
    @ObservationIgnored private let config: AppConfig

    init(config: AppConfig) {
        self.config = config
    }

    var isEnabled: Bool { config.enableExport }
    var libraryPlace: LibraryPlace { .tools }

    func libraryView(for library: BookLibrary) -> some View {
        ExportButton(books: library.books, message: Binding(
            get: { self.message },
            set: { self.message = $0 }
        ))
    }

    func settingsView() -> some View {
        Toggle("O7: Exportar biblioteca", isOn: config.binding(\.enableExport))
    }
}
#endif
