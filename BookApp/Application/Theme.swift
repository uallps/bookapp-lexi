import SwiftUI

/// Tipo de espaciado compatible con SwiftUI (`CGFloat` en Apple) y SwiftOpenUI (`Int` en Windows y Linux).
#if os(macOS) || os(iOS)
typealias LexiSpacing = CGFloat
#else
typealias LexiSpacing = Int
#endif

/// Sistema de diseño de Lexi: paleta, escala de espacios, radios, estilos de texto
/// y modificadores compartidos entre macOS, Windows y Linux.
enum LexiTheme {
    // MARK: - Paleta

    /// Fondo principal verde bosque profundo.
    static let background = Color(red: 0.047, green: 0.125, blue: 0.090)
    /// Superficie de tarjetas oscuras (filas, resúmenes, detalle).
    static let surface = Color(red: 0.078, green: 0.184, blue: 0.133)
    /// Superficie elevada para pistas de progreso y chips inactivos.
    static let surfaceElevated = Color(red: 0.106, green: 0.235, blue: 0.173)
    /// Borde sutil sobre superficies oscuras.
    static let border = Color(red: 0.157, green: 0.294, blue: 0.227)

    /// Superficie clara crema cálido (tarjetas destacadas y secciones con controles nativos).
    static let lightSurface = Color(red: 0.957, green: 0.945, blue: 0.918)
    /// Borde sutil sobre tarjetas claras.
    static let lightBorder = Color(red: 0.847, green: 0.835, blue: 0.796)

    /// Acento ámbar-oro de la marca.
    static let amber = Color(red: 0.910, green: 0.616, blue: 0.118)
    /// Texto oscuro sobre botones y píldoras ámbar.
    static let onAmber = Color(red: 0.055, green: 0.133, blue: 0.098)

    /// Texto principal sobre fondos oscuros.
    static let textPrimary = Color(red: 0.957, green: 0.945, blue: 0.918)
    /// Texto secundario sobre fondos oscuros.
    static let textSecondary = Color(red: 0.580, green: 0.678, blue: 0.627)
    /// Texto principal sobre tarjetas claras.
    static let textOnLight = Color(red: 0.055, green: 0.133, blue: 0.098)
    /// Texto secundario sobre tarjetas claras.
    static let textSecondaryOnLight = Color(red: 0.275, green: 0.380, blue: 0.329)

    /// Verde esmeralda para estados completados.
    static let success = Color(red: 0.357, green: 0.769, blue: 0.537)
    /// Salvia claro para estado pendiente sobre fondo oscuro.
    static let pending = Color(red: 0.655, green: 0.749, blue: 0.698)
    /// Coral suave para errores y avisos.
    static let danger = Color(red: 0.878, green: 0.424, blue: 0.353)

    /// Paleta fija para portadas generadas de forma determinista.
    static let coverPalette: [Color] = [
        Color(red: 0.494, green: 0.271, blue: 0.137), // Terracota
        Color(red: 0.149, green: 0.325, blue: 0.369), // Azul pizarra
        Color(red: 0.239, green: 0.388, blue: 0.259), // Musgo cálido
        Color(red: 0.612, green: 0.416, blue: 0.133), // Ocre
        Color(red: 0.431, green: 0.204, blue: 0.204), // Burdeos
        Color(red: 0.200, green: 0.271, blue: 0.369), // Índigo
    ]

    /// Color estable para la portada de un libro a partir de su `id` (sin usar `hashValue`).
    static func coverColor(for id: UUID) -> Color {
        let index = stableIndex(for: id.uuidString, count: coverPalette.count)
        return coverPalette[index]
    }

    /// Color estable para una cadena (p. ej. deseos que aún no tienen libro).
    static func coverColor(for title: String) -> Color {
        let index = stableIndex(for: title, count: coverPalette.count)
        return coverPalette[index]
    }

    /// Hash FNV-1a determinista entre ejecuciones.
    private static func stableIndex(for seed: String, count: Int) -> Int {
        var hash: UInt64 = 14_695_981_039_346_656_037
        for byte in seed.utf8 {
            hash ^= UInt64(byte)
            hash &*= 1_099_511_628_211
        }
        return Int(hash % UInt64(max(count, 1)))
    }

    // MARK: - Espacios y radios

