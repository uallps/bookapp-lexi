import SwiftUI

/// Plugin que aporta vistas en puntos fijos de la app: la fila de un libro, su detalle
/// y la pantalla de Ajustes. El núcleo las muestra sin saber de quién son.
protocol ViewPlugin: FeaturePlugin {
    /// Cada plugin elige el tipo de sus vistas (en un protocolo no vale `some View`).
    associatedtype RowContent: View
    associatedtype DetailContent: View
    associatedtype SettingsContent: View
    associatedtype SettingsSectionContent: View

    /// Si sus vistas se muestran ahora. Su interruptor de Ajustes se ve siempre.
    var isEnabled: Bool { get }

    /// Lo que añade a la fila de un libro; `nil` si no tiene nada que mostrar de ese libro.
    func bookRowView(for book: Book) -> RowContent?
    /// Lo que añade al detalle de un libro.
    func bookDetailView(for book: Book) -> DetailContent?
    /// Su interruptor, en la lista de características de Ajustes.
    @ViewBuilder func settingsView() -> SettingsContent
    /// Una sección propia en Ajustes, además del interruptor.
    func settingsSection() -> SettingsSectionContent?
}

/// Por defecto, un plugin de vista solo tiene su interruptor: cada uno escribe los puntos que usa.
extension ViewPlugin {
    func bookRowView(for book: Book) -> EmptyView? { nil }
    func bookDetailView(for book: Book) -> EmptyView? { nil }
    func settingsSection() -> EmptyView? { nil }
}
