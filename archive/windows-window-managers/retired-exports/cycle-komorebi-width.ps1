# Requires the official komorebi nightly with independent Scrolling column resizing.
# No saved preset index: the next preset is inferred from the current column width.
param([ValidateSet('50','90','100')][string]$Preset)
$ErrorActionPreference = 'Stop'
$mutex = [Threading.Mutex]::new($false,'Local\komorebi-column-width-presets')
if (-not $mutex.WaitOne(0)) { $mutex.Dispose(); return }
try {
$client = (Get-Command komorebic.exe -ErrorAction Stop).Source
function Invoke-Komorebi {
    param([string[]]$Arguments)
    # Windows PowerShell otherwise decodes native UTF-8 output using the inherited
    # console code page. whkd's background console may use GBK, corrupting JSON.
    foreach ($argument in $Arguments) {
        if ($argument -notmatch '^[a-z0-9-]+$') { throw 'Unexpected CLI argument.' }
    }
    $process = [Diagnostics.Process]::new()
    $process.StartInfo.FileName = $client
    $process.StartInfo.Arguments = $Arguments -join ' '
    $process.StartInfo.UseShellExecute = $false
    $process.StartInfo.CreateNoWindow = $true
    $process.StartInfo.RedirectStandardOutput = $true
    $process.StartInfo.RedirectStandardError = $true
    $process.StartInfo.StandardOutputEncoding = [Text.UTF8Encoding]::new($false)
    $process.StartInfo.StandardErrorEncoding = [Text.UTF8Encoding]::new($false)
    try {
        [void]$process.Start()
        $stdout = $process.StandardOutput.ReadToEndAsync()
        $stderr = $process.StandardError.ReadToEndAsync()
        if (-not $process.WaitForExit(5000)) {
            $process.Kill()
            throw "komorebic $($Arguments -join ' ') timed out."
        }
        $output = $stdout.GetAwaiter().GetResult()
        $errorText = $stderr.GetAwaiter().GetResult()
        if ($process.ExitCode -ne 0) {
            throw "komorebic $($Arguments -join ' ') failed: $errorText"
        }
        $output
    } finally { $process.Dispose() }
}
if (-not ((Invoke-Komorebi @('--help')) -match 'scrolling-layout-full-width')) {
    throw 'This script requires the newer komorebi Scrolling implementation.'
}
function Read-FocusedWorkspace {
    $state = (Invoke-Komorebi @('state')) | ConvertFrom-Json
    $monitor = $state.monitors.elements[$state.monitors.focused]
    [pscustomobject]@{
        State = $state
        Monitor = $monitor
        MonitorIndex = $state.monitors.focused
        WorkspaceIndex = $monitor.workspaces.focused
        Workspace = $monitor.workspaces.elements[$monitor.workspaces.focused]
    }
}
function First-Value {
    param([object[]]$Values)
    foreach ($value in $Values) { if ($null -ne $value) { return $value } }
    return 0
}
$snapshot = Read-FocusedWorkspace
$w = $snapshot.Workspace
$m = $snapshot.Monitor
if ($w.layout.Default -ne 'Scrolling' -or $w.containers.elements.Count -eq 0) { return }
if ($null -ne $w.monocle_container -or $null -ne $w.maximized_window) { return }
$index = [int]$w.containers.focused
$id = $w.containers.elements[$index].id
if ($index -ge $w.latest_layout.Count) { throw 'No settled layout for the focused window.' }
$configPath = ((Invoke-Komorebi @('configuration')) -join '').Trim()
$config = Get-Content -LiteralPath $configPath -Raw | ConvertFrom-Json
$outer = [int](First-Value @($w.workspace_padding,$m.workspace_padding,$config.default_workspace_padding,10))
$inner = [int](First-Value @($w.container_padding,$m.container_padding,$config.default_container_padding,10))
$offset = First-Value @($w.work_area_offset,$m.work_area_offset,$snapshot.State.work_area_offset)
$global = (Invoke-Komorebi @('global-state')) | ConvertFrom-Json
$border = [int]$global.border_width + [int]$global.border_offset
# Match the daemon's viewport and per-window padding, including any work-area offset.
$full = [int]$m.work_area_size.right - [int]$offset.left - [int]$offset.right - 2*$outer - 2*$inner - 2*$border
if ($full -le 0) { throw 'Invalid available column width.' }
$current = [int]$w.latest_layout[$index].right
if ($Preset) { $ratio = [double]::Parse($Preset,[Globalization.CultureInfo]::InvariantCulture)/100 }
else {
    $ratio = 0.5
    foreach ($step in @(0.5,0.9,1.0)) {
        if (($current/[double]$full) -lt ($step - 2.0/$full)) { $ratio = $step; break }
    }
}
$target = [int][Math]::Round($full*$ratio)
$difference = $target-$current
if ([Math]::Abs($difference) -gt 1) {
    # Refuse to apply the resize to a different window if focus changed while reading state.
    $fresh = Read-FocusedWorkspace
    if ($fresh.MonitorIndex -ne $snapshot.MonitorIndex -or
        $fresh.WorkspaceIndex -ne $snapshot.WorkspaceIndex -or
        $fresh.Workspace.containers.elements[$fresh.Workspace.containers.focused].id -ne $id) {
        throw 'Focus changed; no width preset was applied.'
    }
    $previousDelta = [int]$snapshot.State.resize_delta
    try {
        Invoke-Komorebi @('resize-delta',([Math]::Abs($difference)).ToString()) | Out-Null
        $direction = if ($difference -gt 0) { 'increase' } else { 'decrease' }
        Invoke-Komorebi @('resize-axis','horizontal',$direction) | Out-Null
    } finally {
        Invoke-Komorebi @('resize-delta',$previousDelta.ToString()) | Out-Null
    }
}
$after = Read-FocusedWorkspace
if ($after.MonitorIndex -ne $snapshot.MonitorIndex -or
    $after.WorkspaceIndex -ne $snapshot.WorkspaceIndex) { return }
$actualIndex = -1
for ($i=0;$i -lt $after.Workspace.containers.elements.Count;$i++) {
    if ($after.Workspace.containers.elements[$i].id -eq $id) { $actualIndex=$i; break }
}
if ($actualIndex -lt 0) { throw 'The resized column is no longer in the focused workspace.' }
$actual = [int]$after.Workspace.latest_layout[$actualIndex].right
if ([Math]::Abs($actual-$target) -gt 2) {
    throw "The application/layout accepted ${actual}px instead of ${target}px; minimum width may apply."
}
[pscustomobject]@{ Preset=([int]($ratio*100)); Width=$actual; FullWidth=$full; Container=$id }
} finally {
    $mutex.ReleaseMutex()
    $mutex.Dispose()
}
