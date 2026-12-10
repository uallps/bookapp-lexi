#if Edicion
import SwiftUI

/// O9 (Datos de edición): sección del detalle con el ISBN, la editorial y el año.
struct BookEditionSection: View {
    let plugin: EditionPlugin
    let bookID: UUID

    var body: some View {
        let edition = plugin.edition(for: bookID)
        LexiSection("Edición") {
            TextField("ISBN", text: binding(\.isbn))
            if edition.hasInvalidISBN {
                Text("ISBN no válido")
                    .bookCaption(color: LexiTheme.danger)
            }
            TextField("Editorial", text: binding(\.publisher))
            TextField("Año", text: Binding(
                get: { plugin.edition(for: bookID).year.map { String($0) } ?? "" },
                set: { plugin.setYear($0, for: bookID) }
            ))
            if edition.hasInvalidYear() {
                Text("Año no válido")
                    .bookCaption(color: LexiTheme.danger)
            }
        }
    }

    private func binding(_ keyPath: WritableKeyPath<EditionInfo, String>) -> Binding<String> {
        Binding(
            get: { plugin.edition(for: bookID)[keyPath: keyPath] },
            set: { value in
                var edition = plugin.edition(for: bookID)
                edition[keyPath: keyPath] = value
                plugin.update(edition)
            }
        )
    }
}

#if os(macOS) || os(iOS)
#Preview("Edición") {
    BookEditionSection(
        plugin: EditionPlugin(config: PreviewData.config(), storage: PreviewData.storage()),
        bookID: PreviewData.book.id
    )
    .lexiPreview()
}
#endif
#endif
