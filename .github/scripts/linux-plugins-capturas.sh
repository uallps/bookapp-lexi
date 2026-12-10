#!/bin/bash
# Hace docs/plugins-capturas.png (README, «Plugins»): fila, detalle y Ajustes con dos plugins
# activos (Progreso y Valoraciones) y con uno apagado (solo Progreso), en Linux.
# Necesita un bus de sesión: dbus-run-session -- bash linux-plugins-capturas.sh
set -u
OUT=shots/plugins
mkdir -p "$OUT"
export DISPLAY=:99 GDK_BACKEND=x11 GSK_RENDERER=cairo LANG=C.UTF-8 LC_ALL=C.UTF-8
pgrep -x Xvfb >/dev/null || { Xvfb :99 -screen 0 1280x800x24 2>/dev/null & sleep 2; }

swift build --product BookApp --traits Completa || exit 1
BIN="$(swift build --product BookApp --traits Completa --show-bin-path)/BookApp"
export HOME="$(getent passwd "$(id -u)" | cut -d: -f6)"
mkdir -p ~/Documents; rm -f ~/Documents/*.json ~/Documents/*.csv ~/.config/BookApp.plist

AT="python3 $(dirname "$0")/linux-at.py"
at()   { $AT "$@" || { echo "ERROR: $*"; exit 1; }; }
run()  { F=(); for f in "$@"; do F+=("-enable$f" "<true/>"); done; "$BIN" "${F[@]}" > "$OUT/app.log" 2>&1 & APP=$!; sleep 6; }
shot() { import -window root -crop 800x600+0+0 +repage "$OUT/$1.png"; }
stop() { kill $APP; sleep 1; }

# Datos: 1984 con progreso y valoración.
run Progress Ratings
at click label "1984"
at press button "Registrar progreso (300 págs)"
at press button "+10 págs"; at press button "+10 págs"
at press button "☆" 3
at press button "Back"; stop

run Progress Ratings; shot a-fila
at click label "1984"; shot a-detalle
at press button "*Ajustes"; shot a-ajustes; stop

run Progress; shot b-fila
at click label "1984"; shot b-detalle
at press button "*Ajustes"; shot b-ajustes; stop

cd "$OUT"
montage a-fila.png a-detalle.png a-ajustes.png b-fila.png b-detalle.png b-ajustes.png -tile 3x -geometry 800x+6+6 plugins-capturas.png
echo "Hecho: $OUT/plugins-capturas.png"
