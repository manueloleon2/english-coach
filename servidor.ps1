$root = [IO.Path]::GetFullPath($PSScriptRoot)
$port = 8000
$types = @{ '.html'='text/html; charset=utf-8'; '.json'='application/json'; '.js'='text/javascript'; '.css'='text/css'; '.png'='image/png'; '.ico'='image/x-icon' }
$repoBase = 'https://raw.githubusercontent.com/manueloleon2/english-coach/main/'
function Send-Json($c, $obj, $code) {
  $b = [Text.Encoding]::UTF8.GetBytes(($obj | ConvertTo-Json -Compress))
  $c.Response.StatusCode = $code
  $c.Response.ContentType = 'application/json; charset=utf-8'
  $c.Response.ContentLength64 = $b.Length
  $c.Response.OutputStream.Write($b, 0, $b.Length)
}
# Descarga de GitHub los archivos listados en version.json (solo .html e .ico) y reemplaza los actuales. Deja copia .bak del html.
function Update-App {
  [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
  $t = [DateTime]::UtcNow.Ticks
  $meta = (Invoke-WebRequest -UseBasicParsing -Uri ($repoBase + 'version.json?t=' + $t) -TimeoutSec 30).Content | ConvertFrom-Json
  $names = @($meta.files)
  if ($names.Count -eq 0) { $names = @('linguo_vox_lab.html') }
  $tmps = @()
  try {
    foreach ($n in $names) {
      if ($n -notmatch '^[A-Za-z0-9_\.-]+\.(html|ico)$') { throw "Archivo no permitido: $n" }
      $tmp = Join-Path $root ($n + '.nuevo')
      $tmps += $tmp
      Invoke-WebRequest -UseBasicParsing -Uri ($repoBase + $n + '?t=' + $t) -OutFile $tmp -TimeoutSec 120
      $len = (Get-Item -LiteralPath $tmp).Length
      if ($len -lt 1000) { throw "Descarga incompleta de $n" }
      if ($n -like '*.html') {
        $head = [IO.File]::ReadAllText($tmp)
        if ($head -notmatch 'Linguo Vox Lab' -or $head -notmatch 'APP_VERSION') { throw "El archivo $n no parece valido" }
      }
    }
    foreach ($n in $names) {
      $dest = Join-Path $root $n
      $tmp = Join-Path $root ($n + '.nuevo')
      if ((Test-Path -LiteralPath $dest) -and $n -like '*.html') { Copy-Item -LiteralPath $dest -Destination ($dest + '.bak') -Force }
      Move-Item -LiteralPath $tmp -Destination $dest -Force
    }
  } finally {
    foreach ($tmp in $tmps) { if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue } }
  }
  return @{ ok = $true; version = [string]$meta.version }
}
$l = New-Object System.Net.HttpListener
$l.Prefixes.Add("http://localhost:$port/")
try { $l.Start() } catch { Write-Host "No pude iniciar el servidor: $($_.Exception.Message)"; Write-Host "Si dice que el puerto esta en uso, cierra otras ventanas negras de este programa."; exit 1 }
Write-Host "Servidor listo en http://localhost:$port"
Write-Host "NO cierres esta ventana mientras uses la app."
$url = "http://localhost:$port/linguo_vox_lab.html"
$cands = @(
  "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
  "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
  "$env:LOCALAPPDATA\Google\Chrome\Application\chrome.exe",
  "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe",
  "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe"
)
$exe = $cands | Where-Object { $_ -and (Test-Path -LiteralPath $_) } | Select-Object -First 1
if ($exe) { Start-Process $exe -ArgumentList "--app=$url --window-size=1280,860" } else { Start-Process $url }
while ($l.IsListening) {
  $c = $l.GetContext()
  try {
    if ($c.Request.HttpMethod -eq 'POST' -and $c.Request.Url.AbsolutePath -eq '/__update') {
      if ($c.Request.Headers['X-Linguo'] -ne '1') { $c.Response.StatusCode = 403 }
      else {
        try { Send-Json $c (Update-App) 200 }
        catch { Send-Json $c @{ ok = $false; error = $_.Exception.Message } 500 }
      }
      $c.Response.Close()
      continue
    }
    $p = [Uri]::UnescapeDataString($c.Request.Url.AbsolutePath).TrimStart('/')
    if (-not $p) { $p = 'linguo_vox_lab.html' }
    $full = [IO.Path]::GetFullPath((Join-Path $root $p))
    $ext = [IO.Path]::GetExtension($full).ToLower()
    if ($full.StartsWith($root) -and $types.ContainsKey($ext) -and (Test-Path -LiteralPath $full -PathType Leaf)) {
      $bytes = [IO.File]::ReadAllBytes($full)
      $c.Response.ContentType = $types[$ext]
      $c.Response.ContentLength64 = $bytes.Length
      $c.Response.OutputStream.Write($bytes, 0, $bytes.Length)
    } else { $c.Response.StatusCode = 404 }
  } catch { $c.Response.StatusCode = 500 }
  $c.Response.Close()
}
