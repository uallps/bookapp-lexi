import SwiftUI

@main
struct BookApp: App {
    /// Una sola configuración para toda la app: la comparten Libros, Ajustes y los plugins.
    @State private var config: AppConfig
    @State private var bookViewModel: BookListViewModel
    @State private var selection: String? = "libros"

    /// Los plugins se crean y se registran una sola vez, al arrancar la app.
    /// La app no nombra ninguno: le pasa al registro el manifiesto del producto.
    /// Un producto mal configurado (un plugin sin los que requiere) no arranca.
    init() {
        let config = AppConfig()
        do {
            try PluginRegistry.shared.load(PluginManifest.plugins, config: config)
        } catch {
            fatalError("Producto no válido: \(error)")
        }
        _config = State(wrappedValue: config)
        _bookViewModel = State(wrappedValue: BookListViewModel(storageProvider: config.storageType.makeProvider()))
    }

    var body: some Scene {
        WindowGroup {
            // Las pantallas de los plugins activos.
            let screens = PluginRegistry.shared.screens(for: bookViewModel)
#if os(iOS)
            TabView {
                BookListView(viewModel: bookViewModel)
                    // Las pestañas conservan su estado: al cambiar de almacenamiento se rehace la lista.
                    .id(ObjectIdentifier(bookViewModel))
                    .tabItem { Label("Libros", systemImage: "books.vertical") }
                ForEach(screens) { screen in
                    screen.view
                        .tabItem { Label(screen.title, systemImage: screen.icon) }
                }
                SettingsView()
                    .tabItem { Label("Ajustes", systemImage: "gearshape") }
            }
            .environment(config)
            .onChange(of: config.storageType) { _, storageType in
                bookViewModel = BookListViewModel(storageProvider: storageType.makeProvider())
            }
            .lexiAppearance()
#else
            NavigationSplitView {
                List(selection: $selection) {
                    NavigationLink(value: "libros") {
                        Label("Libros", systemImage: "books.vertical")
                    }
                    NavigationLink(value: "ajustes") {
                        Label("Ajustes", systemImage: "gearshape")
                    }
                    ForEach(screens) { screen in
                        NavigationLink(value: screen.id) {
                            Label(screen.title, systemImage: screen.icon)
                        }
                    }
                }
            } detail: {
                switch selection {
                case "libros":
                    // La lista se crea al elegir Libros, con el almacenamiento elegido en Ajustes.
                    BookListView(viewModel: bookViewModel)
                        .id(ObjectIdentifier(bookViewModel))
                case "ajustes":
                    SettingsView()
                default:
                    if let screen = screens.first(where: { $0.id == selection }) {
                        screen.view
                    } else {
                        Text("Elige una opción")
                    }
                }
            }
            .environment(config)
            .onChange(of: config.storageType) { _, storageType in
                bookViewModel = BookListViewModel(storageProvider: storageType.makeProvider())
            }
            .lexiAppearance()
#endif
        }
    }
}
