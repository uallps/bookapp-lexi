import Foundation
import SwiftUI
import Testing
@testable import BookApp

@MainActor
@Suite("Core · Modelo y ajustes")
struct BookStorageTests {
    @Test("Un libro se guarda en JSON y se lee igual, en cualquier estado", arguments: ReadingStatus.allCases)
    func roundTrip(status: ReadingStatus) async throws {
        let storage = JSONListStorage<Book>(fileURL: temporaryFile())
        defer { try? FileManager.default.removeItem(at: storage.fileURL) }
        let book = Book(title: "Cien años de soledad", author: "Gabriel García Márquez", status: status)
        try await storage.save([book])

        let loaded = try #require(try await storage.load().first)
        #expect(loaded.id == book.id)
        #expect(loaded.title == book.title)
        #expect(loaded.author == book.author)
        #expect(loaded.status == status)
    }

    @Test("Sin fichero, la lista está vacía")
    func missingFile() async throws {
        #expect(try await JSONListStorage<Book>(fileURL: temporaryFile()).load().isEmpty)
    }

    @Test("Los ajustes empiezan apagados y se conservan al volver a abrir")
    func settings() throws {
        let suite = "BookAppTests.Settings"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        defer { defaults.removePersistentDomain(forName: suite) }

        let config = AppConfig(defaults: defaults)
        // Las claves son de los plugins: la configuración guarda cualquiera sin conocerla.
        #expect(!config.isOn("enableUna"))
        config.binding(forKey: "enableUna").wrappedValue = true
        #expect(config.isOn("enableUna"))
        #expect(AppConfig(defaults: defaults).isOn("enableUna"))
        #expect(!AppConfig(defaults: defaults).isOn("enableOtra"))
    }
}
