#if Exportar
import SwiftUI

/// O7 (Exportar): botón de la barra de herramientas. Al pulsarlo escribe books-export.csv
/// en Documentos y muestra un mensaje con el número de libros y la ruta.
struct ExportButton: View {
    let books: [Book]
    /// Lo guarda la lista, que es quien tiene el estado de la pantalla.
    @Binding var message: String?

    var body: some View {
        HStack(spacing: LexiTheme.Spacing.md) {
            Button("Exportar") { export() }
            if let message {
                Text(message)
                    .lexiRowCaption()
            }
        }
    }

    private func export() {
        do {
            let url = try LibraryExporter.export(books)
            message = "Exportados \(books.count) libros a \(url.path)"
        } catch {
            message = "No se ha podido exportar: \(error.localizedDescription)"
        }
    }
}

#if os(macOS) || os(iOS)
#Preview("Exportar") {
    ExportButton(books: PreviewData.books, message: .constant("Exportados 3 libros a books-export.csv"))
        .lexiPreview()
}
#endif
#endif
