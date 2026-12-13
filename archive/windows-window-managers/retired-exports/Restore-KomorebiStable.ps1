# Restores the pre-nightly command shims and configuration. Nightly stays installed.
$ErrorActionPreference='Stop'
$backup=Join-Path $env:USERPROFILE '.config/komorebi-backups/nightly-20261211-233510'
if(-not(Test-Path -LiteralPath $backup)){throw "Backup missing: $backup"}
komorebic stop --whkd
if($LASTEXITCODE -ne 0){throw 'Stop failed; no files restored'}
foreach($name in @('komorebi','komorebic','komorebic-no-console','komorebi-gui','komorebi-bar')){
 $saved=Join-Path $backup ($name+'.shim')
 if(Test-Path -LiteralPath $saved){Copy-Item -LiteralPath $saved -Destination ('D:/GlobalScoopApps/shims/'+$name+'.shim') -Force}
}
Copy-Item -LiteralPath (Join-Path $backup 'komorebi.json') -Destination "$env:USERPROFILE/komorebi.json" -Force
Copy-Item -LiteralPath (Join-Path $backup 'whkdrc') -Destination "$env:USERPROFILE/.config/whkdrc" -Force
komorebic start --whkd --clean-state
Write-Output 'Stable version restored. The nightly chezmoi source is unchanged; do not apply it to stable.'
