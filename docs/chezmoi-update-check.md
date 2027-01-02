# chezmoi 上游更新检查

首次运行 `chezmoi apply` 时，chezmoi 会部署检查脚本，并为当前用户注册系统任务。Windows 在登录后和每天本地时间 10:00 检查。macOS 和 Linux 在用户会话启动时检查，随后每 24 小时检查一次。睡眠或未登录时，执行时机由各系统的调度器决定。

检查脚本通过 `chezmoi source-path` 定位源仓库，fetch 当前分支跟踪的远端，再比较本地和上游的提交。只落后时，通知会提示运行 `chezmoi update`。两边都有新提交时，通知会提示先检查 Git 状态。文件应用仍由你执行。

## 查看和手动触发

| 平台 | 查任务 | 立即运行 |
| --- | --- | --- |
| Windows | `Get-ScheduledTask -TaskName 'Chezmoi Update Check'` | `Start-ScheduledTask -TaskName 'Chezmoi Update Check'` |
| macOS | `launchctl print "gui/$(id -u)/local.chezmoi-update-check"` | `launchctl kickstart "gui/$(id -u)/local.chezmoi-update-check"` |
| Linux / NixOS | `systemctl --user list-timers chezmoi-update-check.timer` | `systemctl --user start chezmoi-update-check.service` |

Linux 的通知需要图形会话和用户服务能找到的 `notify-send`，通常由 `libnotify` 提供。Windows 的通知使用系统 Windows PowerShell 的通知标识。macOS 的通知通过 `osascript` 发送。如果系统设置屏蔽对应应用的通知，请在通知设置中开启。

## 排查

- Windows 状态目录是 `%LOCALAPPDATA%\chezmoi-update-check\state`。macOS 和 Linux 使用 `$XDG_STATE_HOME/chezmoi-update-check`，未设置时为 `~/.local/state/chezmoi-update-check`。
- 查看 `last-check.log` 获取最近一次检查结果，查看 `last-success` 获取最近一次成功比较上游的时间。Linux 也可运行 `journalctl --user -u chezmoi-update-check.service`。
- 检查使用非交互 Git 认证。fetch 失败时，在源仓库里手动运行 `git fetch` 检查网络和凭据。也可以用 `git branch -vv` 确认当前分支关联的上游。
- 通知按当前分支、上游提交和状态去重。通知发送失败会记录错误，下次检查时重试。与上游一致或本地仅领先时，只写日志。

要单独测试通知，macOS 或 Linux 运行 `~/.local/bin/chezmoi-update-check --test-notification`。Windows PowerShell 可以运行：

```powershell
& "$HOME\AppData\Local\chezmoi-update-check\check.ps1" -TestNotification
```

## 暂停和恢复

| 平台 | 暂停 | 恢复 |
| --- | --- | --- |
| Windows | `Disable-ScheduledTask -TaskName 'Chezmoi Update Check'` | `Enable-ScheduledTask -TaskName 'Chezmoi Update Check'` |
| macOS | `launchctl disable "gui/$(id -u)/local.chezmoi-update-check"`，再运行 `launchctl bootout "gui/$(id -u)/local.chezmoi-update-check"` | `launchctl enable "gui/$(id -u)/local.chezmoi-update-check"`，再运行 `launchctl bootstrap "gui/$(id -u)" ~/Library/LaunchAgents/local.chezmoi-update-check.plist` |
| Linux / NixOS | `systemctl --user disable --now chezmoi-update-check.timer` | `systemctl --user enable --now chezmoi-update-check.timer` |

如果更新改动了注册脚本或调度定义，下一次 `chezmoi apply` 会重新启用任务。
