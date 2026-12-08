import SwiftUI

/// Los plugins de la app. Se crean y se registran una sola vez, al arrancar, y llegan
/// a las vistas por el entorno. Cada característica añade aquí, dentro de su `#if`:
/// una propiedad, su `register(...)` y su `.environment(...)`.
final class AppPlugins {
#if Progreso
    let progress = ProgressPlugin()
#endif
#if Favoritos
    let favorites = FavoritesPlugin()
#endif
#if Sesiones && Progreso
    /// O5 depende de F1: se crea con el plugin de progreso (por eso es `lazy`).
    lazy var sessions = SessionsPlugin(progress: progress)
#endif
#if Metas
    let goals = GoalsPlugin()
#endif
#if Deseos
    let wishlist = WishlistPlugin()
#endif
#if FechasLectura
    let readingDates = ReadingDatesPlugin()
#endif

    init() {
#if Progreso
        PluginRegistry.shared.register(progress)
#endif
#if Favoritos
        PluginRegistry.shared.register(favorites)
#endif
#if Sesiones && Progreso
        PluginRegistry.shared.register(sessions)
#endif
#if Metas
        PluginRegistry.shared.register(goals)
#endif
#if FechasLectura
        PluginRegistry.shared.register(readingDates)
#endif
    }
}

extension View {
    /// Pone cada plugin compilado en el entorno, para que las vistas lo lean con `@Environment`.
    func withPlugins(_ plugins: AppPlugins) -> some View {
        self
#if Progreso
            .environment(plugins.progress)
#endif
#if Favoritos
            .environment(plugins.favorites)
#endif
#if Sesiones && Progreso
            .environment(plugins.sessions)
#endif
#if Metas
            .environment(plugins.goals)
#endif
#if Deseos
            .environment(plugins.wishlist)
#endif
#if FechasLectura
            .environment(plugins.readingDates)
#endif
    }
}
