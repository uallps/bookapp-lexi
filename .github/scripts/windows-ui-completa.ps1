# Prueba de interfaz en Windows del producto Completa: activa todas las características a la vez,
# las usa y comprueba que cada control se ve (que tiene altura y no tapa a otro).
. "$PSScriptRoot/ui.ps1"
swift build --product BookApp --traits Completa
if ($LASTEXITCODE -ne 0) { throw "No compila con el trait Completa" }
$bin = swift build --product BookApp --traits Completa --show-bin-path
$docs = [Environment]::GetFolderPath("MyDocuments")
Remove-Item (Join-Path $docs "*.json"), (Join-Path $docs "books-*.csv") -ErrorAction SilentlyContinue

# Espera que se vea un texto, con altura suficiente para leerlo.
function Assert-Visible([string]$pattern) {
    # Tras un cambio la pantalla se vuelve a construir: se espera hasta 8 s a que aparezca.
    for ($i = 0; $i -lt 16; $i++) {
        $c = Get-Controls $w | Where-Object { $_.Text -like $pattern } | Select-Object -First 1
        if ($c -and $c.H -ge 12) { break }
        Start-Sleep -Milliseconds 500
    }
    if (-not $c) { throw "No está «$pattern»" }
    if ($c.H -lt 12 -or $c.W -lt 8) { throw "«$pattern» no se ve: mide $($c.W)x$($c.H)" }
}
function Assert-Checked([string]$text) {
    $box = [Win]::Children($w) | Where-Object { [Win]::IsWindowVisible($_) -and [Win]::Text($_) -eq $text } | Select-Object -First 1
    if (-not $box -or -not [Win]::Checked($box)) { Snap $w "c-error-casilla"; throw "«$text» no está marcado" }
}
function Click-Sidebar([string]$text) {
    $c = Get-Controls $w | Where-Object { $_.Text -eq $text -or $_.Text -like "* $text" } | Sort-Object X | Select-Object -First 1
    if (-not $c) { throw "No está $text en la barra lateral" }
    Click-At ($c.X + [int]($c.W / 2)) ($c.Y + [int]($c.H / 2))
}
# Los botones con estilo no tienen texto: se buscan por orden, de arriba abajo y de izquierda a derecha,
# entre los que están a la derecha de la barra lateral y por debajo de $top. Las formas (portadas,
# barras de progreso) usan la misma clase, pero no reciben el foco: los botones sí (WS_TABSTOP).
function Click-Button([int]$index, [int]$top) {
    $buttons = @(Get-Controls $w | Where-Object { $_.Class -eq "SwiftUID2DSurface" -and $_.TabStop -and $_.X -gt 255 -and $_.Y -ge $top } | Sort-Object Y, X)
    if ($buttons.Count -le $index) { throw "Hay $($buttons.Count) botones; falta el $index" }
    $b = $buttons[$index]
    if ($b.H -lt 12) { throw "El botón $index no se ve: mide $($b.W)x$($b.H)" }
    Click-At ($b.X + [int]($b.W / 2)) ($b.Y + [int]($b.H / 2))
}
function Top-Of([string]$pattern) {
    Assert-Visible $pattern
    (Get-Controls $w | Where-Object { $_.Text -like $pattern } | Select-Object -First 1).Y
}

# La altura de un texto cuando ya no se mueve: en una máquina lenta, el desplazamiento llega tarde.
function Settled-Top([string]$pattern) {
    $y = Top-Of $pattern
    $same = 0
    while ($same -lt 3) {
        Start-Sleep -Milliseconds 250
        $now = Top-Of $pattern
        if ($now -eq $y) { $same++ } else { $same = 0; $y = $now }
    }
    $y
}

