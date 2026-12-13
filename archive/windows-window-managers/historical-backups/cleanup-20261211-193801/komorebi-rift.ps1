param([ValidateSet('ToggleWidth','Reload')][string]$Action)
$ErrorActionPreference = 'Stop'
if ($Action -eq 'ToggleWidth') {
    $state = komorebic state | ConvertFrom-Json
    if ($LASTEXITCODE -ne 0) { throw 'Cannot read komorebi state' }
    $monitor = $state.monitors.elements[$state.monitors.focused]
    $workspace = $monitor.workspaces.elements[$monitor.workspaces.focused]
    if ($workspace.layout.Default -ne 'Scrolling') { return }
    $count = if ($workspace.layout_options.scrolling.columns -eq 1) { 2 } else { 1 }
    komorebic scrolling-layout-columns $count
} elseif ($Action -eq 'Reload') {
    komorebic replace-configuration "$env:USERPROFILE/komorebi.json"
    if ($LASTEXITCODE -ne 0) { throw 'Cannot reload komorebi configuration' }
    Get-Process whkd -ErrorAction SilentlyContinue | Stop-Process
    Start-Process whkd -WindowStyle Hidden
}
