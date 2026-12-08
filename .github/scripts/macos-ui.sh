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

# Elige una opción de la barra lateral por teclado o clic, según la posición de la ventana.
ui() { osascript -e 'tell application "System Events" to tell process "BookApp Completa"' -e "$1" -e 'end tell' || echo "sin permiso para: $1"; }
ui 'set frontmost to true'
ui 'set position of window 1 to {60, 60}'
ui 'set size of window 1 to {1000, 680}'
sleep 2
screencapture -x shots/1-libros.png
ui 'get entire contents of window 1' > shots/controles.txt 2>&1
kill -0 $APP || { echo "La app se ha cerrado"; cat shots/app.log; exit 1; }
kill $APP
