import SwiftUI

/// Portada de un libro como las del prototipo: un lomo de color con dos franjas arriba.
/// El color sale del id del libro, así que es siempre el mismo.
struct BookCoverView: View {
    let color: Color
    var width: CGFloat = 40
    var height: CGFloat = 56

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Rectangle()
                .fill(LexiTheme.amber)
                .frame(width: width * 0.62, height: 3)
            Rectangle()
                .fill(LexiTheme.textPrimary)
                .frame(width: width * 0.4, height: 2)
            Spacer(minLength: 0)
        }
        .padding(.top, LexiTheme.Spacing.sm)
        .padding(.leading, LexiTheme.Spacing.sm)
        .frame(width: width, height: height, alignment: .topLeading)
        .background(RoundedRectangle(cornerRadius: LexiTheme.Radius.small).fill(color))
    }
}

#if os(macOS) || os(iOS)
#Preview("Portadas") {
    HStack(spacing: 16) {
        ForEach(PreviewData.books) { book in
            BookCoverView(color: LexiTheme.coverColor(for: book.id))
        }
        BookCoverView(color: LexiTheme.coverColor(for: PreviewData.book.id), width: 72, height: 104)
    }
    .lexiPreview()
}
#endif
