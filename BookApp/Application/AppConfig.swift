import SwiftUI
import Observation

/// Configuración de la aplicación en ejecución: dónde se guardan los libros y los interruptores
/// de las características. No sabe qué características hay: cada plugin guarda el suyo con su
/// propia clave (`settingKey`). Todo empieza apagado y cada cambio se guarda en UserDefaults,
/// así que se conserva al cerrar y volver a abrir.
@Observable
final class AppConfig {
    /// Dónde se guardan los libros. En UserDefaults se guarda su nombre ("JSON", "SwiftData").
    var storageType: StorageType {
        didSet { store(storageType.rawValue, forKey: "storageType") }
    }

    /// Los interruptores que ya se han cambiado. Los demás se leen de UserDefaults.
    private var switches: [String: Bool] = [:]

    @ObservationIgnored private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        storageType = StorageType(rawValue: defaults.string(forKey: "storageType") ?? "") ?? .json
    }

    /// Si la característica con esta clave está encendida.
    func isOn(_ key: String) -> Bool {
        switches[key] ?? defaults.object(forKey: key) as? Bool ?? false
    }

    /// Enciende o apaga la característica con esta clave.
    func setOn(_ isOn: Bool, forKey key: String) {
        switches[key] = isOn
        store(isOn, forKey: key)
    }

    /// Un enlace al interruptor de una característica, para su `Toggle` de Ajustes.
    func binding(forKey key: String) -> Binding<Bool> {
        Binding(
            get: { self.isOn(key) },
            set: { self.setOn($0, forKey: key) }
        )
    }

    private func store(_ value: Any, forKey key: String) {
        defaults.set(value, forKey: key)
        // En Linux y Windows, UserDefaults escribe en disco más tarde: lo forzamos ya.
        defaults.synchronize()
    }
}
