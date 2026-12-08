import SwiftUI

/// Pantalla de Ajustes: activa o desactiva las características en ejecución.
/// Los interruptores y las secciones los aporta cada plugin.
struct SettingsView: View {
    @Environment(AppConfig.self) private var config

    var body: some View {
        @Bindable var config = config
        let features = PluginRegistry.shared.settingsViews()
        Form {
            Section(header: Text("Características")) {
                ForEach(features) { pluginView in
                    pluginView.view
                }
                if features.isEmpty {
                    Text("Este producto no incluye características opcionales")
                        .bookCaption()
                }
            }
            ForEach(PluginRegistry.shared.settingsSections()) { pluginView in
                pluginView.view
            }
#if canImport(SwiftData)
            // Solo en Apple hay dónde elegir; en Linux y Windows los libros van siempre en JSON.
            Section(header: Text("Almacenamiento")) {
                Picker("Guardar los libros en", selection: $config.storageType) {
                    ForEach(StorageType.allCases) { type in
                        Text(type.rawValue).tag(type)
                    }
                }
            }
#endif
        }
        .bookForm()
        .navigationTitle("Ajustes")
        .fillsScreenOnWindows()
    }
}
