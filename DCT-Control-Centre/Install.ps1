param([string]$GamePath)
$ErrorActionPreference = 'Stop'
$workspace = $PSScriptRoot
. (Join-Path $PSScriptRoot 'GamePath.ps1')
$gameRoot = Find-DCTGamePath $GamePath
$gameBinary = Join-Path $gameRoot 'AITycoon\Binaries\Win64'
if (-not (Test-Path -LiteralPath (Join-Path $gameBinary 'AITycoon-Win64-Shipping.exe'))) { throw 'This is not the full DataCenter Tycoon installation.' }
if (Get-Process -Name 'AITycoon-Win64-Shipping','AITycoon' -ErrorAction SilentlyContinue) { throw 'Close DataCenter Tycoon before installing.' }
$manifestPath = Join-Path (Split-Path (Split-Path $gameRoot -Parent) -Parent) 'appmanifest_5458740.acf'
if (-not (Test-Path -LiteralPath $manifestPath)) { throw 'Steam manifest missing; cannot verify compatibility.' }
if ((Get-Content -LiteralPath $manifestPath -Raw) -notmatch '"buildid"\s+"27671594"') { throw 'This game build has not been tested. Installation stopped.' }
$runtimeSource = Join-Path $workspace 'runtime'
if (-not (Test-Path -LiteralPath $runtimeSource)) { $runtimeSource = Join-Path $workspace 'tools\UE4SS' }
$loaderSource = Join-Path $runtimeSource 'dwmapi.dll'
$loaderTarget = Join-Path $gameBinary 'dwmapi.dll'
$expectedLoader = '21FAFB3E49958E2B16721D57D5C1AF3EFCAAAE6D91A430BB6124A67E80F5FB42'
$expectedRuntime = '3843D81A8280096B0DE3C750EEBF15507E374C250DC551CBF07E7BE7ACC1E2BA'
$bundledRuntime = Test-Path -LiteralPath $loaderSource
if ((Test-Path -LiteralPath $loaderTarget) -and (Get-FileHash -LiteralPath $loaderTarget).Hash -ne $expectedLoader) { throw 'Another dwmapi loader is installed; refusing to replace it.' }
if ($bundledRuntime) {
    if ((Get-FileHash -LiteralPath $loaderSource).Hash -ne $expectedLoader -or (Get-FileHash -LiteralPath (Join-Path $runtimeSource 'ue4ss\UE4SS.dll')).Hash -ne $expectedRuntime) { throw 'Bundled UE4SS runtime hash mismatch.' }
} else {
    $existingRuntime = Join-Path $gameBinary 'ue4ss\UE4SS.dll'
    if (-not (Test-Path -LiteralPath $loaderTarget) -or -not (Test-Path -LiteralPath $existingRuntime)) { throw 'Install official UE4SS 4.0.0 first, then rerun this installer. See INSTALLATION.md. This package does not download executables.' }
    if ((Get-FileHash -LiteralPath $existingRuntime).Hash -ne $expectedRuntime) { throw 'This mod requires the official standard UE4SS 4.0.0 runtime. Existing runtime differs; nothing was overwritten.' }
}
$modTarget = Join-Path $gameBinary 'ue4ss\Mods\DCTControlCentre'
New-Item -ItemType Directory -Path (Join-Path $modTarget 'backups') -Force | Out-Null
$saveRoot = Join-Path $env:LOCALAPPDATA 'AITycoon\Saved\SaveGames'
$backupStamp = Get-Date -Format 'yyyyMMdd-HHmmss-ffff'
foreach ($save in Get-ChildItem -LiteralPath $saveRoot -Filter '*.sav' -File -ErrorAction SilentlyContinue) {
    $backupPath = Join-Path $modTarget ('backups\install-' + $backupStamp + '-' + $save.Name)
    Copy-Item -LiteralPath $save.FullName -Destination $backupPath
    if ((Get-FileHash -LiteralPath $save.FullName).Hash -ne (Get-FileHash -LiteralPath $backupPath).Hash) { throw 'Save backup verification failed.' }
}
$runtimeTarget = Join-Path $gameBinary 'ue4ss'
if ($bundledRuntime) {
 Copy-Item -LiteralPath $loaderSource -Destination $loaderTarget
 foreach ($file in @('UE4SS.dll','LICENSE')) { Copy-Item -LiteralPath (Join-Path $runtimeSource ('ue4ss\' + $file)) -Destination (Join-Path $runtimeTarget $file) }
}
$settingsPath = Join-Path $runtimeTarget 'UE4SS-settings.ini'
if (-not (Test-Path -LiteralPath $settingsPath)) {
    if (-not $bundledRuntime) { throw 'UE4SS settings missing; finish installing UE4SS first.' }
    $settings = Get-Content -LiteralPath (Join-Path $runtimeSource 'ue4ss\UE4SS-settings.ini') -Raw
    $settings = $settings.Replace('ConsoleEnabled = 1','ConsoleEnabled = 0').Replace('GuiConsoleVisible = 1','GuiConsoleVisible = 0')
    Set-Content -LiteralPath $settingsPath -Value $settings -Encoding utf8
}
Copy-Item -LiteralPath (Join-Path $workspace 'src\DCTControlCentre\Scripts') -Destination $modTarget -Recurse -Force
Set-Content -LiteralPath (Join-Path $modTarget 'game-manifest.txt') -Value $manifestPath -Encoding ascii
$modsFile = Join-Path $runtimeTarget 'Mods\mods.txt'
$mods = if (Test-Path -LiteralPath $modsFile) { Get-Content -LiteralPath $modsFile -Raw } else { '' }
$mods = $mods -replace '(?m)^DCTControlCentre\s*:\s*\d+\s*$', ''
Set-Content -LiteralPath $modsFile -Value ($mods.TrimEnd() + "`r`nDCTControlCentre : 1`r`n") -Encoding ascii
Write-Host 'Installed DCT Control Centre. Launch through Steam and press INSERT.' -ForegroundColor Cyan
Write-Host ('Save backups: ' + (Join-Path $modTarget 'backups'))

