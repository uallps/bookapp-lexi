#if Metas
import Foundation
import Testing
@testable import BookApp

@MainActor
@Suite("O3 · Metas de lectura")
struct GoalsPluginTests {
    @Test("El porcentaje es correcto, también con objetivo 0")
    func percentage() {
        #expect(ReadingGoal(year: 2026, target: 12).progressText(completedBooks: 3) == "Meta 2026: 3/12 libros (25 %)")
        #expect(ReadingGoal(year: 2026, target: 0).progressText(completedBooks: 3) == "Meta 2026: 3/0 libros (0 %)")
    }

    @Test("El objetivo se conserva al volver a abrir y no baja de 0")
    func persistence() {
        let fileURL = temporaryFile()
        defer { try? FileManager.default.removeItem(at: fileURL) }
        let plugin = GoalsPlugin(config: .forTests(), fileURL: fileURL)
        #expect(plugin.goal(for: 2026).target == 12)
        plugin.setTarget(20, for: 2026)
        #expect(GoalsPlugin(config: .forTests(), fileURL: fileURL).goal(for: 2026).target == 20)
        plugin.setTarget(-1, for: 2026)
        #expect(plugin.goal(for: 2026).target == 0)
    }
}
#endif