# Desplaza la pantalla hasta que el texto quede dentro de la ventana, con sitio debajo para sus controles.
# Al final del detalle ya no se puede bajar más: basta con que el texto se vea.
function Show-Text([string]$pattern) {
    $previous = $null
    for ($i = 0; $i -lt 60; $i++) {
        $y = Settled-Top $pattern
        if ($y -eq $previous -and $y -ge 70 -and $y -lt 660) { return }
        $previous = $y
        # Lejos, de tres en tres muescas: el detalle completo es largo.
        $notches = if ($y -gt 900 -or $y -lt -300) { 3 } else { 1 }
        if ($y -gt 520) { Scroll-At 560 400 $notches } elseif ($y -lt 70) { Scroll-At 560 400 (-$notches) } else { return }
    }
    Snap $w "c-error-desplazamiento"
    throw "No se puede llegar a «$pattern» desplazando el detalle"
}
# Campo de texto por orden, de arriba abajo, a partir de $top.
function Click-Field([int]$index, [int]$top) {
    $fields = @(Get-Controls $w | Where-Object { $_.Class -eq "Edit" -and $_.Y -ge $top } | Sort-Object Y, X)
    if ($fields.Count -le $index) { throw "Hay $($fields.Count) campos; falta el $index" }
    Click-At ($fields[$index].X + 40) ($fields[$index].Y + [int]($fields[$index].H / 2))
}

$app = Start-App "$bin\BookApp.exe" "completa"
if ($app.HasExited) { throw "La app se ha cerrado al arrancar" }
$w = Get-AppWindow $app.Id

Click-Sidebar "Ajustes"
foreach ($setting in "F1: Mostrar progreso de lectura", "F2: Notas y citas", "F3: Categorías",
    "F4: Valoraciones", "F5: Estadísticas", "O1: Favoritos", "O2: Mostrar lista de deseos", "O3: Mostrar meta de lectura", "O4: Préstamos",
    "O5: Sesiones de lectura", "O6: Búsqueda y ordenación", "O7: Exportar biblioteca", "O8: Importar biblioteca", "O9: Datos de edición", "O10: Mostrar fechas de lectura", "Open Library: completar por ISBN") {
    Enable-Setting $w $setting
}
Snap $w "c-1-ajustes"
Show-Text "Meta de lectura"; Assert-Visible "Objetivo para*12 libros"
Click-Button 1 (Top-Of "Meta de lectura")                     # O3: +1
Assert-Visible "Objetivo para*13 libros"

# Deseos: añadir uno y pasarlo a la biblioteca.
Click-Sidebar "Deseos"
if (-not (Click-Class $w "Edit")) { throw "Deseos no tiene campos" }
Send-Text "Solaris"
Snap $w "c-2-deseo-escrito"
Click-Button 0 63                                             # Añadir deseo
Snap $w "c-3-deseos"
Click-Button 0 (Top-Of "Libros que quiero leer")              # Pasar a la biblioteca

# Libros: se llega por la barra lateral y la lista ocupa toda la pantalla.
Click-Sidebar "Libros"
Snap $w "c-4-libros"
$nav = Get-Controls $w | Where-Object { $_.Class -eq "SwiftUINavContainer" } | Select-Object -First 1
if ($nav.W -lt 500 -or $nav.H -lt 500) { throw "La lista no ocupa la pantalla: $($nav.W)x$($nav.H)" }
foreach ($text in "Total", "Pendientes", "Leídos", "Meta *: 1/13 libros*", "★ 0", "Solaris", "1984") { Assert-Visible $text }
$top = Top-Of "Meta *"
Click-Button 1 $top; Assert-Visible "Exportados 4 libros*"    # O7 (el 0 es el orden)
Copy-Item (Join-Path $docs "books-export.csv") (Join-Path $docs "books-import.csv")
Click-Button 2 $top; Assert-Visible "Importados 0 · Ignorados 4"   # O8
Snap $w "c-5-exportar-importar"

