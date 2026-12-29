$root = [IO.Path]::GetFullPath($PSScriptRoot)
$port = 8000
$types = @{ '.html'='text/html; charset=utf-8'; '.json'='application/json'; '.js'='text/javascript'; '.css'='text/css'; '.png'='image/png'; '.ico'='image/x-icon' }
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
