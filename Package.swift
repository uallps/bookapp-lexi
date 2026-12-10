// swift-tools-version: 6.2
// Paquete para Linux y Windows. Compila la MISMA carpeta BookApp/ que usa Xcode
// (en Mac se abre BookApp.xcodeproj y se usa el SwiftUI de Apple).
import PackageDescription

#if os(Linux)
let backend: Target.Dependency = .product(name: "BackendGTK4", package: "SwiftOpenUI")
#elseif os(Windows)
let backend: Target.Dependency = .product(name: "BackendWin32", package: "SwiftOpenUI")
#else
let backend: Target.Dependency? = nil
#endif

/// Ajustes de Swift de la app y de sus pruebas: los mismos que en el proyecto de Xcode.
let swiftSettings: [SwiftSetting] = [
    .swiftLanguageMode(.v5),
    .defaultIsolation(MainActor.self),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableUpcomingFeature("InferIsolatedConformances"),
    .enableUpcomingFeature("MemberImportVisibility"),
]

let package = Package(
    name: "BookApp",
    // Productos de la línea: cada trait activo es una variable de compilación (#if Progreso).
    // En Xcode, el mismo papel lo cumple el target «BookApp Progreso».
    traits: [
        .trait(name: "Progreso", description: "Característica F1: progreso de lectura del libro"),
        .trait(name: "Notas", description: "Característica F2: notas y citas"),
        .trait(name: "Categorias", description: "Característica F3: categorías y filtro"),
        .trait(name: "Valoraciones", description: "Característica F4: valoraciones y reseñas"),
        .trait(name: "Estadisticas", description: "Característica F5: estadísticas de la biblioteca"),
        .trait(name: "FechasLectura", description: "Característica O10: fechas de inicio y fin de lectura"),
        .trait(name: "Deseos", description: "Característica O2: lista de deseos"),
        .trait(name: "Metas", description: "Característica O3: metas de lectura"),
        .trait(name: "Prestamos", description: "Característica O4: préstamos"),
        .trait(name: "Busqueda", description: "Característica O6: búsqueda y ordenación de libros"),
        .trait(name: "Exportar", description: "Característica O7: exportar la biblioteca a CSV"),
        .trait(name: "Importar", description: "Característica O8: importar la biblioteca desde CSV"),
        .trait(name: "Edicion", description: "Característica O9: datos de edición (ISBN, editorial y año)"),
        .trait(name: "Favoritos", description: "Característica O1: libros favoritos y filtro"),
        // O5 requiere F1: activar Sesiones activa también Progreso.
        .trait(name: "Sesiones", description: "Característica O5: sesiones de lectura y racha (requiere F1)",
               enabledTraits: ["Progreso"]),
        // Open Library requiere O9: activar OpenLibrary activa también Edicion.
        .trait(name: "OpenLibrary", description: "Sesión 11: completar los datos por ISBN con Open Library (requiere O9)",
               enabledTraits: ["Edicion"]),
        // Producto común: las cinco características comunes (F1–F5).
        .trait(name: "Comun", description: "Características comunes F1 a F5", enabledTraits: [
            "Progreso",
            "Notas",
            "Categorias",
            "Valoraciones",
            "Estadisticas",
        ]),
        // Producto completo: todas las características de la línea a la vez.
        .trait(name: "Completa", description: "Todas las características", enabledTraits: [
            "Comun",
            "FechasLectura",
            "Deseos",
            "Metas",
            "Prestamos",
            "Edicion",
            "Busqueda",
            "Exportar",
            "Importar",
            "Favoritos",
            "Sesiones",
            "OpenLibrary",
        ]),
    ],
    dependencies: [
        .package(url: "https://github.com/uallps/SwiftOpenUI.git", branch: "uallps"),
    ],
    targets: [
        // Sustituye al SwiftUI de Apple: `import SwiftUI` trae SwiftOpenUI y su backend.
        .target(
            name: "SwiftUI",
            dependencies: [.product(name: "SwiftOpenUI", package: "SwiftOpenUI")] + [backend].compactMap { $0 },
            path: "Compat/SwiftUI"
        ),
        .executableTarget(
            name: "BookApp",
            dependencies: ["SwiftUI"],
            path: "BookApp",
            exclude: ["Assets.xcassets"],
            swiftSettings: swiftSettings
        ),
        // Las pruebas, de la misma carpeta que usa Xcode: `swift test` o, para un producto, `swift test --traits Completa`.
        .testTarget(
            name: "BookAppTests",
            dependencies: ["BookApp", "SwiftUI"],
            path: "Tests/BookAppTests",
            swiftSettings: swiftSettings
        ),
    ]
)
