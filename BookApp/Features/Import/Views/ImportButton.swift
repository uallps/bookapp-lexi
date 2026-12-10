#if Importar
import SwiftUI

/// O8 (Importar): botón de la lista. Lee books-import.csv de Documentos, añade los libros
/// válidos a la biblioteca y muestra «Importados N · Ignorados M».
struct ImportButton: View {
    let existingBooks: [Book]
    let addBooks: ([Book]) -> Void
    /// Lo guarda la lista, que es quien tiene el estado de la pantalla.
    @Binding var message: String?

    var body: some View {
        HStack(spacing: LexiTheme.Spacing.md) {
            Button("Importar") { importFromDocuments() }
            if let message {
                Text(message)
                    .lexiRowCaption()
            }
        }
    }

    private func importFromDocuments() {
        do {
            let result = try LibraryImporter.importFromDocuments(existing: existingBooks)
            addBooks(result.books)
            message = "Importados \(result.books.count) · Ignorados \(result.ignored)"
        } catch LibraryImporter.ImportError.fileNotFound {
            message = "No se ha encontrado books-import.csv en la carpeta Documentos"
        } catch {
            message = "No se ha podido importar: \(error.localizedDescription)"
        }
    }
}

#if os(macOS) || os(iOS)
#Preview("Importar") {
    ImportButton(existingBooks: PreviewData.books, addBooks: { _ in }, message: .constant("Importados 2 · Ignorados 1"))
        .lexiPreview()
}
#endif
#endif
