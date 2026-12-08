import SwiftUI
import Observation

/// Feature flags en ejecución: qué características, comunes (F) y originales (O), muestra la app y dónde guarda los libros.
/// Es configuración de la aplicación, no datos de los libros. Todas empiezan desactivadas y
/// cada valor se guarda en UserDefaults al cambiar, así que se conserva al cerrar y volver a abrir.
@Observable
final class AppConfig {
    var enableProgress: Bool {   // F1: Progreso
        didSet { store(enableProgress, forKey: "enableProgress") }
    }
    var enableNotes: Bool {   // F2: Notas y citas
        didSet { store(enableNotes, forKey: "enableNotes") }
    }
    var enableCategories: Bool {   // F3: Categorías
        didSet { store(enableCategories, forKey: "enableCategories") }
    }
    var enableRatings: Bool {   // F4: Valoraciones y reseñas
        didSet { store(enableRatings, forKey: "enableRatings") }
    }
    var enableStatistics: Bool {   // F5: Estadísticas
        didSet { store(enableStatistics, forKey: "enableStatistics") }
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
    var enableLoans: Bool {   // O4: Préstamos
        didSet { store(enableLoans, forKey: "enableLoans") }
    }
    var enableEdition: Bool {   // O9: Datos de edición
        didSet { store(enableEdition, forKey: "enableEdition") }
    }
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
        enableNotes = defaults.object(forKey: "enableNotes") as? Bool ?? false
        enableCategories = defaults.object(forKey: "enableCategories") as? Bool ?? false
        enableRatings = defaults.object(forKey: "enableRatings") as? Bool ?? false
        enableStatistics = defaults.object(forKey: "enableStatistics") as? Bool ?? false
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
        enableLoans = defaults.object(forKey: "enableLoans") as? Bool ?? false
        enableEdition = defaults.object(forKey: "enableEdition") as? Bool ?? false
        storageType = StorageType(rawValue: defaults.string(forKey: "storageType") ?? "") ?? .json
#if Busqueda
        enableBusqueda = defaults.object(forKey: "enableBusqueda") as? Bool ?? false
#endif
    }

    /// Un enlace a un ajuste, para el interruptor de cada plugin.
    func binding(_ setting: ReferenceWritableKeyPath<AppConfig, Bool>) -> Binding<Bool> {
        Binding(
            get: { self[keyPath: setting] },
            set: { self[keyPath: setting] = $0 }
        )
    }

    private func store(_ value: Any, forKey key: String) {
        defaults.set(value, forKey: key)
        // En Linux y Windows, UserDefaults escribe en disco más tarde: lo forzamos ya.
        defaults.synchronize()
    }
}
