#!/bin/bash
# Arranca en Mac el producto Completa, con todas las características activadas,
# comprueba que sigue abierto y guarda capturas en shots/. Se firma en local (sin cuenta de Apple).
set -eu
mkdir -p shots
xcodebuild -project BookApp.xcodeproj -scheme "BookApp Completa" -destination 'platform=macOS' \
  -derivedDataPath .build/xcode build CODE_SIGN_STYLE=Manual CODE_SIGN_IDENTITY=- DEVELOPMENT_TEAM= -quiet
BIN=".build/xcode/Build/Products/Debug/BookApp Completa.app/Contents/MacOS/BookApp Completa"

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
  ui 'set size of window 1 to {900, 640}'
}
alive() { kill -0 $APP || { echo "La app se ha cerrado"; cat shots/app.log; exit 1; }; }
stop() { kill $APP; wait $APP 2>/dev/null || true; }
ui() { osascript -e 'tell application "System Events" to tell process "BookApp Completa"' -e "$1" -e 'end tell' >/dev/null; sleep 2; }
click() { ui "click at {$1, $2}"; }
type_at() {   # Pone el foco en el campo de esa posición y escribe
  ui "set field to (click at {$1, $2})
set focused of field to true
delay 1
keystroke \"$3\""
}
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
sidebar 1; click 260 355; shot 4-detalle
stop

# F1, O1, O5, O7 y O10.
start Progress Favorites Sessions Export ReadingDates
click 260 197; click 300 208; click 867 404; click 330 537      # primer libro: estado, Favorito, +25
shot 5-detalle-originales
saved reading-dates.json startedAt
saved favorites.json bookID
saved sessions.json 25
saved progress.json 25
sidebar 2; sidebar 1; click 222 120; shot 6-libros-originales   # Exportar
saved books-export.csv "George Orwell"
stop

# F2 a F5.
start Notes Categories Ratings Statistics
shot 7-libros-comunes
click 260 215; shot 8-detalle-comunes
click 351 504; shot 9-valorado                                  # 4 estrellas
type_at 700 406 Novela; click 850 406                           # Crear categoría
shot 10-categoria
click 250 308; type_at 700 308 Releer; shot 11-nota             # Añadir nota
saved ratings.json stars
saved categories.json Novela
saved notes.json Releer
sidebar 2; sidebar 1; shot 12-libros-comunes
stop

# O4 y O9.
start Loans Edition
shot 13-libros-o4-o9
click 260 125; shot 14-detalle-o4-o9
type_at 700 308 Ana; click 850 308                              # Prestar
shot 15-prestado
saved loans.json Ana
type_at 700 441 9780306406157; type_at 700 478 Alianza; type_at 700 515 2019
shot 16-edicion
saved editions.json 9780306406157
saved editions.json Alianza
saved editions.json 2019
sidebar 2; sidebar 1; shot 17-libros-o4-o9
stop
echo "Prueba de Mac superada"
