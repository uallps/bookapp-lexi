#if Busqueda
import SwiftUI

/// O6 (Búsqueda): campo de búsqueda y botón de orden juntos, en un panel encima de los libros.
/// Recibe el LibraryQuery como @Bindable para que los cambios en texto y orden
/// se propaguen reactivamente a visibleBooks.
struct SearchBarView: View {
    @Bindable var query: LibraryQuery

    var body: some View {
        HStack(spacing: LexiTheme.Spacing.md) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(LexiTheme.panelSecondaryText)
            TextField("Buscar por título o autor", text: $query.text)
                .textFieldStyle(.roundedBorder)
            Button(query.order.label) {
                query.order = query.order.next
            }
            .buttonStyle(.bordered)
        }
        .lexiPanel()
    }
}

#if os(macOS) || os(iOS)
#Preview("Búsqueda") {
    SearchBarView(query: LibraryQuery())
        .lexiPreview()
}
#endif
#endif
