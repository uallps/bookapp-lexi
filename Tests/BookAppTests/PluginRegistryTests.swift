import SwiftUI
import Testing
@testable import BookApp

/// Plugin inventado que usa todos los puntos de extensión. Si el núcleo muestra lo que aporta,
/// mostrará lo de cualquier otro: no conoce ninguno.
private final class SamplePlugin: LibraryPlugin, ScreenPlugin {
    let name: String
    var isEnabled = true
    let libraryPlace: LibraryPlace

    init(name: String = "Muestra", place: LibraryPlace = .summary) {
        self.name = name
        libraryPlace = place
    }

    convenience init(context: PluginContext) {
        self.init()
    }

    let screenTitle = "Pantalla"
    let screenIcon = "star"

    func bookRowView(for book: Book) -> (some View)? { book.author.isEmpty ? nil : Text(book.author) }
    func bookDetailView(for book: Book) -> (some View)? { Text(book.title) }
    func settingsView() -> some View { Text(name) }
    func settingsSection() -> (some View)? { Text(name) }
    func libraryView(for library: BookLibrary) -> some View { Text(name) }
    func visibleBooks(_ books: [Book]) -> [Book] { books.filter { !$0.author.isEmpty } }
    func screenView(for library: BookLibrary) -> some View { Text(name) }
}

@MainActor
@Suite("Plugins · Registro")
struct PluginRegistryTests {
    let book = Book(title: "Rayuela", author: "Julio Cortázar")
    let anonymous = Book(title: "Lazarillo de Tormes")

    @Test("Sin plugins no hay nada que mostrar y se ven todos los libros")
    func empty() async {
        let registry = PluginRegistry()
        let library = await makeLibrary([book, anonymous])
        #expect(registry.bookRowViews(for: book).isEmpty)
        #expect(registry.bookDetailViews(for: book).isEmpty)
        #expect(registry.settingsViews().isEmpty)
        #expect(registry.libraryViews(for: library).isEmpty)
        #expect(registry.screens(for: library).isEmpty)
        #expect(registry.visibleBooks(library.books).count == 2)
    }

    @Test("Al apagar un plugin desaparecen sus vistas y su filtro, pero su interruptor sigue")
    func disabled() async {
        let registry = PluginRegistry()
        let plugin = SamplePlugin()
        registry.register(plugin)
        let library = await makeLibrary([book, anonymous])

        for enabled in [true, false] {
            plugin.isEnabled = enabled
            let expected = enabled ? 1 : 0
            #expect(registry.bookRowViews(for: book).count == expected)
            #expect(registry.bookDetailViews(for: book).count == expected)
            #expect(registry.settingsSections().count == expected)
            #expect(registry.libraryViews(for: library).count == expected)
            #expect(registry.screens(for: library).count == expected)
            #expect(registry.visibleBooks(library.books).count == (enabled ? 1 : 2))
            #expect(registry.settingsViews().count == 1)
        }
    }

    @Test("Si un plugin no tiene nada de un libro, no añade una línea vacía a su fila")
    func nothingToShow() {
        let registry = PluginRegistry()
        registry.register(SamplePlugin())
        #expect(registry.bookRowViews(for: anonymous).isEmpty)
    }

    @Test("La lista ordena las filas por grupo y, dentro de él, por registro")
    func order() async {
        let registry = PluginRegistry()
        registry.register(SamplePlugin(name: "Filtro", place: .filters))
        registry.register(SamplePlugin(name: "Resumen 1", place: .summary))
        registry.register(SamplePlugin(name: "Herramienta", place: .tools))
        registry.register(SamplePlugin(name: "Resumen 2", place: .summary))
        let library = await makeLibrary()
        #expect(registry.libraryViews(for: library).map(\.id) == ["Resumen 1", "Resumen 2", "Herramienta", "Filtro"])
    }

    @Test("Registrar dos veces el mismo plugin no lo duplica")
    func registerTwice() {
        let registry = PluginRegistry()
        let plugin = SamplePlugin()
        registry.register(plugin)
        registry.register(plugin)
        #expect(registry.plugins.count == 1)
    }
}
