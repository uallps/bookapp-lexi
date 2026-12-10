# Lexi

Biblioteca personal con seguimiento de lectura, hecha como **línea de productos**: un mismo código da una app básica, una con las características comunes o una con todo.

Proyecto del equipo **Beans&Toast** para Líneas de Productos Software (Universidad de Almería, curso 2026-27). Parte de [BookApp-2026](https://github.com/uallps/BookApp-2026), el ejemplo de la asignatura; por eso el código y los paquetes se llaman `BookApp`.

[![CI](https://github.com/uallps/bookapp-lexi/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/uallps/bookapp-lexi/actions/workflows/ci.yml)
[![Productos](https://github.com/uallps/bookapp-lexi/actions/workflows/productos.yml/badge.svg?branch=main)](https://github.com/uallps/bookapp-lexi/actions/workflows/productos.yml)

## Descargar

Los paquetes de cada versión están en [Releases](https://github.com/uallps/bookapp-lexi/releases). Se llaman `BookApp-<producto>-<sistema>`.

| Sistema | Cómo se abre |
|---|---|
| macOS 26 | Descomprimir y abrir la `.app`. No está firmada con cuenta de desarrollador: la primera vez, *Ajustes del Sistema → Privacidad y seguridad → Abrir igualmente*. |
| Windows | Descomprimir la carpeta entera y abrir `BookApp.exe`. Si SmartScreen avisa, *Más información → Ejecutar de todas formas*. |
| Linux | `sudo apt install libgtk-4-1`, `tar xzf BookApp-Completa-Linux.tar.gz` y `./BookApp`. |

Las características empiezan apagadas: se encienden en **Ajustes**.

## Productos y características

| Característica | Trait | Base | Comun | Completa | Responsable |
|---|---|:-:|:-:|:-:|---|
| Biblioteca (Core): alta, edición, estado y borrado | siempre | ✓ | ✓ | ✓ | Equipo |
| F1 Progreso de lectura | `Progreso` | | ✓ | ✓ | Víctor Ruz |
| F2 Notas y citas | `Notas` | | ✓ | ✓ | Jorge Ramírez |
| F3 Categorías y filtro | `Categorias` | | ✓ | ✓ | Cristóbal Cano |
| F4 Valoraciones y reseñas | `Valoraciones` | | ✓ | ✓ | Javier Saiz |
| F5 Estadísticas por estado | `Estadisticas` | | ✓ | ✓ | Víctor Aguilar |
| O1 Favoritos | `Favoritos` | | | ✓ | Víctor Ruz |
| O2 Lista de deseos | `Deseos` | | | ✓ | Víctor Aguilar |
| O3 Metas de lectura | `Metas` | | | ✓ | Víctor Aguilar |
| O4 Préstamos | `Prestamos` | | | ✓ | Cristóbal Cano |
| O5 Sesiones de lectura y racha | `Sesiones` | | | ✓ | Víctor Ruz |
| O6 Búsqueda y ordenación | `Busqueda` | | | ✓ | Javier Saiz |
| O7 Exportar a CSV | `Exportar` | | | ✓ | Jorge Ramírez |
| O8 Importar desde CSV | `Importar` | | | ✓ | Jorge Ramírez |
| O9 Datos de edición (ISBN, editorial y año) | `Edicion` | | | ✓ | Javier Saiz |
| O10 Fechas de lectura | `FechasLectura` | | | ✓ | Cristóbal Cano |
| S11 Open Library: completar los datos por ISBN | `OpenLibrary` | | | ✓ | Víctor Ruz |

Base, Comun y Completa son los productos que se publican. Además, cada característica tiene su propio trait y su target de Xcode, para probarla sola.

![Modelo de características](docs/caracteristicas.png)

- **Todas son opcionales.** El producto Base es solo el Core.
- **O5 requiere F1:** cada sesión hace avanzar el progreso del libro, así que sin F1 no tendría qué actualizar. El trait `Sesiones` activa `Progreso`, y con el progreso apagado en Ajustes tampoco se ven las sesiones.
- **S11 requiere O9:** el ISBN que consulta, la editorial y el año que rellena son de O9. El trait `OpenLibrary` activa `Edicion`. Si el producto lleva F1, también rellena el total de páginas, pero F1 no es obligatoria.
- **F5 no requiere F1:** cuenta los libros por estado, que es un dato del Core.
- **O3 no requiere O10:** cuenta todos los libros en estado «Leído», sin mirar en qué año se terminaron.
- **Persistencia es un grupo alternativo:** los libros se guardan en JSON o en SwiftData, nunca en los dos.

Las restricciones «requiere» se comprueban **al configurar** (el trait activa el que requiere), **al compilar** (un `#error` en `PluginManifest.swift` si en Xcode se elige una sin la otra) y **al arrancar** (el plugin la declara en `requires` y el registro no carga un producto incompleto).

La variabilidad se decide en dos momentos: **al compilar**, con un trait de `Package.swift` o un target de Xcode (`#if Progreso`), y **al ejecutar**, con los interruptores de Ajustes. Cada plugin tiene el suyo, con su propia clave (`settingKey`); `AppConfig` los guarda sin saber de quién son.

## Diseño

La interfaz sigue el prototipo de la actividad 1: fondo verde oscuro, títulos con serifa, ámbar para lo importante y tarjetas claras para los datos. Todo sale de `Application/Theme.swift`; las vistas no escriben colores ni medidas sueltas.

| Pieza | Qué es |
|---|---|
| `LexiTheme` | Colores (fondo, superficies, ámbar, estados), espaciados, radios y la portada de color de cada libro |
| `LexiScreen` | Pantalla con antetítulo y título grande: Tu estantería, Ficha del libro, Tu lista de deseos, Tus ajustes |
| `LexiSection` | Título de sección y panel con sus controles; sustituye a las secciones de formulario |
| `lexiCard`, `LexiProgressBar`, `StatusBadgeView`, `BookCoverView` | Tarjeta, barra de progreso, etiqueta de estado y portada |

En Mac la app va en modo oscuro con acento ámbar. SwiftOpenUI no tiene modo oscuro en Windows ni en Linux: allí los controles del sistema son claros, así que van sobre paneles crema para que se lean bien. Cada vista tiene su `#Preview` en Xcode, con datos de ejemplo (`PreviewSupport.swift`) que no tocan los de la app.

Antes y después, con la lista y el detalle de Completa:

| Mac | Windows | Linux |
|---|---|---|
| ![Mac](docs/rediseno/antes-despues-mac.png) | ![Windows](docs/rediseno/antes-despues-windows.png) | ![Linux](docs/rediseno/antes-despues-linux.png) |

## Compilar y ejecutar

El mismo código de `BookApp/` funciona en los tres sistemas. En Mac usa el SwiftUI de Apple. En Linux y Windows, `Package.swift` añade un módulo `SwiftUI` (carpeta `Compat/`) que reexporta [SwiftOpenUI](https://github.com/uallps/SwiftOpenUI), con GTK 4 o Win32.

**macOS:** abrir `BookApp.xcodeproj`, elegir el scheme (`BookApp`, `BookApp Comun`, `BookApp Completa`…) y pulsar ▶.

**Linux** (necesita `libgtk-4-dev` y `libfontconfig-dev`) **y Windows:**

```sh
swift run BookApp                      # Base
swift run --traits Comun BookApp       # F1 a F5
swift run --traits Completa BookApp    # todo
swift run --traits Favoritos,Notas BookApp   # una combinación propia
```

## Pruebas

```sh
swift test                      # producto Base
swift test --traits Completa    # todas
```

`PluginManifestTests` prueba el registro (manifiesto vacío, orden de creación, requerido que falta, círculo) y el manifiesto del producto con el que se ejecuta: en Base, Comun y Completa.

En Xcode, `Cmd+U` con el scheme `BookApp` ejecuta las del producto Base. Las pruebas de cada característica van dentro de su `#if`, usan dobles (`TestDoubles.swift`) y no tocan los datos del usuario. Cada plugin de datos tiene una prueba de integración: al borrar un libro en el ViewModel, el plugin borra lo suyo.

Las pruebas de interfaz (`.github/scripts`) buscan cada control por su nombre o por la sección en la que está, con la accesibilidad del sistema (AT-SPI en Linux, la de macOS en Mac y las ventanas de Win32 en Windows): no dependen de posiciones en pantalla y comprueban en los ficheros que cada cambio se guarda.

## Arquitectura

```
BookApp/
  Application/      arranque, AppConfig, manifiesto de plugins y tema
  Core/             modelo, ViewModel y vistas de la biblioteca (MVVM)
  Features/         una carpeta por característica, con su plugin
  Infrastructure/   almacenamiento y sistema de plugins
Tests/BookAppTests/ pruebas
docs/               diagramas (PlantUML) y capturas
```

### Plugins

![Diagrama de clases de los plugins](docs/plugins.png)

Cada característica es un plugin. El Core pide al `PluginRegistry` lo que hay que mostrar y no nombra ninguno.

**Manifiesto.** `Application/PluginManifest.swift` es el único fichero que nombra los plugins: una lista de *tipos*, con un `#if` por característica. Al arrancar, la app le pasa el manifiesto al registro (`PluginRegistry.shared.load`), que:

1. Comprueba que cada plugin tiene los que declara en `requires`. Si falta uno, el producto no es válido y no arranca (`PluginError.missingRequirement`).
2. Ordena los plugins: cada uno va detrás de los que requiere; los demás, en el orden del manifiesto. Si se requieren en círculo, tampoco arranca.
3. Crea cada plugin con `init(context:)`. El `PluginContext` lleva la configuración y da acceso a los plugins ya creados: así O5 recibe el de F1 y Open Library el de O9 sin pasar por el Core.

| Protocolo | Qué permite |
|---|---|
| `ViewPlugin` | Aportar vistas a la fila, al detalle y a Ajustes |
| `LibraryPlugin` | Además, añadir una fila encima de los libros y filtrarlos u ordenarlos |
| `ScreenPlugin` | Además, añadir una pantalla al menú |
| `DataPlugin` | Enterarse de que se borra un libro, para borrar sus datos |
| `StatusPlugin` | Enterarse de que un libro cambia de estado |

Al apagar un plugin desaparecen sus vistas, pero sus datos y su interruptor se conservan. Arriba, con F1 y F4 encendidas; abajo, con F4 apagada:

![Fila, detalle y Ajustes con dos plugins activos y con uno apagado](docs/plugins-capturas.png)

**Para añadir una característica:**

1. Su carpeta en `Features/`, con todo el código dentro de su `#if`, y un plugin que cumpla los protocolos que necesite.
2. Su interruptor, con una clave propia (`static let settingKey`), y una línea en `PluginManifest`. Si requiere otra, su `requires` y un `#error`.
3. Su trait en `Package.swift` (con `enabledTraits` si requiere otra) y su target en Xcode, y añadirla a Completa.
4. Sus pruebas. Si guarda datos, también la de borrar un libro.

**La prueba del algodón:** el nombre de una característica (su plugin o su trait) solo aparece en su carpeta y en `PluginManifest.swift`, además de en `Package.swift`, el proyecto de Xcode y sus pruebas. Por ejemplo:

```sh
grep -rl FavoritesPlugin BookApp
# BookApp/Application/PluginManifest.swift
# BookApp/Features/Favorites/FavoritesPlugin.swift
# BookApp/Features/Favorites/Views/BookFavoriteSection.swift
# BookApp/Features/Favorites/Views/FavoritesFilterRow.swift
```

Las únicas excepciones son las que pide el modelo: O5 nombra a F1 y S11 a O9, porque las requieren, y S11 usa F1 (solo si el producto la lleva) para rellenar el total de páginas.

### Una característica con red: Open Library

S11 rellena la editorial, el año y el total de páginas de un libro a partir de su ISBN, con la API pública de [Open Library](https://openlibrary.org/dev/docs/api/books) (sin clave): `GET https://openlibrary.org/isbn/<isbn>.json`.

- **Petición:** `URLSession` con `async/await` (en Linux y Windows, `FoundationNetworking`). Se comprueba el código de estado: 200 es el libro, 404 es «no lo conoce» y cualquier otro, un error.
- **Respuesta:** `OpenLibraryBook` es `Decodable`; `CodingKeys` traduce `number_of_pages` y `publish_date` a nuestros nombres, y el año se saca de fechas en formatos distintos.
- **La red detrás de un protocolo:** el plugin solo conoce `BookLookupService`. La app usa `OpenLibraryService`; las pruebas, un doble que no sale a internet.
- **Sin red, la app funciona:** si la petición falla, se avisa en la sección y los datos se pueden escribir a mano. Nunca se sobrescribe lo que ya ha escrito el usuario.
- **Permiso de red:** en Xcode, solo los targets que la llevan (`BookApp OpenLibrary` y `BookApp Completa`) tienen *Outgoing Connections* en el sandbox.
- **Sin tocar el resto:** la característica está entera en `Features/OpenLibrary/`; fuera de ella solo aparece en `PluginManifest.swift`, `Package.swift`, el proyecto de Xcode y sus pruebas.

### Almacenamiento

| Alternativa | Dónde | Cómo se elige |
|---|---|---|
| JSON | `books.json` en la carpeta Documentos | Por defecto, en los tres sistemas |
| SwiftData | `BookApp.store` en Application Support | Ajustes → Almacenamiento (solo macOS e iOS) |

Las dos cumplen `BookStorageProvider`, que es lo único que conoce el ViewModel. Cada plugin guarda sus datos en su propio fichero JSON, unidos al libro por su `id`.

## Integración continua

| Workflow | Cuándo | Qué hace |
|---|---|---|
| `ci.yml` | En cada push a una rama | Compila todas las variantes, comprueba que un producto no válido no compila, usa la app en los tres sistemas y guarda capturas (también `docs/plugins-capturas.png`) |
| `productos.yml` | En `main`, en cada pull request y en cada etiqueta `v*` | Prueba y empaqueta Base, Comun y Completa en los tres sistemas |
| `diagramas.yml` | Al cambiar un `.puml` de `docs/`, o a mano | Dibuja con PlantUML los diagramas de `docs/` y los deja como artefacto |

- **Pull request:** un comentario con los paquetes, para probar el cambio sin compilar.
- **Versión:** `git tag v1.1.0` y `git push origin v1.1.0` publican la release. Si falla un producto, no se publica.
- **Discord:** avisa en el canal del equipo del resultado de cada push a `main` y de cada versión. La dirección del webhook está en el secreto `DISCORD_WEBHOOK`; sin él, no envía nada.

| Todo en verde | Algún producto falla | Versión nueva |
|---|---|---|
| ![Aviso en verde](docs/discord/aviso-verde.png) | ![Aviso en rojo](docs/discord/aviso-rojo.png) | ![Aviso de la versión v1.0.0](docs/discord/aviso-version.png) |

El aviso rojo se provocó con un error a propósito en O1 Favoritos, en una rama de prueba: fallan los productos Completa y los demás siguen en verde ([ejecución](https://github.com/uallps/bookapp-lexi/actions/runs/48172372501)).
