#if Valoraciones
import SwiftUI

/// F4 (Valoraciones y reseñas): sección del detalle con las estrellas y, una vez valorado, la reseña.
struct BookRatingSection: View {
    let plugin: RatingsPlugin
    let bookID: UUID

    var body: some View {
        let rating = plugin.rating(for: bookID)
        LexiSection("Valoración") {
            Text("¿Qué te ha parecido?")
                .bookCaption()
            HStack(spacing: LexiTheme.Spacing.sm) {
                ForEach(Array(BookRating.range), id: \.self) { star in
                    Button(star <= (rating?.stars ?? 0) ? "★" : "☆") { plugin.setStars(star, for: bookID) }
                        .buttonStyle(.plain)
                        .font(.title2)
                        .foregroundColor(LexiTheme.amber)
                        .accessibilityLabel(star == 1 ? "1 estrella" : "\(star) estrellas")
                }
            }
            if rating != nil {
                TextField("Reseña", text: Binding(
                    get: { plugin.rating(for: bookID)?.review ?? "" },
                    set: { plugin.setReview($0, for: bookID) }
                ))
                Button("Quitar valoración") { plugin.remove(for: bookID) }
            }
        }
    }
}

#if os(macOS) || os(iOS)
#Preview("Valoración") {
    BookRatingSection(
        plugin: RatingsPlugin(config: PreviewData.config(), storage: PreviewData.storage()),
        bookID: PreviewData.book.id
    )
    .lexiPreview()
}
#endif
#endif
