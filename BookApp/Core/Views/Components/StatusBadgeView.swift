import SwiftUI

/// Píldora con el estado de lectura: color y símbolo, para no depender solo del color.
struct StatusBadgeView: View {
    let status: ReadingStatus

    var body: some View {
        HStack(spacing: LexiTheme.Spacing.xs) {
#if !os(Linux)
            // En Linux (GTK) el símbolo sale demasiado grande para una píldora: allí basta el texto.
            Image(systemName: status.iconName)
                .font(.caption2)
                .foregroundColor(status.color)
#endif
            Text(status.rawValue)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(status.color)
        }
        .padding(.horizontal, LexiTheme.Spacing.sm)
        .padding(.vertical, 2)
        .background(RoundedRectangle(cornerRadius: LexiTheme.Radius.pill).fill(LexiTheme.surfaceElevated))
    }
}

#if os(macOS) || os(iOS)
#Preview("Estados de lectura") {
    HStack {
        StatusBadgeView(status: .pending)
        StatusBadgeView(status: .reading)
        StatusBadgeView(status: .finished)
    }
    .lexiPreview()
}
#endif
