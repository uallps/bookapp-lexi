#if Progreso && (os(macOS) || os(iOS))
import Foundation

/// Progreso de las vistas previas, en memoria.
final class PreviewProgressStorage: ProgressStorageProvider {
    private var stored: [BookProgress]

    init(_ stored: [BookProgress] = []) { self.stored = stored }

    func loadProgress() async throws -> [BookProgress] { stored }
    func saveProgress(_ progress: [BookProgress]) async throws { stored = progress }
}
#endif
