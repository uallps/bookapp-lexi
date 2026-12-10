import SwiftUI

// El tema de Lexi: colores, tipografía y piezas de diseño en un solo sitio.
// Para cambiar el aspecto se toca este fichero, no las vistas.

/// Medida para `spacing:` y `padding(_:)`: `CGFloat` en Apple e `Int` en SwiftOpenUI (Windows y Linux).
#if os(macOS) || os(iOS)
typealias LexiSpacing = CGFloat
#else
typealias LexiSpacing = Int
#endif

/// Sistema de diseño de Lexi, sacado del prototipo: verde bosque, crema y ámbar.
enum LexiTheme {
    // MARK: - Paleta

    /// Fondo de las pantallas: verde bosque profundo.
    static let background = Color(red: 0.047, green: 0.125, blue: 0.090)
    /// Tarjetas oscuras (filas de libros, resúmenes).
    static let surface = Color(red: 0.078, green: 0.184, blue: 0.133)
    /// Pistas de progreso y elementos sobre las tarjetas oscuras.
    static let surfaceElevated = Color(red: 0.122, green: 0.263, blue: 0.192)

    /// Tarjetas claras en crema cálido.
    static let lightSurface = Color(red: 0.957, green: 0.945, blue: 0.918)

    /// Acento ámbar de la marca.
    static let amber = Color(red: 0.941, green: 0.659, blue: 0.239)
    /// Texto sobre el ámbar.
    static let onAmber = Color(red: 0.055, green: 0.133, blue: 0.098)

    /// Texto principal sobre fondos oscuros.
    static let textPrimary = Color(red: 0.957, green: 0.945, blue: 0.918)
    /// Texto secundario sobre fondos oscuros.
    static let textSecondary = Color(red: 0.620, green: 0.710, blue: 0.663)
    /// Texto principal sobre tarjetas claras.
    static let textOnLight = Color(red: 0.055, green: 0.133, blue: 0.098)
    /// Texto secundario sobre tarjetas claras.
    static let textSecondaryOnLight = Color(red: 0.275, green: 0.380, blue: 0.329)

    /// Verde de los libros leídos.
    static let success = Color(red: 0.357, green: 0.769, blue: 0.537)
    /// Salvia de los libros pendientes.
    static let pending = Color(red: 0.655, green: 0.749, blue: 0.698)
    /// Coral de los errores.
    static let danger = Color(red: 0.878, green: 0.424, blue: 0.353)

    // MARK: - Paneles con controles

    // Los paneles llevan los controles del sistema (campos, interruptores, botones).
    // En Mac la app va en modo oscuro y los controles se ven bien sobre verde; en Windows
    // y Linux los controles son claros, así que el panel es crema como las tarjetas del prototipo.
#if os(macOS) || os(iOS)
    static let panel = surface
    static let panelText = textPrimary
    static let panelSecondaryText = textSecondary
#else
    static let panel = lightSurface
    static let panelText = textOnLight
    static let panelSecondaryText = textSecondaryOnLight
#endif

    // MARK: - Portadas

    /// Colores de las portadas, como los lomos del prototipo.
    static let coverPalette: [Color] = [
        Color(red: 0.545, green: 0.282, blue: 0.157), // Terracota
        Color(red: 0.149, green: 0.365, blue: 0.431), // Azul petróleo
        Color(red: 0.239, green: 0.459, blue: 0.318), // Musgo
        Color(red: 0.776, green: 0.384, blue: 0.180), // Naranja tostado
        Color(red: 0.471, green: 0.204, blue: 0.204), // Burdeos
        Color(red: 0.200, green: 0.271, blue: 0.420), // Índigo
    ]

    /// Color fijo de la portada de un libro: siempre el mismo para el mismo id.
    static func coverColor(for id: UUID) -> Color {
        coverPalette[stableIndex(for: id.uuidString, count: coverPalette.count)]
    }

