import SwiftUI

/// Portada generada de forma determinista con un color fijo de la paleta,
/// detalles de lomo inspirados en el prototipo y la inicial del título.
struct BookCoverView: View {
    let title: String
    let color: Color
    var width: CGFloat = 40
    var height: CGFloat = 56

    private var initial: String {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.first.map { String($0).uppercased() } ?? "L"
    }

    var body: some View {
        ZStack(alignment: .leading) {
            RoundedRectangle(cornerRadius: LexiTheme.Radius.small)
                .fill(color)
                .frame(width: width, height: height)

            // Lomo sutil en el borde izquierdo, como en las portadas del prototipo.
            Rectangle()
                .fill(LexiTheme.textPrimary.opacity(0.14))
                .frame(width: 4, height: height)

            VStack(spacing: LexiTheme.Spacing.xs) {
                RoundedRectangle(cornerRadius: 2)
                    .fill(LexiTheme.amber.opacity(0.75))
                    .frame(width: width * 0.48, height: 3)

                Text(initial)
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(LexiTheme.textPrimary)

                RoundedRectangle(cornerRadius: 2)
                    .fill(LexiTheme.textPrimary.opacity(0.35))
                    .frame(width: width * 0.36, height: 2)
            }
            .frame(width: width, height: height)
        }
        .clipShape(RoundedRectangle(cornerRadius: LexiTheme.Radius.small))
        .overlay(
            RoundedRectangle(cornerRadius: LexiTheme.Radius.small)
                .stroke(LexiTheme.textPrimary.opacity(0.16), lineWidth: 1)
        )
    }
}
