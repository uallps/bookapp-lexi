#if Notas
import SwiftUI

/// F2 (Notas y citas): sección del detalle para crear, editar y eliminar las anotaciones de un libro.
struct BookNotesSection: View {
    let plugin: NotesPlugin
    let bookID: UUID

    var body: some View {
        LexiSection("Notas y citas") {
            ForEach(plugin.notes(for: bookID)) { note in
                HStack {
                    TextField(note.kind.rawValue, text: binding(for: note))
                    Button("Eliminar") { plugin.remove(id: note.id) }
                }
            }
            HStack {
                Button("Añadir nota") { plugin.add(.note, to: bookID) }
                Button("Añadir cita") { plugin.add(.quote, to: bookID) }
            }
        }
    }

    private func binding(for note: BookNote) -> Binding<String> {
        Binding(
            get: { plugin.items.first { $0.id == note.id }?.text ?? note.text },
            set: { plugin.setText($0, id: note.id) }
        )
    }
}

#if os(macOS) || os(iOS)
#Preview("Notas y citas") {
    BookNotesSection(
        plugin: NotesPlugin(config: PreviewData.config(), storage: PreviewData.storage()),
        bookID: PreviewData.book.id
    )
    .lexiPreview()
}
#endif
#endif
