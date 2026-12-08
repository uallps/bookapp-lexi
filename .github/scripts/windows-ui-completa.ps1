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
    $c = Get-Controls $w | Where-Object { $_.Text -like $pattern } | Select-Object -First 1
    if (-not $c) { throw "No está «$pattern»" }
    if ($c.H -lt 12 -or $c.W -lt 8) { throw "«$pattern» no se ve: mide $($c.W)x$($c.H)" }
}
function Click-Sidebar([string]$text) {
    $c = Get-Controls $w | Where-Object { $_.Text -eq $text -or $_.Text -like "* $text" } | Sort-Object X | Select-Object -First 1
    if (-not $c) { throw "No está $text en la barra lateral" }
    Click-At ($c.X + [int]($c.W / 2)) ($c.Y + [int]($c.H / 2))
}
# Los botones con estilo no tienen texto: se buscan por orden, de arriba abajo y de izquierda a derecha,
# entre los que están a la derecha de la barra lateral y por debajo de $top.
function Click-Button([int]$index, [int]$top) {
    $buttons = @(Get-Controls $w | Where-Object { $_.Class -eq "SwiftUID2DSurface" -and $_.X -gt 255 -and $_.Y -ge $top } | Sort-Object Y, X)
    if ($buttons.Count -le $index) { throw "Hay $($buttons.Count) botones; falta el $index" }
    $b = $buttons[$index]
    if ($b.H -lt 12) { throw "El botón $index no se ve: mide $($b.W)x$($b.H)" }
    Click-At ($b.X + [int]($b.W / 2)) ($b.Y + [int]($b.H / 2))
}
function Top-Of([string]$pattern) {
    Assert-Visible $pattern
    (Get-Controls $w | Where-Object { $_.Text -like $pattern } | Select-Object -First 1).Y
}

$app = Start-App "$bin\BookApp.exe" "completa"
if ($app.HasExited) { throw "La app se ha cerrado al arrancar" }
$w = Get-AppWindow $app.Id

Click-Sidebar "Ajustes"
foreach ($setting in "F1: Mostrar progreso de lectura", "O1: Favoritos", "O2: Mostrar lista de deseos", "O3: Mostrar meta de lectura",
    "O5: Sesiones de lectura", "O6: Búsqueda y ordenación", "O7: Exportar biblioteca", "O8: Importar biblioteca", "O10: Mostrar fechas de lectura") {
    Enable-Setting $w $setting
}
Snap $w "c-1-ajustes"
Assert-Visible "Objetivo para*12 libros"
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
foreach ($text in "Meta *: 1/13 libros*", "★ 0", "Solaris", "1984") { Assert-Visible $text }
$top = Top-Of "Meta *"
Click-Button 1 $top; Assert-Visible "Exportados 4 libros*"    # O7 (el 0 es el orden)
Copy-Item (Join-Path $docs "books-export.csv") (Join-Path $docs "books-import.csv")
Click-Button 2 $top; Assert-Visible "Importados 0 · Ignorados 4"   # O8
Snap $w "c-5-exportar-importar"

# Detalle: cada cambio se ve sin salir.
if (-not (Click-Text $w "1984")) { throw "No está la fila 1984" }
foreach ($text in "Progreso", "Favorito", "Racha: 0*", "Sin fechas*") { Assert-Visible $text }
Click-Button 0 63                                             # Pendiente → Leyendo
Assert-Visible "Empezado el*"
if (-not (Click-Text $w "Favorito")) { throw "No está el interruptor Favorito" }
Click-Button 1 (Top-Of "Racha:*")                             # O5: +25
Snap $w "c-6-detalle"
foreach ($text in "Progreso: 25/300*", "Favorito", "Racha: 1 día · 25 págs*", "Última sesión:*", "Empezado el*") { Assert-Visible $text }
if (-not (Click-Text $w "← Back")) { throw "No hay botón para volver" }
Snap $w "c-7-lista-final"
foreach ($text in "★ 1", "★ Favorito", "Progreso: 25/300*") { Assert-Visible $text }

Stop-Process -Id $app.Id -Force
Write-Host "Prueba de Windows de Completa superada"
