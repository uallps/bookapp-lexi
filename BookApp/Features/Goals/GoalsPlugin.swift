#if Metas
import SwiftUI
import Observation

/// Mantiene una meta por año en goals.json. No depende de la biblioteca ni modifica Book.
@Observable
final class GoalsPlugin: FeaturePlugin {
    let name = "Metas de lectura"

    private(set) var goals: [ReadingGoal] = [] {
        didSet { save() }
    }

    @ObservationIgnored private let config: AppConfig
    @ObservationIgnored private let fileURL: URL

    /// Por defecto guarda en goals.json; en pruebas se le pasa otro fichero.
    init(config: AppConfig, fileURL: URL? = nil) {
        self.config = config
        self.fileURL = fileURL ?? JSONListStorage<ReadingGoal>(filename: "goals.json").fileURL
        load()
    }

    func goal(for year: Int = Calendar.current.component(.year, from: Date())) -> ReadingGoal {
        goals.first(where: { $0.year == year }) ?? ReadingGoal(year: year, target: 12)
    }

    func setTarget(_ target: Int, for year: Int = Calendar.current.component(.year, from: Date())) {
        let safeTarget = max(0, target)
        if let index = goals.firstIndex(where: { $0.year == year }) {
            goals[index].target = safeTarget
        } else {
            goals.append(ReadingGoal(year: year, target: safeTarget))
        }
    }

    private func load() {
        do {
            let data = try Data(contentsOf: fileURL)
            goals = try JSONDecoder().decode([ReadingGoal].self, from: data)
        } catch {
            goals = []
        }
    }

    private func save() {
        do {
            try FileManager.default.createDirectory(
                at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
            try JSONEncoder().encode(goals).write(to: fileURL, options: .atomic)
        } catch {
            print("No se han guardado las metas: \(error)")
        }
    }
}

// MARK: - LibraryPlugin: las vistas que aporta

extension GoalsPlugin: LibraryPlugin {
    var isEnabled: Bool { config.enableGoals }

    var libraryPlace: LibraryPlace { .summary }

    func libraryView(for library: BookLibrary) -> some View {
        GoalSummaryView(
            goal: goal(),
            completedBooks: library.books.filter { $0.status == .finished }.count
        )
    }

    func settingsView() -> some View {
        Toggle("O3: Mostrar meta de lectura", isOn: config.binding(\.enableGoals))
    }

    func settingsSection() -> (some View)? {
        GoalSettingsSection(plugin: self)
            .inlinedOnWindows()
    }
}
#endif
