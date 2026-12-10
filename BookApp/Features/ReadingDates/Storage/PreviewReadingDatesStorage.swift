#if FechasLectura && (os(macOS) || os(iOS))
import Foundation

/// Fechas de lectura de las vistas previas, en memoria.
final class PreviewReadingDatesStorage: ReadingDatesStorageProvider {
    private var stored: [ReadingDates] = []

    func loadDates() async throws -> [ReadingDates] { stored }
    func saveDates(_ dates: [ReadingDates]) async throws { stored = dates }
}
#endif
