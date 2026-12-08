#if Importar
import SwiftUI
import Observation

/// Plugin O8 (Importar). Aporta el botón que lee un CSV con `LibraryImporter` y añade sus libros.
@Observable
final class ImportPlugin: LibraryPlugin {
    let name = "Importar biblioteca"
    /// Resultado de la última importación. Es estado de pantalla: no se guarda.
    var message: String?
    @ObservationIgnored private let config: AppConfig

    init(config: AppConfig) {
        self.config = config
    }

    var isEnabled: Bool { config.enableImport }
    var libraryPlace: LibraryPlace { .tools }

    func libraryView(for library: BookLibrary) -> some View {
        ImportButton(existingBooks: library.books, addBooks: library.addBooks, message: Binding(
            get: { self.message },
            set: { self.message = $0 }
        ))
    }

    func settingsView() -> some View {
        Toggle("O8: Importar biblioteca", isOn: config.binding(\.enableImport))
    }
}
#endif
