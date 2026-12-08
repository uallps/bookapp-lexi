# BookApp 2026

Ejemplo del profesor de la asignatura Líneas de Productos Software (UAL), curso 2026-27.
Cada sesión tiene una etiqueta con el estado del código al terminarla (`sesion-3`, `sesion-4`, ...):

```sh
git clone https://github.com/uallps/BookApp-2026.git
cd BookApp-2026
git checkout sesion-3
```

El mismo código de la carpeta `BookApp/` funciona en los tres sistemas:

| Sistema | Cómo se ejecuta | Interfaz |
|---|---|---|
| macOS | Abrir `BookApp.xcodeproj` en Xcode y pulsar ▶ | SwiftUI de Apple |
| Linux | `swift run BookApp` (necesita `libgtk-4-dev` y `libfontconfig-dev`) | [SwiftOpenUI](https://github.com/uallps/SwiftOpenUI) con GTK 4 |
| Windows | `swift run BookApp` | SwiftOpenUI con Win32 |

En Linux y Windows, `Package.swift` añade un módulo llamado `SwiftUI` (carpeta `Compat/`)
que reexporta SwiftOpenUI, así que `import SwiftUI` funciona sin cambiar el código.

## Productos (desde la sesión 4)

| Producto | Xcode (Mac) | Linux y Windows |
|---|---|---|
| Base | scheme `BookApp` | `swift run BookApp` |
| Con progreso (F1) | scheme `BookApp Progreso` (target con `Progreso` en *Active Compilation Conditions*) | `swift run --traits Progreso BookApp` |
| Con notas y citas (F2) | scheme `BookApp Notas` | `swift run --traits Notas BookApp` |
| Con categorías (F3) | scheme `BookApp Categorias` | `swift run --traits Categorias BookApp` |
| Con valoraciones y reseñas (F4) | scheme `BookApp Valoraciones` | `swift run --traits Valoraciones BookApp` |
| Con estadísticas (F5) | scheme `BookApp Estadisticas` | `swift run --traits Estadisticas BookApp` |
| Común (F1–F5) | scheme `BookApp Comun` | `swift run --traits Comun BookApp` |
| Lista de deseos (O2) | scheme `BookApp Deseos` (target con `Deseos` en *Active Compilation Conditions*) | `swift run --traits Deseos BookApp` |
| Metas de lectura (O3) | scheme `BookApp Metas` (target con `Metas` en *Active Compilation Conditions*) | `swift run --traits Metas BookApp` |
| Con préstamos (O4) | scheme `BookApp Prestamos` | `swift run --traits Prestamos BookApp` |
| Con búsqueda y ordenación (O6) | scheme `BookApp Busqueda` | `swift run --traits Busqueda BookApp` |
| Con exportar (O7) | scheme `BookApp Exportar` | `swift run --traits Exportar BookApp` |
| Con importar (O8) | scheme `BookApp Importar` | `swift run --traits Importar BookApp` |
| Con datos de edición (O9) | scheme `BookApp Edicion` | `swift run --traits Edicion BookApp` |
| Con fechas de lectura (O10) | scheme `BookApp FechasLectura` | `swift run --traits FechasLectura BookApp` |
| Con favoritos (O1) | scheme `BookApp Favoritos` | `swift run --traits Favoritos BookApp` |
| Con sesiones de lectura (O5, requiere F1) | scheme `BookApp Sesiones` (`Sesiones Progreso`) | `swift run --traits Sesiones BookApp` |
| Completa (todas) | scheme `BookApp Completa` | `swift run --traits Completa BookApp` |

El producto base no incluye esas características. Para ejecutarlas se elige el producto correspondiente en Xcode o se activa su trait al ejecutar Swift; cada trait puede combinarse con otros cuando el producto lo necesite.

O3 cuenta todos los libros con estado «Leído» para el año de la meta. De momento no usa las fechas de O10, así que no limita el recuento a los terminados durante ese año.

## Almacenamiento (desde la sesión 7)

Los libros se guardan detrás del protocolo `BookStorageProvider`, con dos alternativas (solo una activa):

| Alternativa | Dónde | Cómo se elige |
|---|---|---|
| JSON | `books.json` en la carpeta Documentos | Por defecto, en los tres sistemas |
| SwiftData | `BookApp.store` en Application Support | Ajustes → Almacenamiento (solo macOS e iOS) |

SwiftData solo existe en los sistemas de Apple: su código está dentro de `#if canImport(SwiftData)`,
así que en Linux y Windows no se compila y la app guarda siempre en JSON.

## Plugins

F1 (Progreso) es un plugin (`ProgressPlugin`) con sus propios datos y su propio fichero (`progress.json`).
La app lo registra al arrancar en `PluginRegistry`; al borrar un libro, el registro avisa a los
plugins de datos (`DataPlugin`) para que borren también lo suyo.

F2 (Notas y citas), F3 (Categorías) y F4 (Valoraciones y reseñas) siguen el mismo patrón y guardan en
`notes.json`, `categories.json` y `ratings.json`. F5 (Estadísticas) no es un plugin de datos: cuenta los
libros del Core por estado, sin guardar nada ni depender de F1.
