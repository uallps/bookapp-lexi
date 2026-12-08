/// Los plugins de cada producto. Es el único sitio, fuera de su propia carpeta, que nombra cada plugin:
/// un producto registra los de sus características y el producto base, ninguno.
enum AppPlugins {
    /// Crea y registra los plugins. El orden de registro es el orden en que se ven.
    static func register(in registry: PluginRegistry, config: AppConfig) {
#if Progreso
        let progress = ProgressPlugin(config: config)
        registry.register(progress)
#endif
#if Notas
        registry.register(NotesPlugin(config: config))
#endif
#if Categorias
        registry.register(CategoriesPlugin(config: config))
#endif
#if Valoraciones
        registry.register(RatingsPlugin(config: config))
#endif
#if Estadisticas
        registry.register(StatisticsPlugin(config: config))
#endif
#if Favoritos
        registry.register(FavoritesPlugin(config: config))
#endif
#if Deseos
        registry.register(WishlistPlugin(config: config))
#endif
#if Metas
        registry.register(GoalsPlugin(config: config))
#endif
#if Prestamos
        registry.register(LoansPlugin(config: config))
#endif
#if Sesiones && Progreso
        // O5 depende de F1: cada sesión hace avanzar su progreso.
        registry.register(SessionsPlugin(config: config, progress: progress))
#endif
#if Busqueda
        registry.register(SearchPlugin(config: config))
#endif
#if Exportar
        registry.register(ExportPlugin(config: config))
#endif
#if Importar
        registry.register(ImportPlugin(config: config))
#endif
#if Edicion
        registry.register(EditionPlugin(config: config))
#endif
#if FechasLectura
        registry.register(ReadingDatesPlugin(config: config))
#endif
    }
}
