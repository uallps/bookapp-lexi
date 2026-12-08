#!/bin/bash
# Arranca en Mac el producto Completa, con todas las características activadas,
# comprueba que sigue abierto y guarda capturas en shots/. Se firma en local (sin cuenta de Apple).
set -eu
mkdir -p shots
xcodebuild -project BookApp.xcodeproj -scheme "BookApp Completa" -destination 'platform=macOS' \
  -derivedDataPath .build/xcode build CODE_SIGN_STYLE=Manual CODE_SIGN_IDENTITY=- DEVELOPMENT_TEAM= -quiet
BIN=".build/xcode/Build/Products/Debug/BookApp Completa.app/Contents/MacOS/BookApp Completa"

# Los ajustes se pasan como argumentos: UserDefaults los lee y no se guarda nada.
FLAGS=()
for flag in Progress Favorites Wishlist Goals Sessions Busqueda Export Import ReadingDates; do
  FLAGS+=("-enable$flag" "<true/>")
done
"$BIN" "${FLAGS[@]}" > shots/app.log 2>&1 &
APP=$!
sleep 10
kill -0 $APP || { echo "La app se ha cerrado al arrancar"; cat shots/app.log; exit 1; }

alive() { kill -0 $APP || { echo "La app se ha cerrado"; cat shots/app.log; exit 1; }; }
ui() { osascript -e 'tell application "System Events" to tell process "BookApp Completa"' -e "$1" -e 'end tell' >/dev/null; sleep 2; }
shot() { alive; screencapture -x "shots/$1.png"; echo "captura: shots/$1.png"; }
sidebar() { ui "select row $1 of outline 1 of scroll area 1 of group 1 of splitter group 1 of group 1 of window 1"; }
saved() {   # La app puede guardar en Documentos o en su contenedor
  grep -rqs --include="$1" -- "$2" ~/Documents ~/Library/Containers/*/Data/Documents || { echo "$1 no contiene «$2»"; exit 1; }
}

ui 'set frontmost to true'
ui 'set position of window 1 to {20, 40}'
ui 'set size of window 1 to {900, 640}'
shot 1-libros
sidebar 2; shot 2-ajustes
sidebar 3; shot 3-deseos
sidebar 1; ui 'click at {260, 275}'; shot 4-detalle
ui 'click at {300, 208}'; ui 'click at {867, 404}'; ui 'click at {330, 537}'   # Leyendo, Favorito, +25
shot 5-detalle-usado
saved reading-dates.json startedAt
saved favorites.json bookID
saved sessions.json 25
saved progress.json 25
sidebar 2; sidebar 1; ui 'click at {222, 182}'; shot 6-libros-final              # Exportar
saved books-export.csv "George Orwell"
kill $APP
echo "Prueba de Mac superada"
