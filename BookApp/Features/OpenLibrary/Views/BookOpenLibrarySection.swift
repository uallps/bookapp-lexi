#if OpenLibrary
import SwiftUI

/// Open Library: sección del detalle que completa los datos del libro a partir del ISBN de Edición.
struct BookOpenLibrarySection: View {
    let plugin: OpenLibraryPlugin
    let bookID: UUID

    var body: some View {
        LexiSection("Open Library") {
            Text("Rellena la editorial, el año y el total de páginas a partir del ISBN.")
                .bookCaption()
            Button("Completar con Open Library") {
                _Concurrency.Task { await plugin.complete(bookID: bookID) }
            }
            .disabled(plugin.lookup(for: bookID) == .searching)
            if let lookup = plugin.lookup(for: bookID) {
                status(lookup)
            }
        }
    }

    /// Lo que se ve después de pulsar, según cómo haya ido.
    @ViewBuilder
    private func status(_ lookup: OpenLibraryLookup) -> some View {
        switch lookup {
        case .invalidISBN:
            Text("Escribe antes un ISBN válido en Edición")
                .bookCaption(color: LexiTheme.danger)
        case .searching:
            Text("Buscando en Open Library…")
                .bookCaption()
        case .found(let book):
            Text("Encontrado: \(book.title)")
                .bookCaption(color: LexiTheme.panelText)
            if !book.summary.isEmpty {
                Text(book.summary)
                    .bookCaption()
            }
        case .notFound:
            Text("Open Library no tiene este ISBN")
                .bookCaption(color: LexiTheme.danger)
        case .failed:
            Text("Sin conexión con Open Library: puedes escribir los datos a mano")
                .bookCaption(color: LexiTheme.danger)
        }
    }
}

#if os(macOS) || os(iOS)
/// Open Library de las vistas previas: responde al momento, sin salir a internet.
private struct PreviewLookupService: BookLookupService {
    var book: OpenLibraryBook?
    var fails = false

    func book(isbn: String) async throws -> OpenLibraryBook? {
        if fails { throw URLError(.notConnectedToInternet) }
        return book
    }
}

/// La sección de un libro con ISBN; si `searches`, ya se ha pulsado el botón.
@MainActor
private func previewSection(service: PreviewLookupService, searches: Bool) -> some View {
    let edition = EditionPlugin(config: PreviewData.config(enabling: [EditionPlugin.settingKey]), storage: PreviewData.storage())
    edition.update(EditionInfo(bookID: PreviewData.book.id, isbn: "9780060883287"))
    let plugin = OpenLibraryPlugin(edition: edition, service: service,
                                   defaults: UserDefaults(suiteName: "LexiPreviews.\(UUID().uuidString)")!)
    return BookOpenLibrarySection(plugin: plugin, bookID: PreviewData.book.id)
        .task { if searches { await plugin.complete(bookID: PreviewData.book.id) } }
        .lexiPreview()
}

#Preview("Open Library · sin buscar") {
    previewSection(service: PreviewLookupService(), searches: false)
}

#Preview("Open Library · encontrado") {
    previewSection(service: PreviewLookupService(book: OpenLibraryBook(
        title: "One Hundred Years of Solitude", pages: 448, publishDate: "February 21, 2006",
        publishers: ["Harper Perennial Modern Classics"]
    )), searches: true)
}

#Preview("Open Library · sin red") {
    previewSection(service: PreviewLookupService(fails: true), searches: true)
}
#endif
#endif
