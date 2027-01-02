param(
    [string]$Chezmoi = 'chezmoi',
    [string]$Git = 'git',
    [switch]$TestNotification
)

$ErrorActionPreference = 'Stop'
$stateDir = Join-Path $env:LOCALAPPDATA 'chezmoi-update-check\state'
New-Item -ItemType Directory -Force -Path $stateDir | Out-Null

function Write-CheckLog([string]$Message) {
    $line = '{0:o} {1}' -f [DateTimeOffset]::Now, $Message
    Set-Content -LiteralPath (Join-Path $stateDir 'last-check.log') -Value $line -Encoding UTF8
    Write-Output $line
}

function Send-CheckNotification([string]$Message) {
    $app = Get-StartApps | Where-Object { $_.AppID -like '*\WindowsPowerShell\v1.0\powershell.exe' } | Select-Object -First 1
    if (!$app) { throw 'Windows PowerShell notification identity is unavailable.' }
    Add-Type -AssemblyName System.Runtime.WindowsRuntime
    $manager = [Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime]
    $xml = $manager::GetTemplateContent([Windows.UI.Notifications.ToastTemplateType]::ToastText02)
    $lines = $xml.GetElementsByTagName('text')
    [void]$lines.Item(0).AppendChild($xml.CreateTextNode('chezmoi update check'))
    [void]$lines.Item(1).AppendChild($xml.CreateTextNode($Message))
    $toast = [Windows.UI.Notifications.ToastNotification, Windows.UI.Notifications, ContentType = WindowsRuntime]::new($xml)
    $notifier = $manager::CreateToastNotifier($app.AppID)
    if ($notifier.Setting.ToString() -ne 'Enabled') { throw "Windows notifications: $($notifier.Setting)." }
    $notifier.Show($toast)
}

try {
    if ($TestNotification) {
        Send-CheckNotification 'Test notification from your dotfiles.'
        Write-Output 'Test notification submitted.'
        exit 0
    }

    $env:GIT_TERMINAL_PROMPT = '0'
    $env:GCM_INTERACTIVE = 'never'
    $env:SSH_ASKPASS_REQUIRE = 'never'
    $repo = & $Chezmoi source-path 2>$null
    if ($LASTEXITCODE -ne 0 -or !$repo) { throw 'Could not locate the chezmoi source repository.' }

    $branch = & $Git -C $repo symbolic-ref --quiet HEAD 2>$null
    if ($LASTEXITCODE -ne 0 -or !$branch) { throw 'The chezmoi source repository needs a checked-out branch.' }
    $remote = & $Git -C $repo for-each-ref '--format=%(upstream:remotename)' $branch 2>$null
    if ($LASTEXITCODE -ne 0 -or !$remote -or $remote -eq '.') { throw 'The chezmoi source branch needs a remote upstream.' }
    # Windows PowerShell can turn redirected native stderr into a terminating error.
    try {
        $ErrorActionPreference = 'Continue'
        & $Git -C $repo fetch --quiet --no-tags --no-write-fetch-head -- $remote 2>$null
    } finally {
        $ErrorActionPreference = 'Stop'
    }
    if ($LASTEXITCODE -ne 0) { throw "Git fetch failed (exit $LASTEXITCODE). Run git fetch interactively in the source repository to diagnose." }

    $counts = & $Git -C $repo rev-list --left-right --count 'HEAD...@{upstream}' 2>$null
    if ($LASTEXITCODE -ne 0 -or $counts -notmatch '^(\d+)\s+(\d+)$') { throw 'Could not compare HEAD with the upstream branch.' }
    $ahead, $behind = [int]$Matches[1], [int]$Matches[2]
    Set-Content -LiteralPath (Join-Path $stateDir 'last-success') -Value ([DateTimeOffset]::Now.ToString('o')) -Encoding UTF8
    if ($behind -eq 0) {
        Write-CheckLog "Upstream checked. Ahead: $ahead. Behind: 0."
        exit 0
    }

    $upstream = & $Git -C $repo rev-parse --symbolic-full-name '@{upstream}'
    if ($LASTEXITCODE -ne 0) { throw 'Could not identify the upstream branch.' }
    $commit = & $Git -C $repo rev-parse '@{upstream}'
    if ($LASTEXITCODE -ne 0) { throw 'Could not identify the upstream commit.' }
    $kind = if ($ahead -eq 0) { 'behind' } else { 'diverged' }
    $key = "$branch $upstream $commit $kind"
    $notificationState = Join-Path $stateDir 'last-notification'
    if ((Test-Path -LiteralPath $notificationState) -and (Get-Content -LiteralPath $notificationState) -eq $key) {
        Write-CheckLog "Upstream checked. Ahead: $ahead. Behind: $behind. Already notified."
        exit 0
    }

    $message = if ($ahead -eq 0) {
        "Dotfiles have $behind upstream commit(s). Run chezmoi update when ready."
    } else {
        "Dotfiles have diverged ($ahead local, $behind upstream). Check Git status before updating."
    }
    Send-CheckNotification $message
    Set-Content -LiteralPath $notificationState -Value $key -Encoding UTF8
    Write-CheckLog $message
} catch {
    Write-CheckLog "Error: $($_.Exception.Message)"
    exit 1
}
