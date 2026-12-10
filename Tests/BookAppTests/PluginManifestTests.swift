import Testing
@testable import BookApp

// Plugins inventados para probar el manifiesto. Apuntan en qué orden los crea el registro.

/// El orden en que el registro ha creado los plugins de una prueba.
@MainActor private var creationLog: [String] = []

/// No requiere ninguno.
final class ManifestBasePlugin: FeaturePlugin {
    let name = "Base"
    init(context: PluginContext) { creationLog.append(name) }
}

/// Requiere `ManifestBasePlugin`: recibe el suyo por el contexto.
final class ManifestDependentPlugin: FeaturePlugin {
    static var requires: [any FeaturePlugin.Type] { [ManifestBasePlugin.self] }
    let name = "Dependiente"
    let base: ManifestBasePlugin?
    init(context: PluginContext) {
        base = context.plugin(ManifestBasePlugin.self)
        creationLog.append(name)
    }
}

/// Otro sin requisitos, para comprobar que se respeta el orden del manifiesto.
final class ManifestOtherPlugin: FeaturePlugin {
    let name = "Otro"
    init(context: PluginContext) { creationLog.append(name) }
}

/// Dos plugins que se requieren entre sí: no hay por cuál empezar.
final class ManifestChickenPlugin: FeaturePlugin {
    static var requires: [any FeaturePlugin.Type] { [ManifestEggPlugin.self] }
    let name = "Gallina"
    init(context: PluginContext) {}
}

final class ManifestEggPlugin: FeaturePlugin {
    static var requires: [any FeaturePlugin.Type] { [ManifestChickenPlugin.self] }
    let name = "Huevo"
    init(context: PluginContext) {}
}

@MainActor
@Suite("Plugins · Manifiesto", .serialized)
struct PluginManifestTests {
    init() { creationLog = [] }

    @Test("Un manifiesto vacío es el producto base: no crea ningún plugin")
    func emptyManifest() throws {
        let registry = PluginRegistry()
        try registry.load([], config: .forTests())
        #expect(registry.plugins.isEmpty)
    }

    @Test("Un plugin se crea después de los que requiere, aunque el manifiesto lo nombre antes")
    func requiredFirst() throws {
        let registry = PluginRegistry()
        try registry.load([ManifestDependentPlugin.self, ManifestOtherPlugin.self, ManifestBasePlugin.self], config: .forTests())
        #expect(creationLog == ["Otro", "Base", "Dependiente"])
        #expect(registry.plugins.map(\.name) == ["Otro", "Base", "Dependiente"])
    }

    @Test("Sin requisitos, los plugins se crean en el orden del manifiesto")
    func manifestOrder() throws {
        let registry = PluginRegistry()
        try registry.load([ManifestOtherPlugin.self, ManifestBasePlugin.self], config: .forTests())
        #expect(creationLog == ["Otro", "Base"])
    }

    @Test("El contexto da a cada plugin el que ha declarado en requires")
    func contextGivesRequired() throws {
        let registry = PluginRegistry()
        try registry.load([ManifestBasePlugin.self, ManifestDependentPlugin.self], config: .forTests())
        let base = try #require(registry.plugin(ManifestBasePlugin.self))
        let dependent = try #require(registry.plugin(ManifestDependentPlugin.self))
        #expect(dependent.base === base)
    }

    @Test("Si falta un plugin requerido, el producto no es válido y no se crea ninguno")
    func missingRequirement() {
        let registry = PluginRegistry()
        #expect(throws: PluginError.missingRequirement(plugin: "ManifestDependentPlugin", requires: "ManifestBasePlugin")) {
            try registry.load([ManifestOtherPlugin.self, ManifestDependentPlugin.self], config: .forTests())
        }
        #expect(registry.plugins.isEmpty)
        #expect(creationLog.isEmpty)
    }

    @Test("Dos plugins que se requieren entre sí no se pueden crear")
    func circularRequirement() {
        let registry = PluginRegistry()
        #expect(throws: PluginError.circularRequirement(plugins: ["ManifestChickenPlugin", "ManifestEggPlugin"])) {
            try registry.load([ManifestChickenPlugin.self, ManifestEggPlugin.self], config: .forTests())
        }
        #expect(registry.plugins.isEmpty)
    }

    @Test("Un tipo repetido en el manifiesto se crea una sola vez")
    func repeatedType() throws {
        let registry = PluginRegistry()
        try registry.load([ManifestBasePlugin.self, ManifestBasePlugin.self], config: .forTests())
        #expect(registry.plugins.count == 1)
    }

    @Test("Los mensajes de error dicen qué plugin falta")
    func errorMessages() {
        #expect(PluginError.missingRequirement(plugin: "A", requires: "B").description
                == "A requiere B, que no está en el manifiesto del producto")
        #expect(PluginError.circularRequirement(plugins: ["A", "B"]).description
                == "Estos plugins se requieren entre sí: A, B")
    }

    // MARK: - El manifiesto de este producto

    /// Se ejecuta en cada producto (Base, Comun, Completa…): su manifiesto tiene que ser válido.
    /// Solo ordena los tipos: no crea los plugins, que leerían los datos de verdad del usuario.
    @Test("El manifiesto de este producto es válido y cada plugin va detrás de los que requiere")
    func productManifest() throws {
        let manifest = PluginManifest.plugins
        let order = try PluginRegistry.creationOrder(of: manifest)
        #expect(order.count == manifest.count)
        for (index, pluginType) in order.enumerated() {
            for required in pluginType.requires {
                let requiredIndex = order.firstIndex { $0 == required }
                #expect(requiredIndex != nil && requiredIndex! < index, "\(pluginType) va antes que \(required)")
            }
        }
    }

#if Sesiones
    @Test("O5 Sesiones requiere F1 Progreso")
    func sessionsRequireProgress() {
        #expect(SessionsPlugin.requires.contains { $0 == ProgressPlugin.self })
        #expect(PluginManifest.plugins.contains { $0 == ProgressPlugin.self })
    }
#endif

#if OpenLibrary
    @Test("Open Library requiere O9 Datos de edición")
    func openLibraryRequiresEdition() {
        #expect(OpenLibraryPlugin.requires.contains { $0 == EditionPlugin.self })
        #expect(PluginManifest.plugins.contains { $0 == EditionPlugin.self })
    }
#endif
}
