function Find-DCTGamePath([string]$RequestedPath) {
    if ($RequestedPath) { return (Resolve-Path -LiteralPath $RequestedPath).Path }
    $steamRoots = @((Get-ItemProperty -LiteralPath 'HKCU:\Software\Valve\Steam' -ErrorAction SilentlyContinue).SteamPath,
        (Join-Path ${env:ProgramFiles(x86)} 'Steam')) | Where-Object { $_ } | Select-Object -Unique
    $libraries = @($steamRoots)
    foreach ($steam in $steamRoots) {
        $vdf = Join-Path $steam 'steamapps\libraryfolders.vdf'
        if (Test-Path -LiteralPath $vdf) {
            foreach ($match in [regex]::Matches((Get-Content -LiteralPath $vdf -Raw), '"path"\s+"([^"]+)"')) {
                $libraries += $match.Groups[1].Value.Replace('\\','\')
            }
        }
    }
    $found = @(foreach ($library in ($libraries | Select-Object -Unique)) {
        $manifest = Join-Path $library 'steamapps\appmanifest_5458740.acf'
        if (Test-Path -LiteralPath $manifest) {
            $data = Get-Content -LiteralPath $manifest -Raw
            if ($data -match '"installdir"\s+"([^"]+)"') {
                $candidate = Join-Path $library ('steamapps\common\' + $Matches[1])
                if (Test-Path -LiteralPath (Join-Path $candidate 'AITycoon\Binaries\Win64\AITycoon-Win64-Shipping.exe')) { $candidate }
            }
        }
    }) | Select-Object -Unique
    if (@($found).Count -ne 1) { throw 'Could not identify one full DataCenter Tycoon installation. Pass -GamePath with the Steam game folder.' }
    return $found
}
