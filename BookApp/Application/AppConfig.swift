import Foundation
import Observation

/// Feature flags en ejecución: qué características, comunes (F) y originales (O), muestra la app y dónde guarda los libros.
/// Es configuración de la aplicación, no datos de los libros. Todas empiezan desactivadas y
/// cada valor se guarda en UserDefaults al cambiar, así que se conserva al cerrar y volver a abrir.
@Observable
final class AppConfig {
    var enableProgress: Bool {   // F1: Progreso
        didSet { store(enableProgress, forKey: "enableProgress") }
    }
    var enableF2: Bool {
        didSet { store(enableF2, forKey: "enableF2") }
    }
    var enableF3: Bool {
        didSet { store(enableF3, forKey: "enableF3") }
    }
    var enableF4: Bool {
        didSet { store(enableF4, forKey: "enableF4") }
    }
    var enableF5: Bool {
        didSet { store(enableF5, forKey: "enableF5") }
    }
#if FechasLectura
    var enableReadingDates: Bool {   // O10: Fechas de lectura
        didSet { store(enableReadingDates, forKey: "enableReadingDates") }
    }
#endif
    var enableExport: Bool {   // O7: Exportar biblioteca
        didSet { store(enableExport, forKey: "enableExport") }
    }
    var enableImport: Bool {   // O8: Importar biblioteca
        didSet { store(enableImport, forKey: "enableImport") }
    }
    var enableFavorites: Bool {   // O1: Favoritos
        didSet { store(enableFavorites, forKey: "enableFavorites") }
    }
    var enableSessions: Bool {   // O5: Sesiones de lectura (requiere F1)
        didSet { store(enableSessions, forKey: "enableSessions") }
    }
#if Metas
    var enableGoals: Bool {   // O3: Metas de lectura
        didSet { store(enableGoals, forKey: "enableGoals") }
    }
#endif
#if Deseos
    var enableWishlist: Bool {   // O2: Lista de deseos
        didSet { store(enableWishlist, forKey: "enableWishlist") }
    }
#endif
    /// Dónde se guardan los libros. En UserDefaults se guarda su nombre ("JSON", "SwiftData").
    var storageType: StorageType {
        didSet { store(storageType.rawValue, forKey: "storageType") }
    }
#if Busqueda
    var enableBusqueda: Bool {   // O6: Búsqueda y ordenación
        didSet { store(enableBusqueda, forKey: "enableBusqueda") }
    }
#endif

    @ObservationIgnored private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        enableProgress = defaults.object(forKey: "enableProgress") as? Bool ?? false
        enableF2 = defaults.object(forKey: "enableF2") as? Bool ?? false
        enableF3 = defaults.object(forKey: "enableF3") as? Bool ?? false
        enableF4 = defaults.object(forKey: "enableF4") as? Bool ?? false
        enableF5 = defaults.object(forKey: "enableF5") as? Bool ?? false
#if FechasLectura
        enableReadingDates = defaults.object(forKey: "enableReadingDates") as? Bool ?? false
#endif
        enableExport = defaults.object(forKey: "enableExport") as? Bool ?? false
        enableImport = defaults.object(forKey: "enableImport") as? Bool ?? false
        enableFavorites = defaults.object(forKey: "enableFavorites") as? Bool ?? false
        enableSessions = defaults.object(forKey: "enableSessions") as? Bool ?? false
#if Metas
        enableGoals = defaults.object(forKey: "enableGoals") as? Bool ?? false
#endif
#if Deseos
        enableWishlist = defaults.object(forKey: "enableWishlist") as? Bool ?? false
#endif
        storageType = StorageType(rawValue: defaults.string(forKey: "storageType") ?? "") ?? .json
#if Busqueda
        enableBusqueda = defaults.object(forKey: "enableBusqueda") as? Bool ?? false
#endif
    }

    private func store(_ value: Any, forKey key: String) {
        defaults.set(value, forKey: key)
        // En Linux y Windows, UserDefaults escribe en disco más tarde: lo forzamos ya.
        defaults.synchronize()
    }
}
