@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0package-release.ps1" -NoPause
echo.
if errorlevel 1 (
    echo Fehler beim Erstellen des Release-Zips ^(siehe oben^).
) else (
    echo Fertig.
)
pause
