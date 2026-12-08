#if Estadisticas
import SwiftUI

/// F5 (Estadísticas): fila de la lista con el total de libros y cuántos hay en cada estado.
struct StatisticsRow: View {
    let statistics: LibraryStatistics

    var body: some View {
        HStack(spacing: 24) {
            figure(statistics.total, "Total", color: .bookAccent)
            figure(statistics.pending, "Pendientes", color: ReadingStatus.pending.color)
            figure(statistics.reading, "Leyendo", color: ReadingStatus.reading.color)
            figure(statistics.finished, "Leídos", color: ReadingStatus.finished.color)
        }
        .padding(.vertical, 4)
    }

    private func figure(_ value: Int, _ label: String, color: Color) -> some View {
        VStack(alignment: .leading) {
            Text("\(value)")
                .font(.headline)
            Text(label)
                .bookCaption(color: color)
        }
    }
}
#endif
