# Sábado Sombrio — servidor local
# Serve o estúdio em http://localhost:8765 só para este computador e abre o navegador.
# Se já estiver rodando, só abre o navegador.

$porta = 8765
$url   = "http://localhost:$porta/"
$raiz  = [IO.Path]::GetFullPath($PSScriptRoot).TrimEnd('\') + '\'

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add($url)
try { $listener.Start() } catch { Start-Process $url; exit }

Start-Process $url

$tipos = @{
  '.html' = 'text/html; charset=utf-8'; '.js' = 'text/javascript; charset=utf-8'
  '.css'  = 'text/css; charset=utf-8';  '.json' = 'application/json'
  '.png'  = 'image/png'; '.svg' = 'image/svg+xml'; '.ico' = 'image/x-icon'; '.mp4' = 'video/mp4'
}

while ($listener.IsListening) {
  try {
    $ctx = $listener.GetContext()
    $res = $ctx.Response
    $caminho = $ctx.Request.Url.AbsolutePath

    if ($caminho -eq '/__sair') { $res.Close(); break }
    if ($caminho -eq '/') { $caminho = '/index.html' }

    $arquivo = [IO.Path]::GetFullPath((Join-Path $raiz ([Uri]::UnescapeDataString($caminho).TrimStart('/') -replace '/', '\')))
    if ($arquivo.StartsWith($raiz, [StringComparison]::OrdinalIgnoreCase) -and (Test-Path -LiteralPath $arquivo -PathType Leaf) -and -not $arquivo.EndsWith('.ps1')) {
      $bytes = [IO.File]::ReadAllBytes($arquivo)
      $tipo = $tipos[[IO.Path]::GetExtension($arquivo).ToLower()]
      if (-not $tipo) { $tipo = 'application/octet-stream' }
      $res.ContentType = $tipo
      $res.Headers.Add('Cache-Control', 'no-cache')
      $res.ContentLength64 = $bytes.Length
      $res.OutputStream.Write($bytes, 0, $bytes.Length)
    } else {
      $res.StatusCode = 404
    }
    $res.Close()
  } catch { }
}
$listener.Stop()
