import SwiftUI

/// Plugin de vista que además participa en la lista de libros: añade una fila encima
/// de los libros y puede filtrarlos u ordenarlos.
protocol LibraryPlugin: ViewPlugin {
    associatedtype LibraryContent: View

    /// En qué grupo va su fila.
    var libraryPlace: LibraryPlace { get }
    @ViewBuilder func libraryView(for library: BookLibrary) -> LibraryContent
    /// Los libros que deja pasar, en el orden en que se muestran.
    func visibleBooks(_ books: [Book]) -> [Book]
}

extension LibraryPlugin {
    /// Por defecto no filtra ni ordena.
    func visibleBooks(_ books: [Book]) -> [Book] { books }
}

/// Grupos de filas encima de los libros, de arriba abajo.
enum LibraryPlace: CaseIterable {
    case summary, tools, filters
}
