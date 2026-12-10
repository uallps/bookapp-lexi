#if Prestamos
import SwiftUI

/// O4 (Préstamos): sección del detalle para prestar el libro o marcarlo como devuelto.
struct BookLoanSection: View {
    let plugin: LoansPlugin
    let bookID: UUID

    var body: some View {
        LexiSection("Préstamo") {
            if let loan = plugin.activeLoan(for: bookID) {
                Text(loan.detail)
                Button("Marcar devuelto") { plugin.markReturned(bookID) }
            } else {
                HStack {
                    TextField("Prestado a", text: Binding(
                        get: { plugin.newPerson[bookID] ?? "" },
                        set: { plugin.newPerson[bookID] = $0 }
                    ))
                    Button("Prestar") { plugin.lendToNewPerson(bookID) }
                }
            }
        }
    }
}

#if os(macOS) || os(iOS)
#Preview("Préstamo") {
    BookLoanSection(
        plugin: LoansPlugin(config: PreviewData.config(), storage: PreviewData.storage()),
        bookID: PreviewData.book.id
    )
    .lexiPreview()
}
#endif
#endif