    /// Color fijo para un título (algo que aún no es un libro de la biblioteca).
    static func coverColor(for title: String) -> Color {
        coverPalette[stableIndex(for: title, count: coverPalette.count)]
    }

    /// Hash FNV-1a: igual en cada ejecución, a diferencia de `hashValue`.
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
        static let small: CGFloat = 6
        static let medium: CGFloat = 14
        static let pill: CGFloat = 999
    }
}

// MARK: - Tipografía

extension Font {
    /// Título de pantalla, con serifa como en el prototipo.
    static let lexiLargeTitle = Font.system(size: 28, weight: .bold, design: .serif)
    /// Título de una sección o de una tarjeta.
    static let lexiTitle = Font.system(size: 18, weight: .bold, design: .serif)
    /// Cifras destacadas.
    static let lexiNumber = Font.system(size: 24, weight: .bold, design: .serif)
}

extension Color {
    /// Color de acento de la app.
    static let bookAccent = LexiTheme.amber
}

// MARK: - Estilos de texto y tarjetas

/// Estilo del texto secundario dentro de un panel.
struct CaptionStyle: ViewModifier {
    var color: Color = LexiTheme.panelSecondaryText

    func body(content: Content) -> some View {
        content
            .font(.caption)
            .foregroundColor(color)
    }
}

extension View {
    /// Texto secundario dentro de un panel: `Text("…").bookCaption()`,
    /// o con otro color: `.bookCaption(color: LexiTheme.danger)`.
    func bookCaption(color: Color = LexiTheme.panelSecondaryText) -> some View {
        modifier(CaptionStyle(color: color))
    }

    /// Texto secundario sobre las tarjetas oscuras (filas de libros).
    func lexiRowCaption(color: Color = LexiTheme.textSecondary) -> some View {
        modifier(CaptionStyle(color: color))
    }

    /// Etiqueta pequeña en mayúsculas y ámbar, como «LEYENDO AHORA» en el prototipo.
    func lexiOverline() -> some View {
        font(.caption2)
            .fontWeight(.bold)
            .foregroundColor(LexiTheme.amber)
    }

    /// Tarjeta: ocupa el ancho, con márgenes y un fondo redondeado.
    /// Se dibuja con un fondo de forma rellena, el único que Windows pasa a lo que hay dentro;
    /// allí las esquinas salen rectas.
    func lexiCard(_ color: Color = LexiTheme.surface, padding: LexiSpacing = LexiTheme.Spacing.lg) -> some View {
        fillsWidthOnLinux()
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: LexiTheme.Radius.medium).fill(color))
    }

    /// En GTK el fondo de una tarjeta mide lo que su contenido aunque el marco sea más ancho:
    /// un Spacer al lado lo estira hasta el borde. En Windows un Spacer descoloca el panel.
    @ViewBuilder
    private func fillsWidthOnLinux() -> some View {
#if os(Linux)
        HStack(spacing: 0) {
            self
            Spacer(minLength: 0)
        }
#else
        self
#endif
    }

    /// Panel para controles del sistema (ver `LexiTheme.panel`).
    func lexiPanel() -> some View {
        lexiCard(LexiTheme.panel)
    }

    /// Aspecto de toda la app: en Mac, modo oscuro y acento ámbar, para que los controles
    /// del sistema combinen con el verde. SwiftOpenUI no tiene modo oscuro: allí no cambia nada.
    func lexiAppearance() -> some View {
#if os(macOS) || os(iOS)
        preferredColorScheme(.dark)
            .tint(LexiTheme.amber)
#else
        self
#endif
    }

    /// Botón principal: ámbar en Mac. En Windows y Linux, SwiftOpenUI solo lo rellena de azul,
    /// que no es de la paleta, así que allí lleva el borde de un botón normal.
    func lexiPrimaryButton() -> some View {
#if os(macOS) || os(iOS)
        buttonStyle(.borderedProminent)
            .tint(LexiTheme.amber)
            .foregroundColor(LexiTheme.onAmber)
#else
        buttonStyle(.bordered)
#endif
    }
}

