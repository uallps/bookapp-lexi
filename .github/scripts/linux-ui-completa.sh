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
rm -f "$DOCS"/{books,progress,notes,categories,ratings,loans,editions,favorites,sessions,goals,wishlist,reading-dates}.json "$DOCS"/books-{export,import}.csv
{
  echo '<?xml version="1.0" encoding="UTF-8"?><plist version="1.0"><dict>'
  for flag in Progress Notes Categories Ratings Statistics Loans Edition Favorites Wishlist Goals Sessions Busqueda Export Import ReadingDates; do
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
down()  { xdotool mousemove 500 400 click --repeat 10 --delay 40 5; sleep 1; }   # hasta el final del detalle

start; shot 1-libros                                                    # F5: recuento arriba
click 450 173; write "orwell"; shot 2-busqueda                          # O6
xdotool key --clearmodifiers ctrl+a BackSpace; sleep 1
click 723 173; shot 3-orden-autor
click 316 230; saved books-export.csv "George Orwell"                   # O7
{ cat "$DOCS/books-export.csv"; echo ',"Yo, robot",Isaac Asimov,Pendiente'; } > "$DOCS/books-import.csv"
click 316 296; shot 4-exportar-importar; saved books.json "Yo, robot"   # O8

click 77 106; click 745 570; shot 5-ajustes                             # O3: +1
saved goals.json '"target":13'

click 77 138                                                            # O2
click 450 102; write "Solaris"
click 450 136; write "Stanislaw Lem"
click 331 204; shot 6-deseos; saved wishlist.json "Solaris"
click 354 411; saved books.json "Solaris"                               # Pasar a la biblioteca

click 77 74; shot 7-libros-con-deseo
click 450 475                                                           # detalle del primer libro
click 382 176; click 382 176                                            # Leído → Pendiente → Leyendo
saved reading-dates.json startedAt                                      # O10
# Las posiciones se cuentan con el detalle desplazado hasta el final. Cada cambio lo devuelve arriba.
down; click 284 207; saved favorites.json bookID                        # O1
down; click 450 275; write "Ana"; down; click 743 275                   # O4
saved loans.json '"person":"Ana"'
down; click 424 364; saved sessions.json '"pages":25'                   # O5: +25
down; click 450 436; write "9780306406157"                              # O9
down; click 450 470; write "Alianza"
down; click 450 504; write "2019"
saved editions.json 9780306406157; saved editions.json Alianza; saved editions.json '"year":2019'
saved progress.json '"currentPage":25'                                  # F1
click 450 298; xdotool key --clearmodifiers ctrl+a; write "471"         # F1: total de páginas
saved progress.json '"totalPages":471'
click 471 514; saved ratings.json '"stars":4'                           # F4
click 480 442; write "Novela"; click 744 442                            # F3
saved categories.json "Novela"
click 326 370; click 450 370; write "Releer el final"; shot 8-detalle   # F2
saved notes.json "Releer el final"
down; shot 8b-detalle-final
click 42 26; shot 9-lista-final
click 340 362; shot 9b-filtro-categoria                                 # F3: solo «Novela»
kill $APP; sleep 1

start; shot 10-tras-reiniciar
kill $APP
echo "Prueba de Completa superada"