    enum Spacing {
        static let xs: LexiSpacing = 4
        static let sm: LexiSpacing = 8
        static let md: LexiSpacing = 12
        static let lg: LexiSpacing = 16
        static let xl: LexiSpacing = 24
    }

    enum Radius {
        static let small: CGFloat = 8
        static let medium: CGFloat = 14
        static let pill: CGFloat = 999
    }
}

extension Color {
    /// Color principal de acento de Lexi.
    static let bookAccent = LexiTheme.amber
}

/// Estilo del texto secundario sobre tarjetas claras.
struct CaptionStyle: ViewModifier {
    var color: Color = LexiTheme.textSecondaryOnLight

    func body(content: Content) -> some View {
        content
            .font(.caption)
            .foregroundColor(color)
    }
}

/// Estilo del texto secundario sobre tarjetas oscuras (filas, resúmenes).
struct RowCaptionStyle: ViewModifier {
    var color: Color = LexiTheme.textSecondary

    func body(content: Content) -> some View {
        content
            .font(.caption)
            .foregroundColor(color)
    }
}

/// Tarjeta oscura estándar de Lexi.
struct LexiCardModifier: ViewModifier {
    var background: Color = LexiTheme.surface
    var borderColor: Color = LexiTheme.border
    var cornerRadius: CGFloat = LexiTheme.Radius.medium
    var padding: LexiSpacing = LexiTheme.Spacing.md

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(background)
            .cornerRadius(cornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(borderColor, lineWidth: 1)
            )
    }
}

extension View {
    /// Aplica el estilo de texto secundario sobre superficies claras.
    func bookCaption(color: Color = LexiTheme.textSecondaryOnLight) -> some View {
        modifier(CaptionStyle(color: color))
    }

    /// Aplica el estilo de texto secundario sobre superficies oscuras.
    func lexiRowCaption(color: Color = LexiTheme.textSecondary) -> some View {
        modifier(RowCaptionStyle(color: color))
    }

    /// Envuelve la vista en una tarjeta oscura verde musgo con borde sutil.
    func lexiCard(
        background: Color = LexiTheme.surface,
        borderColor: Color = LexiTheme.border,
        cornerRadius: CGFloat = LexiTheme.Radius.medium,
        padding: LexiSpacing = LexiTheme.Spacing.md
    ) -> some View {
        modifier(LexiCardModifier(
            background: background,
            borderColor: borderColor,
            cornerRadius: cornerRadius,
            padding: padding
        ))
    }

    /// Envuelve la vista en una tarjeta clara en crema cálido para controles nativos.
    func lexiLightCard(padding: LexiSpacing = LexiTheme.Spacing.lg) -> some View {
        lexiCard(
            background: LexiTheme.lightSurface,
            borderColor: LexiTheme.lightBorder,
            cornerRadius: LexiTheme.Radius.medium,
            padding: padding
        )
    }

    /// Oculta el fondo nativo de `List` / `Form` solo en plataformas Apple;
    /// en Windows y Linux SwiftOpenUI dibuja ya sobre el fondo del contenedor.
    func lexiScrollBackgroundHidden() -> some View {
#if os(macOS) || os(iOS)
        scrollContentBackground(.hidden)
#else
        self
#endif
    }

    /// Formularios agrupados y con márgenes en Mac. SwiftOpenUI ya los dibuja así,
    /// pero sin desplazamiento: se lo añade un ScrollView para que quepan todas las secciones.
    func bookForm() -> some View {
#if os(macOS)
        formStyle(.grouped)
#elseif os(iOS)
        self
#elseif os(Windows)
        // El ScrollView de Windows separa los elementos del Form y pierde sus márgenes: se los da el VStack.
        ScrollView {
            VStack(alignment: .leading, spacing: 8) { self }
                .padding()
                .frame(maxWidth: .infinity, alignment: .topLeading)
        }
#else
        ScrollView { self }
#endif
    }
}

extension ReadingStatus {
    /// Color de cada estado de lectura sobre tarjetas oscuras.
    var color: Color {
        switch self {
        case .pending: return LexiTheme.pending
        case .reading: return LexiTheme.amber
        case .finished: return LexiTheme.success
        }
    }

    /// Símbolo SF compatible con Apple, Windows y Linux para no depender solo del color.
    var iconName: String {
        switch self {
        case .pending: return "bookmark"
        case .reading: return "clock"
        case .finished: return "checkmark.circle.fill"
        }
    }
}
