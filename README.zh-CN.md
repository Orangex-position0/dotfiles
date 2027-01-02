# 简介

这是我的 dotfiles 仓库，由 [chezmoi](https://www.chezmoi.io/) 管理。它包含了各种开发工具和应用程序的配置文件。

[English](README.md) | 简体中文

## Source 与 Target 路径

**Source 目录**是当前 Git 仓库，可用 `chezmoi source-path` 查看。**Target 目录**是 chezmoi 部署文件的目标目录，可用 `chezmoi target-path` 查看，通常是用户主目录。下表路径分别相对于这两个目录。

| Source | Target | 用途 |
| --- | --- | --- |
| `dot_zshrc` | `.zshrc` | Zsh 初始化和代理辅助函数 |
| `dot_zshenv`、`dot_config/zsh/` | `.zshenv`、`.config/zsh/` | macOS 的 zsh 配置 |
| `dot_config/sketchybar/` | `.config/sketchybar/` | macOS 的 SketchyBar 状态栏 |
| `.chezmoitemplates/yazi/` | `.config/yazi/`, `AppData/Roaming/yazi/config/` | Yazi 文件管理器 |
| `dot_config/tinycast/` | `.config/tinycast/` | TinyCast 设置 |
| `dot_config/ghostty/config.ghostty` | `.config/ghostty/config.ghostty` | macOS 和 Linux 共用的 Ghostty 配置 |
| `dot_config/niri/config.kdl` | `.config/niri/config.kdl` | NixOS 的 Niri 配置 |
| `dot_config/yasb/` | `.config/yasb/` | Windows 的 YASB 状态栏 |
| `AppData/Roaming/leopardwm/` | `AppData/Roaming/leopardwm/` | Windows 的 LeopardWM 窗口管理器 |
| `dot_config/zed/*.tmpl` | `.config/zed/` | macOS/Linux 的 Zed 设置和快捷键 |
| `AppData/Roaming/Zed/*.tmpl` | `AppData/Roaming/Zed/` | Windows 的 Zed 设置和快捷键 |
| `dot_ideavimrc` | `.ideavimrc` | IdeaVim 主配置 |
| `dot_ideavimrc.vim.tmpl` | `.ideavimrc.vim` | 独立的平台差异 IdeaVim 文件 |

`dot_` 会转换为开头的 `.`，`.tmpl` 文件会经过模板渲染，`executable_` 标记可执行文件，`symlink_` 定义符号链接。`.chezmoitemplates/` 存放共享模板，不直接部署到目标目录。

`README*.md`、`docs/`、`keyboard-layouts/` 和 `scripts/` 目前也在管理范围内，可能被复制到目标目录；`.chezmoiignore` 没有排除它们。

`.chezmoiignore` 仅在 macOS 部署 zsh、SketchyBar、Paneru 和 TinyCast，仅在 Windows 部署 LeopardWM、whkd 和 YASB。Niri 仅部署到 NixOS。LazyGit、Yazi 和 Zed 会部署到各平台自己的配置路径。应用前可用 `chezmoi managed` 核对。

## Claude Code 配置

Claude Code 配置、规则和技能已交由独立仓库管理。当前 chezmoi source 不再包含 `dot_claude/` 和 `dot_claude_settings.json.tmpl`，也不再部署 `~/.claude/` 和 `~/.claude_settings.json`。这些 target 请通过独立仓库维护，不要重新收录到 chezmoi。

`docs/` 中现存的 Claude Skills 文档仅供历史参考，不代表本仓库当前提供的配置。

## Ghostty

chezmoi 将共享配置部署到 `~/.config/ghostty/config.ghostty`，字号为 14 pt，窗口留白为 8 pt，并沿用默认主题。[Ghostty 安装页面](https://ghostty.org/download)

### macOS 安装

要在这台 Mac 启用自动安装，请在本机的 chezmoi 配置文件中加入以下设置。已有 `[data]` 表时，把这个选项加到原来的表里。

```toml
[data]
installGhosttyDeps = true
```

安装 Homebrew 后运行 `chezmoi apply`。macOS 专用脚本只安装 [Brewfile.ghostty](Brewfile.ghostty) 中缺少的依赖。手动安装的 Ghostty 和字体也会被识别。脚本在首次启用时运行，脚本或 Brewfile 改动时会再次运行。

如果安装失败，终端会显示失败的依赖及 Homebrew 的报错。解决后重跑 `chezmoi apply` 即可重试。失败时，配置文件可能已经部署。NixOS 上通过系统配置安装 Ghostty 和两款字体。

在 NixOS 上，Niri 的 `Mod+T` 会在 `PATH` 中查找 `ghostty`。找不到时会弹出桌面通知，提示安装。桌面通知服务不可用时，提示会写到标准错误。详见[窗口管理快捷键](docs/wm-keybindings.md)。

## Zed

使用 chezmoi 共享模板机制（`.chezmoitemplates/`）管理跨平台 Zed 编辑器配置。相同的 settings 和 keymap 会自动部署到各平台的对应路径：

- **Windows:** `AppData/Roaming/Zed/`
- **macOS / Linux:** `~/.config/zed/`

共享配置请编辑 `.chezmoitemplates/zed-settings.json` 和 `.chezmoitemplates/zed-keymap.json`。用 `chezmoi diff` 预览，再执行 `chezmoi apply` 部署到当前机器。两个平台的模板引用同一组共享文件；其他机器需要更新仓库并应用后才会生效。

## LazyGit、Yazi 和 mise

LazyGit 和 Yazi 的公共配置放在 `.chezmoitemplates/`。LazyGit 在 macOS 使用 `~/Library/Application Support/lazygit/config.yml`，在 Windows 使用 `%LOCALAPPDATA%/lazygit/config.yml`，在 Linux 使用 `~/.config/lazygit/config.yml`。可用 `lazygit --print-config-dir` 核对实际路径。

Yazi 在 macOS 和 Linux 使用 `~/.config/yazi/`，在 Windows 使用 `%APPDATA%/yazi/config/`。部署后手动运行 `ya pkg install`，恢复 `package.toml` 锁定的插件和主题。

Zed 仅在 macOS 部署 Homebrew 的 Java 路径。mise 的工具清单跨平台共享。NixOS 上的 Node.js 使用预编译包，需要启用 nix-ld。在 Windows 和 Linux 上，全量应用或更新 chezmoi 配置时，如果 PATH 里找不到 mise，chezmoi 会提示你用常用的包管理器安装，再运行 mise install。

## Git 提交作者身份

使用本仓库的机器运行 `chezmoi update` 时，如果缺少 `~/.gitconfig-local`，chezmoi 会用仓库所有者的作者名和 GitHub noreply 地址创建该文件。共享的 `~/.gitconfig` 会导入它。已有的 `.gitconfig-local` 会保留原样。GitHub 登录单独配置。

如果某台机器需要不同身份，可以在创建该文件前用 `chezmoi edit-config` 在本机的 TOML 配置中覆盖默认值：

```toml
[data.gitIdentity]
name = "Your Name"
email = "you@example.com"
```

如果只想预览或应用身份文件，分别运行 `chezmoi diff ~/.gitconfig-local` 或 `chezmoi apply ~/.gitconfig-local`。

## IdeaVim

为 JetBrains IDEs（IntelliJ IDEA、PyCharm 等）优化的 IdeaVim 配置，包含自定义快捷键。

## LeopardWM

Windows 使用官方 LeopardWM 0.4.4 + YASB。安装：`scoop install -g extras/leopardwm extras/whkd extras/yasb`。官方 TOML 配置由 `AppData/Roaming/leopardwm/config/config.toml` 部署到 `%APPDATA%/leopardwm/config/config.toml`，仅在 Windows 部署。旧 Komorebi stable/nightly 与 GlazeWM 已卸载；旧配置仅归档备份，不再部署。

修改 Paneru、Niri、LeopardWM、UTM 透传或 whkd 键位时，先查阅[三端窗口管理快捷键](docs/wm-keybindings.md)。

- 内置列宽预设 `[0.5, 0.9, 1.0]`，默认 90%。
- `centering_mode = "just_in_view"`、`center_past_edges = false`：已完整可见的列切换焦点时不滚动，超出视口时仅滚动到可见位置，首尾限制在内容边界；内外间隙 8 个逻辑像素。100ms ease-out 动画，系统关闭动画时仍尊重系统设置。
- YASB 使用官方 GlazeWM 兼容端点（localhost:6123）及其工作区组件，数字标签保留，启用应用图标；组件仅显示已占用工作区与当前工作区；每个工作区最多 3 个应用图标，当前工作区悬停仍保留高亮。栏动画为 180ms，未使用的天气定义和旧 Komorebi 样式已清理。端点不能与 GlazeWM 使用同一端口。
- MuMu 主窗口设置 tile 规则；Clash Party 也有 tile 规则，但是否可平铺仍受进程权限和窗口类型限制。

登录自启由 `.chezmoiscripts/run_onchange_after_windows-window-manager.ps1.tmpl` 管理：LeopardWM 使用官方 `lwm autostart enable`，whkd 和 YASB 各保留一个当前用户 Run 入口，均指向全局 Scoop 安装。GlazeWM 的旧启动快捷方式已移除。`lwm doctor` 检查运行状态，`lwm query hotkeys` 检查实际绑定，`lwm stop` 停止。

单列自动铺满、连续高度调整与滚动方向切换暂未复刻。本机为无触控板台式机，跳过三指手势。

## GlazeWM

已退役，配置保存在 `archive/windows-window-managers/glazewm/`，不会随 chezmoi 部署。

## YASB

自定义 Windows 状态栏配置，提供系统信息和常用功能的快速访问。

## 键盘布局

自定义键盘布局和快捷键，包括专门用于编码和提升生产力的布局。

## 安装

先按平台安装 [chezmoi](https://www.chezmoi.io/install/)。各应用及其依赖需要单独安装。

```bash
# 下载 source，暂不应用
chezmoi init https://github.com/Orangex-position0/dotfiles.git

# 查看 source 位置、受管理的 target 和待应用变更
chezmoi source-path
chezmoi managed
chezmoi diff

# 检查并调整配置后再应用
chezmoi apply
```

应用前请备份已有文件。这些是个人配置：`.zshrc` 包含本机 Miniconda 路径、Homebrew 插件加载和代理端口 `7897`；chezmoi 直接部署 `.zshenv` 和 `~/.config/zsh` 中的配置。macOS 首次应用配置或渲染后的 `[tools]` 发生变化时，chezmoi 会在部署后运行 `mise install`。Windows 和 Linux 在应用配置后，从用户主目录运行 `mise install`。额外的运行时版本由需要它们的项目声明。

SketchyBar 配置使用 SbarLua。应用前需安装 Paneru、SketchyBar、jq、`Hack Nerd Font`、`sketchybar-app-font`，并准备相互兼容的 Lua 解释器 `~/.local/bin/lua-sketchybar` 和 SbarLua 模块 `~/.local/share/sketchybar_lua/sketchybar.so`；后两者不由 chezmoi 管理。旧 shell 插件已从 source 移除。

SketchyBar 通过 macOS LaunchAgent 接收 Paneru 的虚拟工作区变化。首次部署后，启动 Paneru 和 SketchyBar，再运行一次 `launchctl bootstrap "gui/$(id -u)" "$HOME/Library/LaunchAgents/local.sketchybar.paneru-events.plist"` 加载该服务。Rift 的旧配置保存在 [archive/macos-window-managers/rift](archive/macos-window-managers/rift/)。

### 原生 Windows 首次验收

先安装 Git、chezmoi 和 mise，把 chezmoi 源仓库切到待验证的版本。在 PowerShell 中执行。如果设置过 `MISE_CONFIG_DIR` 或 `XDG_CONFIG_HOME`，以 `mise doctor` 显示的配置路径为准。先只部署 mise 配置，单独验证工具，之后再应用 Windows 桌面脚本。

```powershell
Set-Location $HOME
mise doctor
$miseConfig = Join-Path $HOME '.config/mise/config.toml'
chezmoi diff $miseConfig
chezmoi apply $miseConfig
mise install
mise exec -- node --version
mise exec -- pnpm --version
mise exec -- uv --version
mise exec -- java -version
mise exec -- cargo --version
```

在一个真实 Rust 项目中运行 `mise exec -- cargo build`，再按 Vue 或 TypeScript 项目的说明用 pnpm 完成一次构建。Rust 的 MSVC 目标还需要对应架构的 MSVC Build Tools 和 Windows SDK。

确认 `mise exec` 能找到工具后，再按 [PowerShell 激活说明](https://mise.jdx.dev/shell-setup.html#powershell) 配置交互式命令。从桌面直接启动的编辑器，按 [IDE 集成说明](https://mise.jdx.dev/ide-integration.html) 单独验证工具路径。

首次全量部署前，如果本机已有 `.gitconfig`，先将原文件保留为同目录的 `.gitconfig-local`。若 `.gitconfig-local` 已存在，先合并要保留的本机设置。应用前检查完整的 `chezmoi diff`。

## 日常维护

```bash
# 编辑受管理 target 对应的 source，预览后部署
chezmoi edit ~/.zshrc
chezmoi diff ~/.zshrc
chezmoi apply ~/.zshrc

# 将直接修改的 target 收录回 source
chezmoi add ~/.zshrc

# 进入 source 仓库检查并提交变更
chezmoi cd
git status
```

Zed 请直接编辑共享模板，不要把渲染后的 target 文件重新收录为 source。Source 变更需要执行 `chezmoi apply` 才会部署，需要提交并推送后才能同步给其他机器。

可选的 Git hook 安装步骤，在 source 仓库内执行：

```bash
bash scripts/install-hooks.sh
```

该脚本将 `core.hooksPath` 设置为 `.githooks/`。Pre-push hook 在 merge-base 检查发现本地分支落后远程时阻止推送，不会修改本地历史。

受管理的机器会在登录后和每天检查 dotfiles 上游，有更新时发送桌面通知。部署和排查方法见 [chezmoi 上游更新检查](docs/chezmoi-update-check.md)。

## 文档

- [chezmoi 上游更新检查](docs/chezmoi-update-check.md)
- [Claude Skills 历史文档](docs/Claude-skills.zh-CN.md)
- [键盘布局说明](keyboard-layouts/readme-keyboard-layouts.md)

## 贡献

这些配置是为我的工作流程个性化定制的。欢迎 fork 并根据你自己的需求进行调整。

## 许可证

目前仓库根目录没有统一的 `LICENSE` 文件。请勿默认按 MIT 许可使用；再分发前应确认适用的授权。

旧窗口管理器的配置、辅助脚本及历史版本保存在 [archive/windows-window-managers](archive/windows-window-managers/)，仅供恢复参考。该目录由 `.chezmoiignore` 排除，不会部署；其中 `komorebi.json` 和 `glazewm/config.yaml` 是清理前的配置快照。
