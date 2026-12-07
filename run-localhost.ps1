$ErrorActionPreference = "Stop"

$root = [System.IO.Path]::GetFullPath($PSScriptRoot)
$rootPrefix = $root.TrimEnd([System.IO.Path]::DirectorySeparatorChar) + [System.IO.Path]::DirectorySeparatorChar
$allowedPaths = @(
  "index.html",
  "style.css",
  "dark.css",
  "dark-fixes.css",
  "manifest.json",
  "sw.js",
  "edusched-database.sqlite",
  "icons/icon-192.png",
  "icons/icon-512.png"
)
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:5501/")

try {
  $listener.Start()
} catch {
  Write-Error "Could not start ATLAS at http://localhost:5501/. Check whether port 5501 is already in use, then try again. $($_.Exception.Message)"
  exit 1
}

Write-Host "ATLAS is running at http://localhost:5501/"
Write-Host "Keep this window open while using ATLAS. Press Ctrl+C to stop the server."
Start-Process "http://localhost:5501/"

while ($listener.IsListening) {
  try {
    $context = $listener.GetContext()
  } catch {
    break
  }

  try {
    if ($context.Request.HttpMethod -ne "GET" -and $context.Request.HttpMethod -ne "HEAD") {
      $context.Response.StatusCode = 405
      $context.Response.Close()
      continue
    }

    $relativePath = [System.Uri]::UnescapeDataString($context.Request.Url.AbsolutePath.TrimStart("/"))
    if ([string]::IsNullOrWhiteSpace($relativePath)) {
      $relativePath = "index.html"
    }
    $requestPath = $relativePath.Replace("\", "/")
    if (-not (($allowedPaths -contains $requestPath) -or ($requestPath -match '^icons/[A-Za-z0-9_.-]+\.(png|ico)$') -or ($requestPath -match '^js/[A-Za-z0-9_.-]+\.js$'))) {
      $context.Response.StatusCode = 404
      $context.Response.Close()
      continue
    }

    $filePath = [System.IO.Path]::GetFullPath([System.IO.Path]::Combine($root, $relativePath))
    if (-not $filePath.StartsWith($rootPrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
      $context.Response.StatusCode = 404
      $context.Response.Close()
      continue
    }
    if (-not [System.IO.File]::Exists($filePath)) {
      $context.Response.StatusCode = 404
      $context.Response.Close()
      continue
    }

    $extension = [System.IO.Path]::GetExtension($filePath).ToLowerInvariant()
    switch ($extension) {
      ".html" { $context.Response.ContentType = "text/html; charset=utf-8" }
      ".css"  { $context.Response.ContentType = "text/css; charset=utf-8" }
      ".js"   { $context.Response.ContentType = "application/javascript; charset=utf-8" }
      ".json" { $context.Response.ContentType = "application/json; charset=utf-8" }
      ".sql"  { $context.Response.ContentType = "application/sql; charset=utf-8" }
      ".sqlite" { $context.Response.ContentType = "application/vnd.sqlite3" }
      ".db"   { $context.Response.ContentType = "application/vnd.sqlite3" }
      ".png"  { $context.Response.ContentType = "image/png" }
      ".jpg"  { $context.Response.ContentType = "image/jpeg" }
      ".jpeg" { $context.Response.ContentType = "image/jpeg" }
      ".svg"  { $context.Response.ContentType = "image/svg+xml" }
      ".ico"  { $context.Response.ContentType = "image/x-icon" }
      ".webmanifest" { $context.Response.ContentType = "application/manifest+json" }
      default { $context.Response.ContentType = "application/octet-stream" }
    }

    $context.Response.Headers["Cache-Control"] = "no-cache"
    $bytes = [System.IO.File]::ReadAllBytes($filePath)
    $context.Response.ContentLength64 = $bytes.Length
    if ($context.Request.HttpMethod -eq "GET") {
      $context.Response.OutputStream.Write($bytes, 0, $bytes.Length)
    }
    $context.Response.Close()
  } catch {
    Write-Warning "Request failed: $($_.Exception.Message)"
    try { $context.Response.StatusCode = 500; $context.Response.Close() } catch {}
  }
}

$listener.Close()
