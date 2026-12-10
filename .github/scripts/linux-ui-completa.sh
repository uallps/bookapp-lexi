#!/bin/bash
# Prueba de interfaz en Linux del producto Completa: todas las características activadas a la vez.
# Usa cada una buscando sus controles por el nombre (linux-at.py), comprueba los ficheros que guarda
# y deja capturas en shots/Completa. Borra los datos de BookApp de la carpeta Documentos antes de empezar.
# Necesita un bus de sesión: dbus-run-session -- bash linux-ui-completa.sh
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
rm -f "$DOCS"/*.json "$DOCS"/*.csv
{
  echo '<?xml version="1.0" encoding="UTF-8"?><plist version="1.0"><dict>'
  for flag in Progress Notes Categories Ratings Statistics Loans Edition Favorites Wishlist Goals Sessions Busqueda Export Import ReadingDates OpenLibrary; do
    echo "<key>enable$flag</key><true/>"
  done
  echo '</dict></plist>'
} > ~/.config/BookApp.plist

AT="python3 $(dirname "$0")/linux-at.py"
fail()  { echo "ERROR: $1"; $AT dump > "$OUT/controles.txt" 2>&1; shot error; cat "$OUT/app.log"; exit 1; }
alive() { kill -0 $APP 2>/dev/null || fail "la app se ha cerrado"; }
start() { "$BIN" > "$OUT/app.log" 2>&1 & APP=$!; sleep 6; alive; }
shot()  { alive; import -window root -crop 800x600+0+0 "$OUT/$1.png"; echo "captura: $OUT/$1.png"; }
at()    { alive; $AT "$@" || fail "$*"; }
saved() { grep -q -- "$2" "$DOCS/$1" || fail "$1 no contiene «$2»: $(cat "$DOCS/$1" 2>/dev/null)"; }

start; shot 1-libros
at has label "Total"                                                    # F5: recuento arriba
at has label "Meta del año"                                             # O3
at type text "Buscar por título o autor" "orwell"; shot 2-busqueda     # O6
at has label "1984"
at type text "Buscar por título o autor" ""
at press button "Orden: Título"; shot 3-orden-autor
at has button "Orden: Autor"
at press button "Exportar"; saved books-export.csv "George Orwell"      # O7
{ cat "$DOCS/books-export.csv"; echo ',"Yo, robot",Isaac Asimov,Pendiente'; } > "$DOCS/books-import.csv"
at press button "Importar"; shot 4-exportar-importar                    # O8
saved books.json "Yo, robot"

at press button "*Ajustes"; shot 5-ajustes
at press button "+1"; saved goals.json '"target":13'                    # O3: +1

at press button "*Deseos"                                                 # O2
at type text "Título" "Solaris"
at type text "Autor (opcional)" "Stanislaw Lem"
at press button "Añadir deseo"; shot 6-deseos; saved wishlist.json "Solaris"
at press button "Pasar a la biblioteca"; saved books.json "Solaris"

at press button "*Libros"; shot 7-libros-con-deseo
at has label "Solaris"
at click label "1984"; shot 7b-detalle                                   # detalle, recién abierto
at press button "Estado de lectura: Pendiente"                          # Pendiente → Leyendo
saved reading-dates.json startedAt                                      # O10
at press check "Favorito"; saved favorites.json bookID                  # O1
at type text "Prestado a" "Ana"; at press button "Prestar"              # O4
saved loans.json '"person":"Ana"'
at press button "+25 págs"; saved sessions.json '"pages":25'            # O5
saved progress.json '"currentPage":25'                                  # F1
at type text "ISBN" "9780306406157"                                     # O9
at type text "Editorial" "Alianza"
at type text "Año" "2019"
saved editions.json 9780306406157; saved editions.json Alianza; saved editions.json '"year":2019'
at type text "Total de páginas" "471"                                   # F1: total de páginas
saved progress.json '"totalPages":471'
at press button "☆" 3; saved ratings.json '"stars":4'          # F4: la cuarta estrella (en GTK los botones de icono no llevan su etiqueta)
at type text "Nueva categoría" "Novela"; at press button "Crear"        # F3
saved categories.json "Novela"
at press button "Añadir nota"; at type text "Nota" "Releer el final"    # F2
saved notes.json "Releer el final"
shot 8-detalle
at press button "Back"; shot 9-lista-final
at press button "Categoría: Todas"; shot 9b-filtro-categoria            # F3: solo «Novela»
at has button "Categoría: Novela"
kill $APP; sleep 1

start; shot 10-tras-reiniciar
at has label "Solaris"

# Sesión 11: Open Library completa la edición a partir del ISBN, por internet.
at click label "Cien años de soledad"
at type text "ISBN" "9780060883287"
at press button "Completar con Open Library"
for i in $(seq 1 15); do $AT has label "Encontrado:*" >/dev/null 2>&1 && break; sleep 2; done
at click label "Encontrado: One Hundred Years of Solitude"; shot 11-open-library
saved editions.json "Harper Perennial Modern Classics"; saved editions.json '"year":2006'
kill $APP
echo "Prueba de Completa superada"
