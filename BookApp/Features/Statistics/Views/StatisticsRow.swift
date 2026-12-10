#if Estadisticas
import SwiftUI

/// F5 (Estadísticas): tarjetas de la lista con el total de libros y cuántos hay en cada estado.
struct StatisticsRow: View {
    let statistics: LibraryStatistics

    var body: some View {
        HStack(spacing: LexiTheme.Spacing.md) {
            figure(statistics.total, "Total", color: LexiTheme.textSecondaryOnLight)
            figure(statistics.pending, "Pendientes", color: LexiTheme.textSecondaryOnLight)
            figure(statistics.reading, "Leyendo", color: Color(red: 0.722, green: 0.459, blue: 0.075))
            figure(statistics.finished, "Leídos", color: Color(red: 0.180, green: 0.545, blue: 0.341))
        }
    }

    /// Una tarjeta crema con la cifra grande, como las del prototipo.
    private func figure(_ value: Int, _ label: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: LexiTheme.Spacing.xs) {
            Text("\(value)")
                .font(.lexiNumber)
                .foregroundColor(LexiTheme.textOnLight)
            Text(label)
                .bookCaption(color: color)
        }
        .lexiCard(LexiTheme.lightSurface, padding: LexiTheme.Spacing.md)
    }
}

#if os(macOS) || os(iOS)
#Preview("Estadísticas") {
    StatisticsRow(statistics: LibraryStatistics(books: PreviewData.books))
        .lexiPreview()
}
#endif
#endif
