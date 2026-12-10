#if Metas
import SwiftUI

/// O3 (Metas): tarjeta de la lista con la meta del año y una barra con lo que se lleva.
struct GoalSummaryView: View {
    let goal: ReadingGoal
    let completedBooks: Int

    var body: some View {
        let text = goal.progressText(completedBooks: completedBooks)
        VStack(alignment: .leading, spacing: LexiTheme.Spacing.sm) {
            HStack(spacing: LexiTheme.Spacing.md) {
                Text("Meta del año")
                    .font(.lexiTitle)
                    .foregroundColor(LexiTheme.textPrimary)
                Text("\(completedBooks) de \(goal.target) libros")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(LexiTheme.amber)
            }
            Text(text)
                .lexiRowCaption()
                .accessibilityLabel(text)
            LexiProgressBar(fraction: goal.target > 0 ? Double(completedBooks) / Double(goal.target) : 0)
        }
        .lexiCard()
    }
}

#if os(macOS) || os(iOS)
#Preview("Meta del año") {
    GoalSummaryView(goal: ReadingGoal(year: 2026, target: 12), completedBooks: 7)
        .lexiPreview()
}
#endif
#endif
