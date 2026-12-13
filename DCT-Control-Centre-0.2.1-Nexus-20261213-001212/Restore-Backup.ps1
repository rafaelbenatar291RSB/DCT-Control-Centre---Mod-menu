param(
    [Parameter(Mandatory=$true)][string]$BackupPath,
    [string]$SaveName,
    [string]$SaveDirectory = (Join-Path $env:LOCALAPPDATA 'AITycoon\Saved\SaveGames')
)
$ErrorActionPreference = 'Stop'
if (Get-Process -Name 'AITycoon-Win64-Shipping','AITycoon' -ErrorAction SilentlyContinue) { throw 'Close the game before restoring a backup.' }
$source = Get-Item -LiteralPath $BackupPath
if (-not $SaveName) {
    if ($source.Name -match '(DCT_[A-Za-z0-9_-]+\.sav)$') { $SaveName = $Matches[1] } else { throw 'Supply -SaveName with the original filename.' }
}
if ($SaveName -notmatch '^DCT_[A-Za-z0-9_-]+\.sav$') { throw 'Invalid save filename.' }
$bytes = [IO.File]::ReadAllBytes($source.FullName)
if ($bytes.Length -lt 4 -or [Text.Encoding]::ASCII.GetString($bytes,0,4) -ne 'GVAS') { throw 'Not an Unreal save backup.' }
$target = Join-Path (Resolve-Path -LiteralPath $SaveDirectory).Path $SaveName
Write-Host ('Restore ' + $source.FullName + ' to ' + $target)
if ((Read-Host 'Type RESTORE to confirm replacing this save') -cne 'RESTORE') { Write-Host 'Cancelled'; exit 0 }
if (Test-Path -LiteralPath $target) {
    $safetyCopy = $target + '.before-restore-' + (Get-Date -Format 'yyyyMMdd-HHmmss-ffff') + '.bak'
    Copy-Item -LiteralPath $target -Destination $safetyCopy
    if ((Get-FileHash -LiteralPath $target).Hash -ne (Get-FileHash -LiteralPath $safetyCopy).Hash) { throw 'Pre-restore safety backup failed.' }
}
$temporary = $target + '.restore-' + [guid]::NewGuid().ToString('N') + '.tmp'
[IO.File]::WriteAllBytes($temporary,$bytes)
if ((Get-FileHash -LiteralPath $temporary).Hash -ne (Get-FileHash -LiteralPath $source.FullName).Hash) { throw 'Restore verification failed.' }
Move-Item -LiteralPath $temporary -Destination $target -Force
Write-Host 'Backup restored. The previous save was preserved in a separate .bak file.'

