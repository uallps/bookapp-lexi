import SwiftUI

/// Fila de un libro. No conoce el ViewModel ni las características: muestra lo que
/// le dé el registro para este libro.
struct BookRowView: View {
    let book: Book
    let changeStatus: () -> Void

    var body: some View {
        let pluginViews = PluginRegistry.shared.bookRowViews(for: book)
        HStack(alignment: .center, spacing: LexiTheme.Spacing.md) {
            Button(action: changeStatus) {
                Image(systemName: book.status == .finished ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(book.status == .finished ? LexiTheme.success : LexiTheme.amber)
                    .frame(width: 24, height: 24)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Cambiar estado de \(book.title)")

            BookCoverView(
                title: book.title,
                color: LexiTheme.coverColor(for: book.id)
            )

            VStack(alignment: .leading, spacing: LexiTheme.Spacing.xs) {
                Text(book.title)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(LexiTheme.textPrimary)

                if !book.author.isEmpty {
                    Text(book.author)
                        .lexiRowCaption()
                }

                StatusBadgeView(status: book.status)

                if !pluginViews.isEmpty {
                    VStack(alignment: .leading, spacing: 2) {
                        // Punto de extensión: los datos de los plugins activos.
                        ForEach(pluginViews) { pluginView in
                            pluginView.view
                        }
                    }
                    .padding(.top, 2)
                }
            }

            Spacer(minLength: LexiTheme.Spacing.xs)

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(LexiTheme.textSecondary)
        }
        .lexiCard()
    }
}
