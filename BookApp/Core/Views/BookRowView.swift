import SwiftUI

/// Fila de un libro en la lista: tarjeta con el botón de estado, la portada, el título,
/// el autor, el estado y lo que añadan los plugins activos.
struct BookRowView: View {
    let book: Book
    /// Lo da la lista: la fila no sabe cómo se guarda el cambio.
    let changeStatus: () -> Void

    var body: some View {
        let pluginViews = PluginRegistry.shared.bookRowViews(for: book)
        HStack(alignment: .center, spacing: LexiTheme.Spacing.md) {
            // Botón pequeño a la izquierda: cambia el estado sin abrir el detalle.
            Button(action: changeStatus) {
                Image(systemName: book.status == .finished ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(book.status == .finished ? LexiTheme.success : LexiTheme.amber)
                    .frame(width: 24, height: 24)
                    // En Windows el botón pinta su fondo gris si la etiqueta no lo tapa.
                    .background(LexiTheme.surface)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Cambiar estado de \(book.title)")

            BookCoverView(color: LexiTheme.coverColor(for: book.id))

            VStack(alignment: .leading, spacing: LexiTheme.Spacing.xs) {
                Text(book.title)
                    .font(.headline)
                    .foregroundColor(LexiTheme.textPrimary)
                if !book.author.isEmpty {
                    Text(book.author)
                        .lexiRowCaption()
                }
                StatusBadgeView(status: book.status)
                // Punto de extensión: los datos de los plugins activos.
                ForEach(pluginViews) { pluginView in
                    pluginView.view
                }
            }

#if os(macOS) || os(iOS)
            // En Windows y Linux la flecha la pone la lista, en el borde de la tarjeta (ver BookListView).
            Spacer(minLength: LexiTheme.Spacing.xs)
            BookRowChevron()
#endif
        }
        .rowCard()
    }
}

private extension View {
    /// La tarjeta de la fila. En Windows y Linux el enlace al detalle no se estira a lo ancho:
    /// la fila solo lleva el fondo, y la tarjeta la pone la lista alrededor del enlace.
    func rowCard() -> some View {
#if os(macOS) || os(iOS)
        lexiCard(padding: LexiTheme.Spacing.md)
#else
        background(LexiTheme.surface)
#endif
    }
}

/// La flecha que indica que la fila abre el detalle.
struct BookRowChevron: View {
    var body: some View {
        Image(systemName: "chevron.right")
            .font(.caption)
            .foregroundColor(LexiTheme.textSecondary)
    }
}

#if os(macOS) || os(iOS)
#Preview("Fila de libro") {
    VStack {
        ForEach(PreviewData.books) { book in
            BookRowView(book: book, changeStatus: {})
        }
    }
    .lexiPreview()
}
#endif
