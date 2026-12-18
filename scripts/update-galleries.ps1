# Generates assets/gallery-manifest.json by scanning assets/img/galerias/<folder>/
# Run locally anytime you add or delete photos:
#   powershell -ExecutionPolicy Bypass -File scripts/update-galleries.ps1

$ErrorActionPreference = "Stop"
$repoRoot = Split-Path -Parent $PSScriptRoot
$galeriasDir = Join-Path $repoRoot "assets\img\galerias"
$outputFile = Join-Path $repoRoot "assets\gallery-manifest.json"
$validExts = @(".jpg", ".jpeg", ".png", ".webp", ".gif", ".avif")

if (-not (Test-Path $galeriasDir)) {
    throw "No existe la carpeta: $galeriasDir"
}

$galleries = [ordered]@{}
$folders = Get-ChildItem -Path $galeriasDir -Directory | Sort-Object Name

foreach ($folder in $folders) {
    $files = Get-ChildItem -Path $folder.FullName -File |
        Where-Object { $validExts -contains $_.Extension.ToLowerInvariant() } |
        Sort-Object { [regex]::Replace($_.Name, '\d+', { param($m) $m.Value.PadLeft(10, '0') }) }

    $paths = @()
    foreach ($f in $files) {
        $paths += "assets/img/galerias/$($folder.Name)/$($f.Name)"
    }
    $galleries[$folder.Name] = $paths
}

$manifest = [ordered]@{
    generatedAt = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
    galleries   = $galleries
}

$json = $manifest | ConvertTo-Json -Depth 4
[System.IO.File]::WriteAllText($outputFile, $json + "`n", [System.Text.UTF8Encoding]::new($false))
Write-Host "Manifest actualizado en: $outputFile"
