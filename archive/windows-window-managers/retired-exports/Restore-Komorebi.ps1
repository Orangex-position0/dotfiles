$ErrorActionPreference = 'Stop'
$backup = Join-Path $env:USERPROFILE '.config/komorebi-backups/leopardwm-20261213-144017'
foreach ($name in @('yasb-config.yaml', 'yasb-styles.css', 'whkdrc', 'komorebi.json')) {
    if (!(Test-Path -LiteralPath (Join-Path $backup $name))) { throw "Missing backup: $name" }
}
lwm stop
if ($LASTEXITCODE -ne 0) { throw 'LeopardWM did not stop; refusing to start another WM.' }
Get-Process whkd -ErrorAction SilentlyContinue | Stop-Process
Copy-Item -LiteralPath (Join-Path $backup 'yasb-config.yaml') -Destination "$env:USERPROFILE/.config/yasb/config.yaml"
Copy-Item -LiteralPath (Join-Path $backup 'yasb-styles.css') -Destination "$env:USERPROFILE/.config/yasb/styles.css"
Copy-Item -LiteralPath (Join-Path $backup 'whkdrc') -Destination "$env:USERPROFILE/.config/whkdrc"
Copy-Item -LiteralPath (Join-Path $backup 'komorebi.json') -Destination "$env:USERPROFILE/komorebi.json"
komorebic start --whkd --clean-state
if ($LASTEXITCODE -ne 0) { throw 'Komorebi failed to start.' }
Write-Output 'Restored Komorebi, whkd and YASB configurations. Chezmoi source was not changed.'
