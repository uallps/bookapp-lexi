import SwiftUI

/// Plugin de vista con una pantalla propia, que se abre desde el menú principal de la app.
protocol ScreenPlugin: ViewPlugin {
    associatedtype ScreenContent: View

    var screenTitle: String { get }
    /// Nombre del icono en SF Symbols.
    var screenIcon: String { get }
    @ViewBuilder func screenView(for library: BookLibrary) -> ScreenContent
}