# Detalle: cada cambio se ve sin salir.
if (-not (Click-Text $w "1984")) { throw "No está la fila 1984" }
Snap $w "c-6-detalle"
foreach ($text in "Progreso", "Notas y citas", "Categorías", "Valoración", "Favorito", "Préstamo", "Edición", "Racha: 0*", "Sin fechas*") { Assert-Visible $text }
Click-Button 0 63                                             # Pendiente → Leyendo
Assert-Visible "Empezado el*"
Show-Text "Valoración"; Click-Button 3 (Top-Of "Valoración")  # F4: 4 estrellas
Show-Text "Categorías"; Click-Field 0 (Top-Of "Categorías"); Send-Text "Novela"
Snap $w "c-6b-categoria-escrita"
Show-Text "Categorías"; Click-Button 0 (Top-Of "Categorías")  # F3: Crear
Assert-Visible "Novela"
Show-Text "Notas y citas"; Click-Button 0 (Top-Of "Notas y citas")   # F2: Añadir nota
Show-Text "Notas y citas"; Click-Field 0 (Top-Of "Notas y citas"); Send-Text "Releer el final"
Snap $w "c-6c-nota-escrita"
Show-Text "Favorito"
if (-not (Click-Text $w "Favorito")) { throw "No está el interruptor Favorito" }
Assert-Checked "Favorito"                                     # O1
Show-Text "Préstamo"; Click-Field 0 (Top-Of "Préstamo"); Send-Text "Ana"
Show-Text "Préstamo"; Click-Button 0 (Top-Of "Préstamo")      # O4: Prestar
Assert-Visible "Prestado a Ana desde*"
Show-Text "Edición"; Click-Field 0 (Top-Of "Edición"); Send-Text "978030640615"
Assert-Visible "ISBN no válido"                               # O9: falta el dígito de control
Show-Text "ISBN no válido"; Snap $w "c-6e-isbn-no-valido"
Show-Text "Edición"; Click-Field 0 (Top-Of "Edición"); Send-Text "{END}7"
if (Get-Controls $w | Where-Object { $_.Text -eq "ISBN no válido" }) { throw "El ISBN correcto se da por no válido" }
Show-Text "Edición"; Click-Field 1 (Top-Of "Edición"); Send-Text "Alianza"
Show-Text "Edición"; Click-Field 2 (Top-Of "Edición"); Send-Text "2019"
Show-Text "Edición"; Snap $w "c-6f-edicion"
Show-Text "Racha:*"; Click-Button 1 (Top-Of "Racha:*")        # O5: +25
Show-Text "Racha:*"; Snap $w "c-6d-detalle-final"
foreach ($text in "Progreso: 25/300*", "Releer el final", "Novela", "Favorito", "Racha: 1 día · 25 págs*", "Última sesión:*", "Empezado el*") { Assert-Visible $text }
if (-not (Click-Text $w "← Back")) { throw "No hay botón para volver" }
Snap $w "c-7-lista-final"
foreach ($text in "★ 1", "★ Favorito", "Progreso: 25/300*", "★★★★☆", "Categoría: Novela", "1 nota", "Prestado a Ana", "Alianza (2019)") { Assert-Visible $text }

# Sesión 11: Open Library completa la edición a partir del ISBN, por internet.
Show-Text "Cien años de soledad"
if (-not (Click-Text $w "Cien años de soledad")) { throw "No está la fila Cien años de soledad" }
Show-Text "Edición"; Click-Field 0 (Top-Of "Edición"); Send-Text "9780060883287"
Show-Text "Open Library"; Click-Button 0 (Top-Of "Open Library")   # Completar con Open Library
for ($i = 0; $i -lt 15; $i++) {
    if (Get-Controls $w | Where-Object { $_.Text -like "Encontrado:*" }) { break }
    Start-Sleep -Seconds 2
}
Assert-Visible "Encontrado: One Hundred Years of Solitude"
Show-Text "Encontrado:*"; Snap $w "c-8-open-library"
$editions = Get-Content (Join-Path $docs "editions.json") -Raw
if ($editions -notlike "*Harper Perennial Modern Classics*" -or $editions -notlike '*"year":2006*') { throw "editions.json no tiene los datos de Open Library: $editions" }

Stop-Process -Id $app.Id -Force
Write-Host "Prueba de Windows de Completa superada"
