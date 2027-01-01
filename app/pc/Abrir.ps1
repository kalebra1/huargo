# Abre HUARGO una sola vez: si ya hay alguna ventana suya abierta, la cierra y abre la nueva.
$D = Split-Path -Parent $MyInvocation.MyCommand.Path
$html = Join-Path $D 'AyudanteARK.html'
# Si en el escritorio hay guardada una version mas nueva, la pone antes de abrir (no hace falta instalar a mano).
function Leer-Version($f) {
  try { $m = [regex]::Match([IO.File]::ReadAllText($f), '(\d+)/(\d+)/(\d+)\s+(\d+):(\d+)')
    if ($m.Success) { return [long]($m.Groups[3].Value + $m.Groups[2].Value + $m.Groups[1].Value + $m.Groups[4].Value + $m.Groups[5].Value) } } catch {}
  return [long]0
}
# Sale de la carpeta desde la que lo han abierto (si no, Windows no deja cambiarle el nombre).
try { Set-Location -LiteralPath $D; [Environment]::CurrentDirectory = $D } catch {}
# Pasa todo al nombre HUARGO (carpeta del escritorio, subcarpetas, iconos). Solo cambia nombres; lo repetido va a la Papelera.
function Nota($m) { try { Add-Content -LiteralPath (Join-Path $D 'registro.txt') ((Get-Date -Format 'dd/MM/yyyy HH:mm') + '  ' + $m) -Encoding UTF8 } catch {} }
function Pasar($de, $a) {
  if (-not (Test-Path -LiteralPath $a)) { try { [IO.Directory]::Move($de, $a); return } catch {}; New-Item -ItemType Directory -Path $a -Force | Out-Null }
  foreach ($x in @(Get-ChildItem -LiteralPath $de -Force)) {
    $nom = $x.Name; if ($nombres[$nom]) { $nom = $nombres[$nom] }
    $z = Join-Path $a $nom
    if ($x.PSIsContainer) { Pasar $x.FullName $z } elseif (-not (Test-Path -LiteralPath $z)) { try { [IO.File]::Move($x.FullName, $z) } catch { Nota ($x.FullName + ' : ' + $_.Exception.Message) } }
  }
  if (@(Get-ChildItem -LiteralPath $de -Force).Count -eq 0) { try { [IO.Directory]::Delete($de) } catch { try { (Get-Item -LiteralPath $de -Force).Attributes = 'Directory, Hidden' } catch {} } }
  elseif (-not (Get-ChildItem -LiteralPath $de -Recurse -Force -File)) { try { (Get-Item -LiteralPath $de -Force).Attributes = 'Directory, Hidden' } catch {} }
}
$nombres = @{ '1 Internet' = 'HUARGO Internet'; '2 Este ordenador (instalada)' = 'HUARGO PC'; '3 Mi copia (la mia, editable)' = 'HUARGO Mi copia'; '4 Para un amigo (bloqueada)' = 'HUARGO Amigo'; '5 Discord' = 'HUARGO Discord'; '6 Movil' = 'HUARGO Movil'; '_descargas' = 'HUARGO Descargas'; '_herramientas (no tocar)' = 'HUARGO Herramientas (no tocar)' }
function Cambiar($dir, $viejo, $nuevo) {
  $v = Join-Path $dir $viejo; $n = Join-Path $dir $nuevo
  if (-not (Test-Path -LiteralPath $v)) { return }
  if (Test-Path -LiteralPath $n) {
    if ((Test-Path -LiteralPath $v -PathType Leaf) -and (Test-Path -LiteralPath $n -PathType Leaf)) {
      try { Add-Type -AssemblyName Microsoft.VisualBasic; [Microsoft.VisualBasic.FileIO.FileSystem]::DeleteFile($v, 'OnlyErrorDialogs', 'SendToRecycleBin') } catch {}
    }
    return
  }
  for ($i = 0; $i -lt 3; $i++) { try { Rename-Item -LiteralPath $v -NewName $nuevo -ErrorAction Stop; return } catch { if ($i -eq 2) { Nota ($viejo + ' : ' + $_.Exception.Message) }; Start-Sleep -Milliseconds 400 } }
}
function PasarAHuargo {
try {
  $esc = [Environment]::GetFolderPath('Desktop'); $sitios = @($esc, [Environment]::GetFolderPath('Programs'), [Environment]::GetFolderPath('Startup'))
  if ($env:AYUDANTE_ESCRITORIO) { $esc = $env:AYUDANTE_ESCRITORIO; $sitios = @($esc) }
  $viejaRuta = Join-Path $esc 'Ayudante de ARK'
  Cambiar $esc 'Ayudante de ARK' 'HUARGO'
  $h = Join-Path $esc 'HUARGO'
  # si Windows no deja cambiarle el nombre (algo la esta usando), pasa lo de dentro a una carpeta nueva y quita la vieja solo si queda vacia
  if (Test-Path -LiteralPath $viejaRuta -PathType Container) {
    Pasar $viejaRuta $h
  }
  if (Test-Path -LiteralPath $h -PathType Container) {
    $sub = @(@('1 Internet','HUARGO Internet'), @('2 Este ordenador (instalada)','HUARGO PC'), @('3 Mi copia (la mia, editable)','HUARGO Mi copia'), @('4 Para un amigo (bloqueada)','HUARGO Amigo'), @('5 Discord','HUARGO Discord'), @('6 Movil','HUARGO Movil'), @('_descargas','HUARGO Descargas'), @('_herramientas (no tocar)','HUARGO Herramientas (no tocar)'),
      @('Imagenes del Ayudante de ARK.zip','HUARGO Imagenes.zip'), @('LEEME primero.txt','HUARGO LEEME primero.txt'), @('RESUMEN COMPLETO ARK.md','HUARGO RESUMEN COMPLETO.md'), @('RESUMEN para seguir en otro chat.txt','HUARGO RESUMEN para seguir en otro chat.txt'))
    foreach ($s in $sub) { Cambiar $h $s[0] $s[1] }
    $pc = Join-Path $h 'HUARGO PC'
    Cambiar (Join-Path $h 'HUARGO Internet') 'Ayudante de ARK online.url' 'HUARGO online.url'
    Cambiar (Join-Path $pc 'Archivos') 'AyudanteARK.html' 'HUARGO.html'
    Cambiar (Join-Path $pc 'Archivos') 'AyudanteARK.ico' 'HUARGO.ico'
    Cambiar (Join-Path $h 'HUARGO Movil') 'Ayudante de ARK online.url' 'HUARGO online.url'
    Cambiar $pc 'Abrir Ayudante de ARK.lnk' 'Abrir HUARGO.lnk'
    Cambiar $pc 'Instalar o actualizar Ayudante de ARK.lnk' 'Instalar o actualizar HUARGO.lnk'
    Cambiar $pc 'Instalar Ayudante de ARK.cmd' 'Instalar HUARGO.cmd'
    Cambiar $pc 'Desinstalar Ayudante de ARK.cmd' 'Desinstalar HUARGO.cmd'
    Cambiar (Join-Path $h 'HUARGO Amigo') 'Ayudante de ARK.zip' 'HUARGO.zip'
    Cambiar (Join-Path $h 'HUARGO Movil') 'AyudanteARK.html' 'HUARGO movil.html'
  }
  foreach ($q in $sitios) { if ($q) { Cambiar $q 'Ayudante de ARK.lnk' 'HUARGO.lnk'; Cambiar $q 'Ayudante de ARK (mi copia).lnk' 'HUARGO (mi copia).lnk' } }
  # accesos directos que apuntaban a la carpeta con el nombre antiguo
  try {
    $w = New-Object -ComObject WScript.Shell
    $donde = @($sitios) + @((Join-Path $h 'HUARGO PC'), (Join-Path $h 'HUARGO Mi copia'), (Join-Path $h 'HUARGO Interno (no borrar)\HUARGO Mi copia'), (Join-Path $h 'HUARGO Discord'))
    # (28/12/2026) Mi copia, Herramientas y Descargas estan ahora dentro de HUARGO Interno (no borrar)
    $mv = Join-Path $h 'HUARGO Mi copia'; $mn = Join-Path $h 'HUARGO Interno (no borrar)\HUARGO Mi copia'
    if ((Test-Path -LiteralPath $mn) -and -not (Test-Path -LiteralPath $mv)) { foreach ($q in $donde) { if ($q -and (Test-Path -LiteralPath $q)) { foreach ($f in Get-ChildItem -LiteralPath $q -Filter '*.lnk' -File) {
      $s = $w.CreateShortcut($f.FullName); $u1 = $mv.Replace('\','/').Replace(' ','%20'); $u2 = $mn.Replace('\','/').Replace(' ','%20')
      if (($s.TargetPath + '|' + $s.Arguments + '|' + $s.WorkingDirectory + '|' + $s.IconLocation).IndexOf($mv) -lt 0 -and $s.Arguments.IndexOf($u1) -lt 0) { continue }
      $s.TargetPath = $s.TargetPath.Replace($mv, $mn); $s.Arguments = $s.Arguments.Replace($mv, $mn).Replace($u1, $u2); $s.WorkingDirectory = $s.WorkingDirectory.Replace($mv, $mn); $s.IconLocation = $s.IconLocation.Replace($mv, $mn); $s.Save()
    } } } }
    $par = @(@($viejaRuta, $h), @('2 Este ordenador (instalada)','HUARGO PC'), @('3 Mi copia (la mia, editable)','HUARGO Mi copia'), @('5 Discord','HUARGO Discord'), @('Instalar Ayudante de ARK.cmd','Instalar HUARGO.cmd'))
    foreach ($q in $donde) { if ($q -and (Test-Path -LiteralPath $q)) { foreach ($f in Get-ChildItem -LiteralPath $q -Filter '*.lnk' -File) {
      $s = $w.CreateShortcut($f.FullName)
      if (($s.TargetPath + $s.Arguments + $s.WorkingDirectory + $s.IconLocation).IndexOf($viejaRuta + '\') -lt 0 -and $s.WorkingDirectory -ne $viejaRuta) { if ($s.Description -like '*Ayudante de ARK*') { $s.Description = $s.Description.Replace('Ayudante de ARK','HUARGO'); $s.Save() }; continue }
      $t = $s.TargetPath; $a = $s.Arguments; $d2 = $s.WorkingDirectory; $ic = $s.IconLocation
      foreach ($p in $par) { $t = $t.Replace($p[0], $p[1]); $a = $a.Replace($p[0], $p[1]); $d2 = $d2.Replace($p[0], $p[1]); $ic = $ic.Replace($p[0], $p[1]) }
      $s.TargetPath = $t; $s.Arguments = $a; $s.WorkingDirectory = $d2; $s.IconLocation = $ic; $s.Description = $s.Description.Replace('Ayudante de ARK','HUARGO'); $s.Save()
    } } }
  } catch {}
} catch {}
}
PasarAHuargo
try {
  $esc = [Environment]::GetFolderPath('Desktop')
  if ($env:AYUDANTE_ESCRITORIO) { $esc = $env:AYUDANTE_ESCRITORIO }
  $base = Join-Path $esc 'HUARGO'; if (-not (Test-Path -LiteralPath $base)) { $base = Join-Path $esc 'Apps creadas\HUARGO' }
  $src = Join-Path (Join-Path $base 'HUARGO PC') 'Archivos'
  $nuevo = Join-Path $src 'HUARGO.html'
  if (($src -ne $D) -and (Test-Path -LiteralPath $nuevo) -and ((Leer-Version (Join-Path $src 'version.js')) -gt (Leer-Version (Join-Path $D 'version.js')))) {
    if ((Get-Item -LiteralPath $nuevo).Length -gt 5000000) {
      if (Test-Path -LiteralPath $html) { (Get-Item -LiteralPath $html).IsReadOnly = $false }
      foreach ($f in 'AyudanteARK.ico','lector.js','pintar.js','propietario.js','Abrir.ps1','AyudanteARK.html') {
        $o = Join-Path $src ($f -replace '^AyudanteARK\.', 'HUARGO.')
        if (Test-Path -LiteralPath $o) { Copy-Item -LiteralPath $o -Destination (Join-Path $D $f) -Force -ErrorAction Stop }
      }
      $mm = Join-Path $src 'm'; if (Test-Path -LiteralPath $mm) { New-Item -ItemType Directory -Force -Path (Join-Path $D 'm') | Out-Null; Copy-Item -Path (Join-Path $mm '*.js') -Destination (Join-Path $D 'm') -Force }
      $img = Join-Path $base 'HUARGO Interno (no borrar)\HUARGO Mi copia\imagenes\dosier'
      if (Test-Path -LiteralPath $img) {
        $dd = Join-Path (Join-Path $D 'imagenes') 'dosier'
        New-Item -ItemType Directory -Force -Path $dd | Out-Null
        Get-ChildItem -LiteralPath $img -File | Where-Object { -not (Test-Path -LiteralPath (Join-Path $dd $_.Name)) } | Copy-Item -Destination $dd
      }
      Copy-Item -LiteralPath (Join-Path $src 'version.js') -Destination (Join-Path $D 'version.js') -Force -ErrorAction Stop
    }
  }
} catch {}
# Icono nuevo (el lobo): va en un archivo con otro nombre para que Windows no siga ensenando el antiguo, que guarda en memoria.
function Poner-Icono {
  try {
    $viejo = Join-Path $D 'AyudanteARK.ico'; $ico = Join-Path $D 'HUARGO.ico'
    if (-not (Test-Path -LiteralPath $viejo)) { return }
    $hay = $false
    if (-not (Test-Path -LiteralPath $ico) -or ((Get-Item -LiteralPath $ico).Length -ne (Get-Item -LiteralPath $viejo).Length)) { Copy-Item -LiteralPath $viejo -Destination $ico -Force; $hay = $true }
    $ws = New-Object -ComObject WScript.Shell
    $escr = [Environment]::GetFolderPath('Desktop')
    if ($env:AYUDANTE_ESCRITORIO) { $escr = $env:AYUDANTE_ESCRITORIO }
    $donde = @($escr, [Environment]::GetFolderPath('Programs'), (Join-Path (Join-Path $escr 'HUARGO') 'HUARGO PC'), (Join-Path $escr 'Apps creadas\HUARGO\HUARGO PC'), (Join-Path $env:APPDATA 'Microsoft\Internet Explorer\Quick Launch\User Pinned\TaskBar'))
    foreach ($q in $donde) { if ($q -and (Test-Path -LiteralPath $q)) { foreach ($f in @(Get-ChildItem -LiteralPath $q -Filter '*HUARGO*.lnk' -File)) {
      try { $s = $ws.CreateShortcut($f.FullName); if ($s.IconLocation -notlike ($ico + '*')) { $s.IconLocation = $ico; $s.Save(); $hay = $true } } catch { Nota ($f.FullName + ' : ' + $_.Exception.Message) }
    } } }
    if ($hay) { Nota 'Icono nuevo puesto'; Add-Type -Namespace Huargo -Name Icono -MemberDefinition '[DllImport("shell32.dll")] public static extern void SHChangeNotify(int e, uint f, IntPtr a, IntPtr b);'; [Huargo.Icono]::SHChangeNotify(0x08000000, 0, [IntPtr]::Zero, [IntPtr]::Zero) }
  } catch { Nota ('Icono: ' + $_.Exception.Message) }
}
Poner-Icono
# ---------- Actualizacion por internet (GitHub): se hace despues de abrir, sin molestar ----------
# Baja solo lo que ha cambiado, comprueba que es de Kalebra (firma y huella) y lo pone. La ventana abierta se recarga sola al cambiar version.js.
function Huella($f) { $h = [Security.Cryptography.SHA256]::Create(); $s = [IO.File]::OpenRead($f); try { return ([BitConverter]::ToString($h.ComputeHash($s)) -replace '-', '').ToLower() } finally { $s.Close() } }
function Actualizar-Internet {
  $web = 'https://raw.githubusercontent.com/kalebra1/huargo/main/app/'; if ($env:HUARGO_WEB) { $web = $env:HUARGO_WEB }
  $tmp = Join-Path $D '_nueva'; $av = Join-Path $D 'bajando.js'
  try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    $c = New-Object Net.WebClient; $t = [DateTime]::Now.Ticks
    $l = $c.DownloadData($web + 'lista.txt?t=' + $t); $g = $c.DownloadData($web + 'lista.sig?t=' + $t)
    $rsa = New-Object Security.Cryptography.RSACryptoServiceProvider
    $rsa.FromXmlString('<RSAKeyValue><Modulus>qszvz5edqeukEIYFpoNi1iOBmfsZ3Oz17NHmFVBFVgr5eW3KuMS2yWqncT1pNZbA37M4UpAP7uGYeOOsXoNi0Lcs87wm9RbEUwVKvHxnC7/H+Y+XL2Q4Lc+y1n1XTvCGCdjM6WdCSS8R7SJUw1sE/u+PydxJ5pgEcFbrGUqrVlJbaqW9127OfqmxUt90k4j1cQcPhE8nNwwkB4BqfJqY/r0rOgac7j5QZT3HKVq38/M+Ft6tamhhM66jNBKUcaYIjC7+jmS8pZGwRRBYawmTRQ5o96YOY2JswC8UwKvcrACccmL+OyjCnB5ckZFNKfumPyjDPJINxDbdyzF/jb3gctE5T//1OmdhMWQSSkay9I7eNlI1PBXsUuijH3IofrhrgQR+dsLdKKCI+eHx6eoHU494XJLoK1H4oVSbKWHgtUz4sRM/bOqNCpE9DDMz27av4Uz8IErzSie322UgUG4CxXwFlckwLb36LnOGfSK9LIuVouAmADluuvX+Y1r97dqJ</Modulus><Exponent>AQAB</Exponent></RSAKeyValue>')
    if (-not $rsa.VerifyData($l, 'SHA256', $g)) { Nota 'Actualizacion: la firma no es buena, no se toca nada'; return }
    $lin = [Text.Encoding]::UTF8.GetString($l) -split "`n"; $n = [long]$lin[0]
    $m = [regex]::Match([IO.File]::ReadAllText((Join-Path $D 'version.js')), '(\d+)/(\d+)/(\d+)\s+(\d+):(\d+)'); $y = [long]0
    if ($m.Success) { $y = ([long]$m.Groups[3].Value - 2025) * 100000000 + [long]($m.Groups[2].Value + $m.Groups[1].Value + $m.Groups[4].Value + $m.Groups[5].Value) }
    $lf = Join-Path $D 'lista.txt'
    if ($n -le $y) { return }
    if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp -Recurse -Force }
    New-Item -ItemType Directory -Path $tmp -Force | Out-Null
    $poner = @(); $faltan = @()
    foreach ($x in $lin[1..($lin.Count - 1)]) {
      $p = $x.Trim() -split ' ', 3; if ($p.Count -lt 3) { continue }
      $r = $p[2]; if ($r -eq 'propietario.js') { continue }; if ($r.Contains('..') -or $r.Contains(':')) { throw 'ruta' }
      $a = switch ($r) { 'index.html' { 'AyudanteARK.html' } 'pc/Abrir.ps1' { 'Abrir.ps1' } 'pc/HUARGO.ico' { 'AyudanteARK.ico' } default { $r } }
      $f = Join-Path $D $a; if ((Test-Path -LiteralPath $f) -and (Huella $f) -eq $p[0]) { continue }; $faltan += ,@($p[0], $r, $a)
    }
    foreach ($q in $faltan) {
      $p = @($q[0]); $r = $q[1]; $a = $q[2]
      # la ventana abierta lee esto para avisar de que se esta bajando
      try { [IO.File]::WriteAllText($av, ('window.KR_BAJA=[{0},{1},{2}];' -f $poner.Count, $faltan.Count, [DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds())) } catch {}
      $o = Join-Path $tmp $a; New-Item -ItemType Directory -Force -Path (Split-Path -Parent $o) | Out-Null
      if ($r -eq 'index.html') {
        $c.DownloadFile($web + $r + '.gz?h=' + $p[0], $o + '.gz'); $e = [IO.File]::OpenRead($o + '.gz'); $s = [IO.File]::Create($o); $u = New-Object IO.Compression.GZipStream($e, [IO.Compression.CompressionMode]::Decompress)
        try { $u.CopyTo($s) } finally { $u.Close(); $s.Close(); $e.Close() }; Remove-Item -LiteralPath ($o + '.gz') -Force
      } else { $c.DownloadFile($web + $r + '?h=' + $p[0], $o) }
      if ((Huella $o) -ne $p[0]) { throw ('huella ' + $r) }
      $poner += $a
    }
    # version.js va lo ultimo: es lo que avisa a la ventana abierta
    foreach ($a in @($poner | Where-Object { $_ -ne 'version.js' }) + @($poner | Where-Object { $_ -eq 'version.js' })) {
      $f = Join-Path $D $a; New-Item -ItemType Directory -Force -Path (Split-Path -Parent $f) | Out-Null; $fijo = $false
      if (Test-Path -LiteralPath $f) { $i = Get-Item -LiteralPath $f -Force; $fijo = $i.IsReadOnly; $i.IsReadOnly = $false }
      Copy-Item -LiteralPath (Join-Path $tmp $a) -Destination $f -Force -ErrorAction Stop; if ($fijo) { (Get-Item -LiteralPath $f).IsReadOnly = $true }
    }
    [IO.File]::WriteAllBytes($lf, $l)
    Get-ChildItem -LiteralPath $D -Filter 'musica*.js' -File | Remove-Item -Force -ErrorAction SilentlyContinue
    Nota ('Actualizado por internet: ' + $poner.Count + ' archivos')
  } catch { Nota ('Actualizacion: ' + $_.Exception.Message) }
  finally { Remove-Item -LiteralPath $av -Force -ErrorAction SilentlyContinue; if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue } }
}
if ($env:AYUDANTE_PRUEBA) { if ($env:HUARGO_WEB) { Actualizar-Internet }; exit }
Add-Type -TypeDefinition @"
using System; using System.Text; using System.Collections.Generic; using System.Runtime.InteropServices;
public class AyudanteVentanas {
  public delegate bool EP(IntPtr h, IntPtr l);
  [DllImport("user32.dll")] static extern bool EnumWindows(EP f, IntPtr l);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint p);
  [DllImport("user32.dll")] public static extern bool PostMessage(IntPtr h, uint m, IntPtr w, IntPtr l);
  public static List<IntPtr> Buscar() {
    var r = new List<IntPtr>();
    EnumWindows((h, l) => {
      var sb = new StringBuilder(300); GetWindowText(h, sb, 300); string t = sb.ToString();
      if ((t.StartsWith("Ayudante de ARK") || t.StartsWith("HUARGO")) && !t.Contains(" - ")) {
        uint pid; GetWindowThreadProcessId(h, out pid);
        try { string n = System.Diagnostics.Process.GetProcessById((int)pid).ProcessName.ToLower();
              if (n == "chrome" || n == "msedge") r.Add(h); } catch {}
      }
      return true; }, IntPtr.Zero);
    return r;
  }
}
"@
$v = [AyudanteVentanas]::Buscar()
foreach ($h in $v) { [void][AyudanteVentanas]::PostMessage($h, 0x10, [IntPtr]::Zero, [IntPtr]::Zero) }
if ($v.Count) { Start-Sleep -Milliseconds 900 }
# lo que la ventana abierta tuviera cogido ya se puede mover
if (Test-Path -LiteralPath (Join-Path ([Environment]::GetFolderPath('Desktop')) 'Ayudante de ARK') -PathType Container) { Start-Sleep -Seconds 3; PasarAHuargo }
$cands = @(
  "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
  "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
  "$env:LOCALAPPDATA\Google\Chrome\Application\chrome.exe",
  "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe",
  "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe"
)
$nav = $cands | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1
$url = "file:///" + (($html -replace '\\','/') -replace ' ','%20')
if ($nav) { Start-Process -FilePath $nav -ArgumentList "--app=`"$url`"" } else { Start-Process -FilePath $html }
$mx = New-Object Threading.Mutex($false, 'HuargoActualiza')
if ($mx.WaitOne(0)) { try { Start-Sleep -Seconds 6; Actualizar-Internet } finally { $mx.ReleaseMutex() } }
