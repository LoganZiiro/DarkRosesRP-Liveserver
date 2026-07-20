<#
  Baut ein sauberes Verkaufs-Zip fuer den FiveM-Asset-Upload (Keymaster/Tebex Escrow).

  Der Cfx.re-Upload bricht mit "asset contains more than 10000 files" ab, weil
  web/node_modules (npm-Abhaengigkeiten fuer den Vite/React-Build) mit hochgeladen
  wird. Der Kunde braucht node_modules nie - die Resource laedt zur Laufzeit nur
  web/dist (siehe fxmanifest.lua ui_page/files). Ebenso unnoetig: web/src (React-
  Quellcode), web/public (Build-Input) und die Build-Tooling-Dateien (vite/tailwind/
  postcss/tsconfig/package.json). Dieses Skript kopiert nur das, was der Kunde
  wirklich braucht, in einen sauberen Ordner und packt ihn als Zip - fertig zum
  Hochladen, ohne dass der Kunde je npm install/build ausfuehren muss.

  Nutzung:  .\package-release.ps1
  Ergebnis: ..\Homelands_Phone.zip (eine Ebene ueber diesem Projektordner)
#>

param(
    [string]$FolderName = "Homelands_Phone"
)

$ErrorActionPreference = "Stop"

$SourceDir  = $PSScriptRoot
$ParentDir  = Split-Path $SourceDir -Parent
$StagingDir = Join-Path $env:TEMP "release_staging_$FolderName"
$OutputZip  = Join-Path $ParentDir "$FolderName.zip"

if (Test-Path $StagingDir) { Remove-Item $StagingDir -Recurse -Force }
$StagedResource = Join-Path $StagingDir $FolderName
New-Item -ItemType Directory -Path $StagedResource | Out-Null

$excludeDirs = @(
    (Join-Path $SourceDir "web\node_modules"),
    (Join-Path $SourceDir "web\src"),
    (Join-Path $SourceDir "web\public"),
    (Join-Path $SourceDir ".git"),
    (Join-Path $SourceDir ".claude")
)
$excludeFiles = @(
    "package.json", "package-lock.json", "postcss.config.js",
    "tailwind.config.js", "tsconfig.json", "vite.config.ts",
    "index.html", ".gitignore"
) | ForEach-Object { Join-Path $SourceDir "web\$_" }
$excludeFiles += (Join-Path $SourceDir "package-release.ps1")

Write-Host "Kopiere benoetigte Dateien nach $StagedResource ..."
robocopy $SourceDir $StagedResource /E /XD $excludeDirs /XF $excludeFiles /NFL /NDL /NJH /NJS /NP | Out-Null

$fileCount = (Get-ChildItem -Path $StagedResource -Recurse -File).Count
Write-Host "Dateien im Release: $fileCount"

if (Test-Path $OutputZip) { Remove-Item $OutputZip -Force }
Compress-Archive -Path $StagedResource -DestinationPath $OutputZip -CompressionLevel Optimal

Remove-Item $StagingDir -Recurse -Force

Write-Host "Fertig: $OutputZip"
