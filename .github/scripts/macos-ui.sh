#!/bin/bash
# Arranca en Mac el producto Completa, usa sus características y guarda capturas en shots/.
# Los controles se buscan por su nombre con la accesibilidad del sistema (macos-ax.applescript),
# no por posición. Se firma en local (sin cuenta de Apple).
set -eu
mkdir -p shots
xcodebuild -project BookApp.xcodeproj -scheme "BookApp Completa" -destination 'platform=macOS' \
  -derivedDataPath .build/xcode build CODE_SIGN_STYLE=Manual CODE_SIGN_IDENTITY=- DEVELOPMENT_TEAM= -quiet
BIN=".build/xcode/Build/Products/Debug/BookApp Completa.app/Contents/MacOS/BookApp Completa"
PROC="BookApp Completa"
AX="$(dirname "$0")/macos-ax.applescript"

# Arranca la app con las características indicadas activadas y coloca la ventana.
# Los ajustes se pasan como argumentos: UserDefaults los lee y no se guarda nada.
start() {
  FLAGS=()
  for flag in "$@"; do FLAGS+=("-enable$flag" "<true/>"); done
  "$BIN" "${FLAGS[@]}" > shots/app.log 2>&1 &
  APP=$!
  sleep 10
  alive
  ui 'set frontmost to true'
  ui 'set position of window 1 to {20, 40}'
  ui 'set size of window 1 to {900, 700}'
}
alive() { kill -0 $APP || { echo "La app se ha cerrado"; cat shots/app.log; exit 1; }; }
stop() { kill $APP; wait $APP 2>/dev/null || true; }
ui() { osascript -e "tell application \"System Events\" to tell process \"$PROC\"" -e "$1" -e 'end tell' >/dev/null; sleep 2; }
fail() { shot error; osascript "$AX" "$PROC" dump x x > shots/controles.txt || true; exit 1; }
# SwiftUI no da a la accesibilidad el nombre de los botones del contenido: se pulsan por su sitio.
nth() { osascript "$AX" "$PROC" nth "$1" "$2" "$3" >/dev/null || fail; }    # papel, texto de encima, n.º
open_row() { nth AXButton - "-$1"; }      # n.º de fila contando desde la última (1 = la última)
type_in() { osascript "$AX" "$PROC" type AXTextField "$1" "$2" >/dev/null || fail; }
shot() { alive; screencapture -x "shots/$1.png"; echo "captura: shots/$1.png"; }
sidebar() { ui "select row $1 of outline 1 of scroll area 1 of group 1 of splitter group 1 of group 1 of window 1"; }
saved() {   # La app puede guardar en Documentos o en su contenedor
  grep -rqs --include="$1" -- "$2" ~/Documents ~/Library/Containers/*/Data/Documents || { echo "$1 no contiene «$2»"; exit 1; }
}

# Todas las características a la vez.
start Progress Notes Categories Ratings Statistics Loans Edition Favorites Wishlist Goals Sessions Busqueda Export Import ReadingDates
shot 1-libros
sidebar 2; shot 2-ajustes
sidebar 3; shot 3-deseos
sidebar 1; open_row 2; shot 4-detalle                     # Cien años de soledad
stop

# F1, O1, O5, O7 y O10.
start Progress Favorites Sessions Export ReadingDates
open_row 1                                                      # 1984 (sin búsqueda, en el orden de alta: la última)
nth AXButton "TÍTULO Y AUTOR" 0                                 # Estado de lectura: Pendiente → Leyendo (O10)
nth AXCheckBox "Favoritos" 0                                    # O1
nth AXButton "Sesiones" 1                                       # O5: +25 págs (y F1)
shot 5-detalle-originales
saved reading-dates.json startedAt
saved favorites.json bookID
saved sessions.json 25
saved progress.json 25
sidebar 2; sidebar 1
nth AXButton "Tu estantería" 0; shot 6-libros-originales       # O7: Exportar
saved books-export.csv "George Orwell"
stop

# F2 a F5.
start Notes Categories Ratings Statistics
shot 7-libros-comunes
open_row 1; shot 8-detalle-comunes
nth AXButton "¿Qué te ha parecido?" 3; shot 9-valorado         # F4: 4 estrellas
type_in "Nueva categoría" Novela; nth AXButton "Categorías" 0   # F3: Crear
shot 10-categoria
nth AXButton "Notas y citas" 0; type_in "Nota" Releer; shot 11-nota   # F2: Añadir nota
saved ratings.json stars
saved categories.json Novela
saved notes.json Releer
sidebar 2; sidebar 1; shot 12-libros-comunes
stop

# O4 y O9.
start Loans Edition
shot 13-libros-o4-o9
open_row 1; shot 14-detalle-o4-o9
type_in "Prestado a" Ana; nth AXButton "Préstamo" 0            # O4: Prestar
shot 15-prestado
saved loans.json Ana
type_in "ISBN" 9780306406157; type_in "Editorial" Alianza; type_in "Año" 2019   # O9
shot 16-edicion
saved editions.json 9780306406157
saved editions.json Alianza
saved editions.json 2019
sidebar 2; sidebar 1; shot 17-libros-o4-o9
stop

# Sesión 11: Open Library (requiere O9) completa la edición a partir del ISBN, por internet.
start Edition OpenLibrary
open_row 2                                                      # un libro sin datos de edición
type_in "ISBN" 9780060883287
nth AXButton "Open Library" 0                                   # Completar con Open Library
for i in $(seq 1 15); do
  osascript "$AX" "$PROC" click AXStaticText "Encontrado: One Hundred*" >/dev/null 2>&1 && break; sleep 2
done
osascript "$AX" "$PROC" click AXStaticText "Encontrado: One Hundred*" >/dev/null || fail
shot 18-open-library
saved editions.json "Harper Perennial Modern Classics"
saved editions.json 2006
stop
echo "Prueba de Mac superada"
