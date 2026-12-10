/// El manifiesto del producto: los plugins que lleva, uno por característica elegida.
/// Es el único sitio del código que nombra los plugins. Aquí solo hay tipos: los crea
/// el registro, en el orden que piden sus dependencias. El producto base no lleva ninguno.
///
/// El orden de la lista es el orden en que se ven sus vistas. Añadir una característica
/// a la línea es añadir aquí un bloque `#if`.
enum PluginManifest {
    static var plugins: [any FeaturePlugin.Type] {
        var plugins: [any FeaturePlugin.Type] = []
#if Progreso
        plugins.append(ProgressPlugin.self)
#endif
#if Notas
        plugins.append(NotesPlugin.self)
#endif
#if Categorias
        plugins.append(CategoriesPlugin.self)
#endif
#if Valoraciones
        plugins.append(RatingsPlugin.self)
#endif
#if Estadisticas
        plugins.append(StatisticsPlugin.self)
#endif
#if Favoritos
        plugins.append(FavoritesPlugin.self)
#endif
#if Deseos
        plugins.append(WishlistPlugin.self)
#endif
#if Metas
        plugins.append(GoalsPlugin.self)
#endif
#if Prestamos
        plugins.append(LoansPlugin.self)
#endif
#if Sesiones && Progreso
        plugins.append(SessionsPlugin.self)
#endif
#if Busqueda
        plugins.append(SearchPlugin.self)
#endif
#if Exportar
        plugins.append(ExportPlugin.self)
#endif
#if Importar
        plugins.append(ImportPlugin.self)
#endif
#if Edicion
        plugins.append(EditionPlugin.self)
#endif
#if OpenLibrary && Edicion
        plugins.append(OpenLibraryPlugin.self)
#endif
#if FechasLectura
        plugins.append(ReadingDatesPlugin.self)
#endif
        return plugins
    }
}

// Las restricciones «requiere» del modelo de características, comprobadas al compilar:
// un producto que lleva una característica sin la que necesita no llega a existir.
#if Sesiones && !Progreso
#error("Producto no válido: la característica O5 Sesiones requiere F1 Progreso")
#endif
#if OpenLibrary && !Edicion
#error("Producto no válido: la característica Open Library requiere O9 Datos de edición")
#endif
