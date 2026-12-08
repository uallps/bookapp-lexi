import SwiftUI

/// Los plugins de la app. Se crean y se registran una sola vez, al arrancar, y llegan
/// a las vistas por el entorno. Cada característica añade aquí, dentro de su `#if`:
/// una propiedad, su `register(...)` y su `.environment(...)`.
final class AppPlugins {
#if Progreso
    let progress = ProgressPlugin()
#endif
#if Notas
    let notes = NotesPlugin()
#endif
#if Categorias
    let categories = CategoriesPlugin()
#endif
#if Valoraciones
    let ratings = RatingsPlugin()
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
#if Prestamos
    let loans = LoansPlugin()
#endif
#if Edicion
    let edition = EditionPlugin()
#endif

    init() {
#if Progreso
        PluginRegistry.shared.register(progress)
#endif
#if Notas
        PluginRegistry.shared.register(notes)
#endif
#if Categorias
        PluginRegistry.shared.register(categories)
#endif
#if Valoraciones
        PluginRegistry.shared.register(ratings)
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
#if Prestamos
        PluginRegistry.shared.register(loans)
#endif
#if Edicion
        PluginRegistry.shared.register(edition)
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
#if Notas
            .environment(plugins.notes)
#endif
#if Categorias
            .environment(plugins.categories)
#endif
#if Valoraciones
            .environment(plugins.ratings)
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
#if Prestamos
            .environment(plugins.loans)
#endif
#if Edicion
            .environment(plugins.edition)
#endif
    }
}
