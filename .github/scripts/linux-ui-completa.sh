#!/bin/bash
# Prueba de interfaz en Linux del producto Completa: todas las características activadas a la vez.
# Usa cada una con clics y teclado, comprueba los ficheros que guarda y deja capturas en shots/Completa.
# Borra los datos de BookApp de la carpeta Documentos antes de empezar.
set -u
OUT=shots/Completa
mkdir -p "$OUT"
export DISPLAY=:99 GDK_BACKEND=x11 GSK_RENDERER=cairo LANG=C.UTF-8 LC_ALL=C.UTF-8
pgrep -x Xvfb >/dev/null || { Xvfb :99 -screen 0 1280x800x24 2>/dev/null & sleep 2; }

swift build --product BookApp --traits Completa || exit 1
BIN="$(swift build --product BookApp --traits Completa --show-bin-path)/BookApp"

# En los contenedores de GitHub, HOME no es la carpeta del usuario, que es donde guarda la app.
export HOME="$(getent passwd "$(id -u)" | cut -d: -f6)"
DOCS=~/Documents
mkdir -p "$DOCS" ~/.config
rm -f "$DOCS"/{books,progress,favorites,sessions,goals,wishlist,reading-dates}.json "$DOCS"/books-{export,import}.csv
{
  echo '<?xml version="1.0" encoding="UTF-8"?><plist version="1.0"><dict>'
  for flag in Progress Favorites Wishlist Goals Sessions Busqueda Export Import ReadingDates; do
    echo "<key>enable$flag</key><true/>"
  done
  echo '</dict></plist>'
} > ~/.config/BookApp.plist

fail()  { echo "ERROR: $1"; cat "$OUT/app.log"; exit 1; }
alive() { kill -0 $APP 2>/dev/null || fail "la app se ha cerrado"; }
start() { "$BIN" > "$OUT/app.log" 2>&1 & APP=$!; sleep 6; alive; }
shot()  { alive; import -window root -crop 800x600+0+0 "$OUT/$1.png"; echo "captura: $OUT/$1.png"; }
click() { xdotool mousemove "$1" "$2" click 1; sleep 1.2; }
write() { xdotool type --delay 60 "$1"; sleep 1; }
saved() { grep -q -- "$2" "$DOCS/$1" || fail "$1 no contiene «$2»: $(cat "$DOCS/$1")"; }

start; shot 1-libros
click 450 116; write "orwell"; shot 2-busqueda                          # O6
xdotool key --clearmodifiers ctrl+a BackSpace; sleep 1
click 723 116; shot 3-orden-autor
click 316 173; saved books-export.csv "George Orwell"                   # O7
{ cat "$DOCS/books-export.csv"; echo ',"Yo, robot",Isaac Asimov,Pendiente'; } > "$DOCS/books-import.csv"
click 316 239; shot 4-exportar-importar; saved books.json "Yo, robot"   # O8

click 77 106; click 748 473; shot 5-ajustes                             # O3: +1
saved goals.json '"target":13'

click 77 138                                                            # O2
click 450 102; write "Solaris"
click 450 136; write "Stanislaw Lem"
click 331 204; shot 6-deseos; saved wishlist.json "Solaris"
click 354 411; saved books.json "Solaris"                               # Pasar a la biblioteca

click 77 74; shot 7-libros-con-deseo
click 450 362                                                           # detalle del primer libro
click 382 176; click 382 176                                            # Leído → Pendiente → Leyendo
click 284 310                                                           # O1
click 424 394; shot 8-detalle                                           # O5: +25
saved reading-dates.json startedAt                                      # O10
saved favorites.json bookID
saved sessions.json '"pages":25'
saved progress.json '"currentPage":25'                                  # F1
click 42 26; shot 9-lista-final
kill $APP; sleep 1

start; shot 10-tras-reiniciar
kill $APP
echo "Prueba de Completa superada"
