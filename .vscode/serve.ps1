$ErrorActionPreference = 'Stop'
$root = (Get-Item -LiteralPath "$PSScriptRoot\..").FullName + '\'
$types = @{
    '.html' = 'text/html; charset=utf-8'; '.css' = 'text/css'; '.js' = 'text/javascript'
    '.svg' = 'image/svg+xml'; '.png' = 'image/png'; '.jpg' = 'image/jpeg'
    '.jpeg' = 'image/jpeg'; '.webp' = 'image/webp'; '.pdf' = 'application/pdf'
    '.xml' = 'application/xml'; '.txt' = 'text/plain'; '.woff2' = 'font/woff2'
}
$server = New-Object System.Net.HttpListener
$server.Prefixes.Add('http://127.0.0.1:8000/')
$server.Start()
try {
    while ($server.IsListening) {
        $context = $server.GetContext()
        $request = $context.Request
        $response = $context.Response
        try {
            if ($request.HttpMethod -notin 'GET', 'HEAD') {
                $response.StatusCode = 405
                continue
            }
            $relative = [Uri]::UnescapeDataString($request.Url.AbsolutePath).TrimStart('/')
            if ($relative -match '(^|/)\.|[\\:*?"<>|\x00-\x1f]') {
                $response.StatusCode = 404
                continue
            }
            $path = $root + $relative.Replace('/', '\')
            if ([IO.Directory]::Exists($path)) {
                if (!$request.Url.AbsolutePath.EndsWith('/')) {
                    $response.Redirect($request.Url.AbsolutePath + '/' + $request.Url.Query)
                    continue
                }
                $path = Join-Path $path 'index.html'
            }
            if (![IO.File]::Exists($path)) {
                $response.StatusCode = 404
                continue
            }
            $response.ContentType = $types[[IO.Path]::GetExtension($path)]
            $file = [IO.File]::OpenRead($path)
            try {
                $response.ContentLength64 = $file.Length
                if ($request.HttpMethod -eq 'GET') { $file.CopyTo($response.OutputStream) }
            } finally { $file.Dispose() }
        } catch {
            Write-Warning $_
            $response.StatusCode = 500
        } finally { $response.Close() }
    }
} finally { $server.Close() }
