import Testing
@testable import BookApp

/// Prueba rota a propósito (sesión 10): demuestra que la protección de `main` no deja fusionar
/// una pull request con pruebas en rojo. Esta rama no se fusiona.
@Suite("Protección de main")
struct ProteccionMainTests {
    @Test("Tras Pendiente viene Leído (falso: viene Leyendo)")
    func brokenOnPurpose() {
        #expect(ReadingStatus.pending.next == .finished)
    }
}
