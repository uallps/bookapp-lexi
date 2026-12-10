#!/bin/bash
# Prueba de interfaz en Linux: pantalla virtual (Xvfb), controles buscados por su nombre (linux-at.py) y capturas en shots/.
# Sin gestor de ventanas, la ventana (800x600) queda en la esquina superior izquierda.
#   linux-ui.sh               producto base
#   linux-ui.sh Progreso      producto con el trait Progreso
# Necesita un bus de sesión: dbus-run-session -- bash linux-ui.sh
set -u
VARIANT=${1:-base}
OUT=shots/$VARIANT
mkdir -p "$OUT"
export DISPLAY=:99 GDK_BACKEND=x11 GSK_RENDERER=cairo LANG=C.UTF-8 LC_ALL=C.UTF-8
pgrep -x Xvfb >/dev/null || { Xvfb :99 -screen 0 1280x800x24 2>/dev/null & sleep 2; }

TRAITS=()
[ "$VARIANT" != base ] && TRAITS=(--traits "$VARIANT")
swift build --product BookApp "${TRAITS[@]}" || exit 1
BIN="$(swift build --product BookApp "${TRAITS[@]}" --show-bin-path)/BookApp"

# En los contenedores de GitHub, HOME no es la carpeta del usuario, que es donde guarda la app.
export HOME="$(getent passwd "$(id -u)" | cut -d: -f6)"
DOCS=~/Documents
mkdir -p "$DOCS"
# Empezar sin datos guardados: libros, características (JSON) y ajustes (UserDefaults).
rm -f "$DOCS"/*.json "$DOCS"/*.csv ~/.config/BookApp.plist

AT="python3 $(dirname "$0")/linux-at.py"
fail()  { echo "ERROR: $1"; $AT dump > "$OUT/controles.txt" 2>&1; shot error; cat "$OUT/app.log"; exit 1; }
alive() { kill -0 $APP 2>/dev/null || { echo "La app se ha cerrado"; cat "$OUT/app.log"; exit 1; }; }
start() { "$BIN" > "$OUT/app.log" 2>&1 & APP=$!; sleep 5; alive; }
shot()  { import -window root -crop 800x600+0+0 "$OUT/$1.png"; echo "captura: $OUT/$1.png"; }
at()    { $AT "$@" || fail "$*"; }
saved() { grep -q -- "$2" "$DOCS/$1" || fail "$1 no contiene «$2»"; }

start; shot 1-inicio
at has label "Tu estantería"
at press button "Cambiar estado de Don Quijote de la Mancha"          # Leyendo → Leído, desde la lista
shot 2-estado-cambiado; saved books.json '"Leído"'
at click label "Don Quijote de la Mancha"; shot 3-detalle             # abre el detalle
at type text "Título del libro" "Don Quijote hoy"
shot 4-detalle-editado; at has label "Estado de lectura: Leído"       # sigue en el detalle
saved books.json "Don Quijote hoy"
at press button "Back"; shot 5-lista-tras-volver
at has label "Don Quijote hoy"
at press button "*Ajustes"; shot 6-ajustes
if [ "$VARIANT" = base ]; then
  at has label "Este producto no incluye características opcionales"
fi
at press button "*Libros"; shot 8-libros
kill $APP; sleep 1

# Al volver a abrir se conservan los libros y los ajustes.
start; shot 9-tras-reiniciar
at has label "Don Quijote hoy"
kill $APP
echo "Prueba de Linux ($VARIANT) superada"