// MARK: - Piezas de pantalla

/// Pantalla de Lexi: fondo verde, título con serifa y el contenido en columna con desplazamiento.
struct LexiScreen<Content: View>: View {
    let title: String
    var subtitle: String? = nil
    /// Si la pantalla va sin barra de navegación encima (Ajustes y las pantallas de los plugins): en Windows ocupa más alto.
    var withoutNavigationBar = false
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: LexiTheme.Spacing.lg) {
                VStack(alignment: .leading, spacing: LexiTheme.Spacing.xs) {
                    if let subtitle {
                        Text(subtitle)
                            .font(.subheadline)
                            .foregroundColor(LexiTheme.textSecondary)
                    }
                    Text(title)
                        .font(.lexiLargeTitle)
                        .foregroundColor(LexiTheme.textPrimary)
                }
                content
            }
            .padding(LexiTheme.Spacing.xl)
            .frame(maxWidth: .infinity, alignment: .topLeading)
            .fillsScrollViewOnWindows(withoutNavigationBar: withoutNavigationBar)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(LexiTheme.background)
    }
}

private extension View {
    /// En Windows, la zona de un ScrollView que no cubre el contenido se pinta de blanco: una pantalla
    /// corta (la lista con pocos libros) mide al menos lo que se ve en la ventana de 900x700
    /// (661 puntos de alto, 629 bajo la barra de navegación).
    func fillsScrollViewOnWindows(withoutNavigationBar: Bool) -> some View {
#if os(Windows)
        frame(minHeight: withoutNavigationBar ? 661 : 629, alignment: .topLeading)
#else
        self
#endif
    }
}

/// Sección con título y su contenido en un panel. Sustituye a `Section` de los formularios
/// para que el aspecto sea el mismo en Mac, Windows y Linux.
struct LexiSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    init(_ title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: LexiTheme.Spacing.sm) {
            Text(title)
                .font(.lexiTitle)
                .foregroundColor(LexiTheme.textPrimary)
            VStack(alignment: .leading, spacing: LexiTheme.Spacing.md) {
                content
            }
            .foregroundColor(LexiTheme.panelText)
            // Sin esto, en Windows los botones de un panel claro se ven como texto suelto.
            .buttonStyle(.bordered)
            .lexiPanel()
        }
        // En GTK, sin esto la sección mide lo que su contenido y el panel no llega al borde.
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Barra de progreso ámbar sobre una pista, de ancho fijo para no depender de GeometryReader.
struct LexiProgressBar: View {
    /// Entre 0 y 1.
    let fraction: Double
    var width: CGFloat = 240
    var track: Color = LexiTheme.surfaceElevated

    var body: some View {
        let clamped = min(max(fraction, 0), 1)
        let filled = width * CGFloat(clamped)
        HStack(spacing: 0) {
            if filled > 0 {
                RoundedRectangle(cornerRadius: 3)
                    .fill(LexiTheme.amber)
                    .frame(width: filled, height: 6)
            }
            if width - filled > 0 {
                RoundedRectangle(cornerRadius: 3)
                    .fill(track)
                    .frame(width: width - filled, height: 6)
            }
        }
        .frame(width: width, height: 6, alignment: .leading)
    }
}

extension ReadingStatus {
    /// Color de cada estado de lectura.
    var color: Color {
        switch self {
        case .pending: return LexiTheme.pending
        case .reading: return LexiTheme.amber
        case .finished: return LexiTheme.success
        }
    }

    /// Símbolo de cada estado, para no depender solo del color. Existe en los tres sistemas.
    var iconName: String {
        switch self {
        case .pending: return "bookmark"
        case .reading: return "clock"
        case .finished: return "checkmark.circle.fill"
        }
    }
}
