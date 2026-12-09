import SwiftUI

/// Etiqueta de estado de lectura con icono y color para garantizar accesibilidad.
struct StatusBadgeView: View {
    let status: ReadingStatus

    var body: some View {
        HStack(spacing: LexiTheme.Spacing.xs) {
            Image(systemName: status.iconName)
                .font(.caption2)
                .foregroundColor(status.color)
            Text(status.rawValue)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(status.color)
        }
        .padding(.horizontal, LexiTheme.Spacing.sm)
        .padding(.vertical, 3)
        .background(LexiTheme.surfaceElevated)
        .clipShape(Capsule())
        .overlay(
            Capsule()
                .stroke(status.color.opacity(0.45), lineWidth: 1)
        )
    }
}
