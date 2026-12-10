#if Metas
import SwiftUI

struct GoalSettingsSection: View {
    let plugin: GoalsPlugin

    private var currentGoal: ReadingGoal { plugin.goal() }

    var body: some View {
        LexiSection("Meta de lectura") {
            HStack(spacing: LexiTheme.Spacing.md) {
                Text("Objetivo para \(String(currentGoal.year)): \(currentGoal.target) libros")
                Button("−1") { plugin.setTarget(currentGoal.target - 1, for: currentGoal.year) }
                    .disabled(currentGoal.target == 0)
                Button("+1") { plugin.setTarget(currentGoal.target + 1, for: currentGoal.year) }
            }
        }
    }
}

#if os(macOS) || os(iOS)
#Preview("Meta en Ajustes") {
    GoalSettingsSection(plugin: GoalsPlugin(config: PreviewData.config(), fileURL: PreviewData.temporaryFile()))
        .lexiPreview()
}
#endif
#endif
