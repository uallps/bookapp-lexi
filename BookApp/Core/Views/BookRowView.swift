import SwiftUI

/// Fila de un libro. No conoce el ViewModel ni las características: muestra lo que
/// le dé el registro para este libro.
struct BookRowView: View {
    let book: Book
    let changeStatus: () -> Void

    var body: some View {
        HStack {
            Button(action: changeStatus) {
                Image(systemName: book.status == .finished ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(.bookAccent)
            }
            .buttonStyle(.plain)
            VStack(alignment: .leading) {
                Text(book.title)
                if !book.author.isEmpty {
                    Text(book.author)
                        .bookCaption()
                }
                Text(book.status.rawValue)
                    .bookCaption(color: book.status.color)
                // Punto de extensión: los datos de los plugins activos.
                ForEach(PluginRegistry.shared.bookRowViews(for: book)) { pluginView in
                    pluginView.view
                }
            }
        }
    }
}
