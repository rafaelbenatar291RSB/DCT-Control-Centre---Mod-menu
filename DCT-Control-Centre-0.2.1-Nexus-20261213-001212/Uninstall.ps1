param([string]$GamePath)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'GamePath.ps1')
$GamePath = Find-DCTGamePath $GamePath
if (Get-Process -Name 'AITycoon-Win64-Shipping','AITycoon' -ErrorAction SilentlyContinue) { throw 'Close the game before disabling the mod.' }
$modsFile = Join-Path $GamePath 'AITycoon\Binaries\Win64\ue4ss\Mods\mods.txt'
if (Test-Path -LiteralPath $modsFile) {
    $mods = Get-Content -LiteralPath $modsFile -Raw
    $mods = $mods -replace '(?m)^DCTControlCentre\s*:\s*\d+\s*$', 'DCTControlCentre : 0'
    Set-Content -LiteralPath $modsFile -Value $mods -Encoding ascii
}
Write-Host 'Control Centre disabled. Backups and the shared UE4SS loader were preserved.'

