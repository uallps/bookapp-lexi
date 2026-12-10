# Utilidades de prueba de interfaz en Windows: ventana de la app, controles,
# clics y capturas.
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type @"
using System;
using System.Text;
using System.Collections.Generic;
using System.Runtime.InteropServices;
public struct RECT { public int Left, Top, Right, Bottom; }
public static class Win {
    public delegate bool EnumProc(IntPtr h, IntPtr p);
    [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern IntPtr FindWindow(string cls, string title);
    [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr after, int x, int y, int cx, int cy, uint flags);
    [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int cmd);
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
    [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
    [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
    [DllImport("user32.dll")] public static extern int GetWindowLong(IntPtr h, int index);
    public static bool TabStop(IntPtr h) { return (GetWindowLong(h, -16) & 0x00010000) != 0; }   // GWL_STYLE, WS_TABSTOP
    [DllImport("user32.dll")] public static extern bool EnumChildWindows(IntPtr h, EnumProc f, IntPtr p);
    [DllImport("user32.dll")] public static extern bool EnumWindows(EnumProc f, IntPtr p);
    [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern int GetClassName(IntPtr h, StringBuilder s, int n);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
    [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
    [DllImport("user32.dll")] public static extern void mouse_event(uint f, uint x, uint y, uint d, IntPtr e);
    public static List<IntPtr> Children(IntPtr parent) {
        var list = new List<IntPtr>();
        EnumChildWindows(parent, (h, p) => { list.Add(h); return true; }, IntPtr.Zero);
        return list;
    }
    public static List<IntPtr> TopLevel(uint pid) {
        var list = new List<IntPtr>();
        EnumWindows((h, p) => { uint owner; GetWindowThreadProcessId(h, out owner); if (owner == pid) list.Add(h); return true; }, IntPtr.Zero);
        return list;
    }
    [DllImport("user32.dll")] public static extern IntPtr SendMessage(IntPtr h, uint msg, IntPtr w, IntPtr l);
    public static bool Checked(IntPtr h) { return SendMessage(h, 0x00F0, IntPtr.Zero, IntPtr.Zero).ToInt64() == 1; }   // BM_GETCHECK
    public static string Cls(IntPtr h) { var s = new StringBuilder(256); GetClassName(h, s, 256); return s.ToString(); }
    public static string Text(IntPtr h) { var s = new StringBuilder(512); GetWindowText(h, s, 512); return s.ToString(); }
    public static void Click(int x, int y, bool right) {
        SetCursorPos(x, y);
        mouse_event(right ? 0x0008u : 0x0002u, 0, 0, 0, IntPtr.Zero);
        mouse_event(right ? 0x0010u : 0x0004u, 0, 0, 0, IntPtr.Zero);
    }
}
"@
[Win]::SetProcessDPIAware() | Out-Null

# Ventana principal de SwiftOpenUI del proceso, restaurada, delante de todo y
# en una posición fija. (Se busca entre las ventanas del proceso: FindWindow
# con un título $null recibe "" desde PowerShell y no encuentra nada.)
function Get-AppWindow([int]$processId) {
    $h = [Win]::TopLevel([uint32]$processId) | Where-Object { [Win]::Cls($_) -eq "SwiftOpenUIMainWindow" } | Select-Object -First 1
    if (-not $h) { throw "El proceso $processId no tiene ventana SwiftOpenUIMainWindow" }
    [Win]::ShowWindow($h, 9) | Out-Null                                          # SW_RESTORE
    [Win]::SetWindowPos($h, [IntPtr](-1), 0, 0, 900, 700, 0x0040) | Out-Null   # HWND_TOPMOST, SWP_SHOWWINDOW
    [Win]::SetForegroundWindow($h) | Out-Null
    Start-Sleep -Milliseconds 1000
    return $h
}

# Controles visibles de la ventana: clase, texto y rectángulo en pantalla.
function Get-Controls([IntPtr]$h) {
    foreach ($c in [Win]::Children($h)) {
        if (-not [Win]::IsWindowVisible($c)) { continue }
        $r = New-Object RECT; [Win]::GetWindowRect($c, [ref]$r) | Out-Null
        [pscustomobject]@{ Class = [Win]::Cls($c); Text = [Win]::Text($c); TabStop = [Win]::TabStop($c);
            X = $r.Left; Y = $r.Top; W = $r.Right - $r.Left; H = $r.Bottom - $r.Top }
    }
}

function Normalize-Text([string]$text) {
    $decomposed = $text.Normalize([System.Text.NormalizationForm]::FormD)
    return [regex]::Replace($decomposed, '\p{M}', '')
}

function Save-Controls([IntPtr]$h, [string]$name) {
    New-Item -ItemType Directory -Force -Path shots | Out-Null
    Get-Controls $h | Format-Table -AutoSize | Out-String -Width 300 | Out-File "shots/$name.txt"
}

function Save-Screenshot([string]$name) {
    New-Item -ItemType Directory -Force -Path shots | Out-Null
    $bounds = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
    $bitmap = New-Object System.Drawing.Bitmap $bounds.Width, $bounds.Height
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    $graphics.CopyFromScreen($bounds.Location, [System.Drawing.Point]::Empty, $bounds.Size)
    $bitmap.Save("shots/$name.png", [System.Drawing.Imaging.ImageFormat]::Png)
    Write-Host "captura: shots/$name.png"
}

function Click-At([int]$x, [int]$y, [switch]$Right) { [Win]::Click($x, $y, $Right.IsPresent); Start-Sleep -Milliseconds 1500 }

# Gira la rueda del ratón sobre el punto indicado (positivo: hacia abajo).
function Scroll-At([int]$x, [int]$y, [int]$notches) {
    [Win]::SetCursorPos($x, $y) | Out-Null
    $direction = if ($notches -gt 0) { [uint32]4294967176 } else { [uint32]120 }   # -120 o 120
    for ($i = 0; $i -lt [math]::Abs($notches); $i++) { [Win]::mouse_event(0x0800, 0, 0, $direction, [IntPtr]::Zero); Start-Sleep -Milliseconds 80 }
    Start-Sleep -Milliseconds 600
}

# Clic en el centro del primer control visible cuyo texto sea $text (o termine
# en " $text", como una etiqueta con icono).
function Click-Text([IntPtr]$h, [string]$text, [switch]$Right) {
    $expected = Normalize-Text $text
    $c = Get-Controls $h | Where-Object {
        $candidate = Normalize-Text $_.Text
        $candidate -eq $expected -or $candidate -like "* $expected"
    } | Select-Object -First 1
    if (-not $c) { Write-Host "no hay control con texto '$text'"; return $false }
    Click-At ($c.X + [int]($c.W / 2)) ($c.Y + [int]($c.H / 2)) -Right:$Right
    return $true
}

# Activa un ajuste (casilla) si está apagado. Las pruebas comparten los ajustes guardados.
function Enable-Setting([IntPtr]$h, [string]$text) {
    $box = [Win]::Children($h) | Where-Object { [Win]::IsWindowVisible($_) -and [Win]::Text($_) -eq $text } | Select-Object -First 1
    if (-not $box) { throw "No está el ajuste '$text'" }
    if ([Win]::Checked($box)) { return }
    # BM_CLICK: pulsa la casilla aunque haya quedado fuera de la vista (los ajustes ya no caben en la ventana).
    [Win]::SendMessage($box, 0x00F5, [IntPtr]::Zero, [IntPtr]::Zero) | Out-Null
    Start-Sleep -Milliseconds 1200
    # Al cambiar un ajuste la pantalla se puede volver a construir: se busca la casilla otra vez.
    $box = [Win]::Children($h) | Where-Object { [Win]::IsWindowVisible($_) -and [Win]::Text($_) -eq $text } | Select-Object -First 1
    if (-not $box -or -not [Win]::Checked($box)) { throw "No se ha podido activar '$text'" }
}

# Diagnóstico: ventanas de primer nivel de un proceso y errores recientes de aplicaciones.
function Show-Diagnostics([int]$processId) {
    Write-Host "--- ventanas del proceso $processId"
    foreach ($w in [Win]::TopLevel([uint32]$processId)) {
        $r = New-Object RECT; [Win]::GetWindowRect($w, [ref]$r) | Out-Null
        Write-Host ("  {0} '{1}' visible={2} ({3},{4})-({5},{6})" -f [Win]::Cls($w), [Win]::Text($w), [Win]::IsWindowVisible($w), $r.Left, $r.Top, $r.Right, $r.Bottom)
    }
    Write-Host "--- procesos de informe de errores"
    Get-Process -Name WerFault, WerFaultSecure -ErrorAction SilentlyContinue | Format-Table Id, ProcessName, MainWindowTitle | Out-String | Write-Host
    Write-Host "--- registro de eventos (errores de aplicación)"
    Get-WinEvent -FilterHashtable @{ LogName = 'Application'; Level = 2; StartTime = (Get-Date).AddMinutes(-10) } -ErrorAction SilentlyContinue |
        Select-Object -First 5 | ForEach-Object { Write-Host "[$($_.ProviderName)] $($_.Message)" }
}

# Arranca un ejecutable, espera y prueba su ventana. Devuelve el proceso.
function Start-App([string]$exe, [string]$label) {
    $dir = Split-Path $exe
    $p = Start-Process -FilePath $exe -WorkingDirectory $dir -PassThru -WindowStyle Minimized `
        -RedirectStandardOutput "$label-out.txt" -RedirectStandardError "$label-err.txt"
    Start-Sleep -Seconds 10
    Write-Host "=== $label : vivo=$(-not $p.HasExited) responde=$(if (-not $p.HasExited) { $p.Responding })"
    if ($p.HasExited) { Write-Host "código de salida: $($p.ExitCode) (0x{0:X})" -f $p.ExitCode }
    else { Show-Diagnostics $p.Id }
    return $p
}

# Clic en el centro del primer control visible de una clase (p. ej. "Edit").
function Click-Class([IntPtr]$h, [string]$class) {
    $c = Get-Controls $h | Where-Object { $_.Class -eq $class } | Select-Object -First 1
    if (-not $c) { Write-Host "no hay control de clase '$class'"; return $false }
    Click-At ($c.X + [int]($c.W / 2)) ($c.Y + [int]($c.H / 2))
    return $true
}

# Escribe texto con el teclado en el control que tenga el foco.
# Texto letra a letra y con pausas: cada cambio se guarda y vuelve a construir la pantalla, y una
# tecla que llega mientras tanto se pierde. Las teclas especiales ({END}, ^a) van tal cual.
function Send-Text([string]$text) {
    if ($text -match '[{}^%+~]') {
        [System.Windows.Forms.SendKeys]::SendWait($text)
    } else {
        foreach ($ch in $text.ToCharArray()) {
            $key = [string]$ch
            if ('()[]'.Contains($key)) { $key = "{$key}" }
            [System.Windows.Forms.SendKeys]::SendWait($key)
            Start-Sleep -Milliseconds 150
        }
    }
    Start-Sleep -Milliseconds 2000
}

# Captura y lista de controles con el mismo nombre.
function Snap([IntPtr]$h, [string]$name) { Save-Screenshot $name; Save-Controls $h $name }
