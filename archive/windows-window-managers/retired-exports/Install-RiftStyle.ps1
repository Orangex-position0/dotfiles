$ErrorActionPreference = 'Stop'
$backup = Join-Path $env:USERPROFILE ('.config/komorebi-backups/' + (Get-Date -Format 'yyyyMMdd-HHmmss'))
$files = @(
    @{ Source = 'komorebi.json'; Target = "$env:USERPROFILE/komorebi.json"; Backup = 'komorebi.json' },
    @{ Source = 'whkdrc'; Target = "$env:USERPROFILE/.config/whkdrc"; Backup = 'whkdrc' },
    @{ Source = 'komorebi-rift.ps1'; Target = "$env:USERPROFILE/.config/komorebi-rift.ps1"; Backup = 'komorebi-rift.ps1' },
    @{ Source = 'yasb-config.yaml'; Target = "$env:USERPROFILE/.config/yasb/config.yaml"; Backup = 'yasb-config.yaml' }
)
# Back up every existing target before replacing any file.
New-Item -ItemType Directory -Path $backup -Force | Out-Null
foreach ($file in $files) {
    if (Test-Path -LiteralPath $file.Target) {
        Copy-Item -LiteralPath $file.Target -Destination (Join-Path $backup $file.Backup)
    }
}
foreach ($file in $files) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot $file.Source) -Destination $file.Target
}
if (Get-Process komorebi -ErrorAction SilentlyContinue) {
    komorebic replace-configuration "$env:USERPROFILE/komorebi.json"
    if ($LASTEXITCODE -ne 0) { throw "Reload failed. Backup: $backup" }
}
Get-Process whkd -ErrorAction SilentlyContinue | Stop-Process
Start-Process whkd -WindowStyle Hidden
if (Get-Command yasbc -ErrorAction SilentlyContinue) { yasbc reload }
Write-Output "Installed. Backup: $backup"
