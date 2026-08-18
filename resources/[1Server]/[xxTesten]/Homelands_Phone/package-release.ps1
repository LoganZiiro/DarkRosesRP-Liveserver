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
    [string]$FolderName = "Homelands_Phone",
    [switch]$NoPause
)

$ErrorActionPreference = "Stop"
$exitCode = 0

try {
    $SourceDir  = $PSScriptRoot
    $ParentDir  = Split-Path $SourceDir -Parent
    $StagingDir = Join-Path $env:TEMP "release_staging_$FolderName"
    $OutputZip  = Join-Path $ParentDir "$FolderName.zip"

    if (Test-Path -LiteralPath $StagingDir) { Remove-Item -LiteralPath $StagingDir -Recurse -Force }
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
    $excludeFiles += (Join-Path $SourceDir "package-release.cmd")

    Write-Host "Kopiere benoetigte Dateien nach $StagedResource ..."
    robocopy $SourceDir $StagedResource /E /XD $excludeDirs /XF $excludeFiles /NFL /NDL /NJH /NJS /NP | Out-Null
    if ($LASTEXITCODE -ge 8) {
        throw "robocopy ist mit Exit-Code $LASTEXITCODE fehlgeschlagen."
    }

    $fileCount = (Get-ChildItem -LiteralPath $StagedResource -Recurse -File).Count
    Write-Host "Dateien im Release: $fileCount"

    if (Test-Path -LiteralPath $OutputZip) { Remove-Item -LiteralPath $OutputZip -Force }

    # Weder Compress-Archive noch ZipFile.CreateFromDirectory eignen sich hier:
    # - Compress-Archive scheitert an eckigen Klammern im Pfad (z.B. "[1Server]"),
    #   weil es Zielpfade intern per Wildcard aufloest.
    # - Beide speichern Eintraege unter .NET Framework mit Backslash ("\") statt
    #   Slash ("/") als Trenner. Der Cfx.re-Asset-Validator erkennt dadurch keine
    #   Ordnerstruktur und meldet "no resources found". Deshalb Eintraege manuell
    #   mit erzwungenem "/" bauen.
    Add-Type -AssemblyName System.IO.Compression
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $baseLen = $StagingDir.TrimEnd('\').Length + 1
    $zipStream = [System.IO.File]::Open($OutputZip, [System.IO.FileMode]::CreateNew)
    try {
        $archive = New-Object System.IO.Compression.ZipArchive($zipStream, [System.IO.Compression.ZipArchiveMode]::Create)
        try {
            Get-ChildItem -LiteralPath $StagedResource -Recurse -File | ForEach-Object {
                $relativePath = $_.FullName.Substring($baseLen) -replace '\\', '/'
                [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
                    $archive, $_.FullName, $relativePath, [System.IO.Compression.CompressionLevel]::Optimal
                ) | Out-Null
            }
        }
        finally {
            $archive.Dispose()
        }
    }
    finally {
        $zipStream.Dispose()
    }

    Remove-Item -LiteralPath $StagingDir -Recurse -Force

    Write-Host "Fertig: $OutputZip" -ForegroundColor Green
}
catch {
    $exitCode = 1
    Write-Host ""
    Write-Host "FEHLER: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host $_.ScriptStackTrace -ForegroundColor DarkRed
}
finally {
    if (-not $NoPause) {
        Write-Host ""
        Read-Host "Enter druecken zum Schliessen"
    }
}

exit $exitCode
