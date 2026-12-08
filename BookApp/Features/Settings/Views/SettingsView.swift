import SwiftUI

/// Pantalla de Ajustes: activa o desactiva las características en ejecución.
struct SettingsView: View {
    @Environment(AppConfig.self) private var config
#if Categorias
    @Environment(CategoriesPlugin.self) private var categories
#endif
#if Metas
    @Environment(GoalsPlugin.self) private var goals
#endif

    var body: some View {
        @Bindable var config = config
        Form {
            Section(header: Text("Características")) {
#if Progreso
                Toggle("F1: Mostrar progreso de lectura", isOn: $config.enableProgress)
#endif
#if Notas
                Toggle("F2: Notas y citas", isOn: $config.enableNotes)
#endif
#if Categorias
                Toggle("F3: Categorías", isOn: $config.enableCategories)
#endif
#if Valoraciones
                Toggle("F4: Valoraciones", isOn: $config.enableRatings)
#endif
#if Estadisticas
                Toggle("F5: Estadísticas", isOn: $config.enableStatistics)
#endif
#if Favoritos
                Toggle("O1: Favoritos", isOn: $config.enableFavorites)
#endif
#if Deseos
                Toggle("O2: Mostrar lista de deseos", isOn: $config.enableWishlist)
#endif
#if Metas
                Toggle("O3: Mostrar meta de lectura", isOn: $config.enableGoals)
#endif
#if Prestamos
                Toggle("O4: Préstamos", isOn: $config.enableLoans)
#endif
#if Sesiones && Progreso
                // Requiere F1: sin el progreso activado, las sesiones no se muestran.
                Toggle("O5: Sesiones de lectura", isOn: $config.enableSessions)
#endif
#if Busqueda
                Toggle("O6: Búsqueda y ordenación", isOn: $config.enableBusqueda)
#endif
#if Exportar
                Toggle("O7: Exportar biblioteca", isOn: $config.enableExport)
#endif
#if Importar
                Toggle("O8: Importar biblioteca", isOn: $config.enableImport)
#endif
#if Edicion
                Toggle("O9: Datos de edición", isOn: $config.enableEdition)
#endif
#if FechasLectura
                Toggle("O10: Mostrar fechas de lectura", isOn: $config.enableReadingDates)
#endif
#if !(Progreso || Notas || Categorias || Valoraciones || Estadisticas || Favoritos || Deseos || Metas || Prestamos || Busqueda || Exportar || Importar || Edicion || FechasLectura)
                Text("Este producto no incluye características opcionales")
                    .bookCaption()
#endif
            }
#if Categorias
            if config.enableCategories {
                CategorySettingsSection(plugin: categories)
                    .inlinedOnWindows()
            }
#endif
#if Metas
            if config.enableGoals {
                GoalSettingsSection(plugin: goals)
                    .inlinedOnWindows()
            }
#endif
#if canImport(SwiftData)
            // Solo en Apple hay dónde elegir; en Linux y Windows los libros van siempre en JSON.
            Section(header: Text("Almacenamiento")) {
                Picker("Guardar los libros en", selection: $config.storageType) {
                    ForEach(StorageType.allCases) { type in
                        Text(type.rawValue).tag(type)
                    }
                }
            }
#endif
        }
        .bookForm()
        .navigationTitle("Ajustes")
        .fillsScreenOnWindows()
    }
}
