# Introduction

This repo is my dotfiles collection, managed by [chezmoi](https://www.chezmoi.io/). It contains configuration files for various development tools and applications.

English | [简体中文](README.zh-CN.md)

## Source and Target Paths

The **source directory** is this Git repository (`chezmoi source-path`). The **target directory** is the destination where chezmoi deploys files (`chezmoi target-path`, normally your home directory). Paths below are relative to those directories.

| Source | Target | Purpose |
| --- | --- | --- |
| `dot_zshrc` | `.zshrc` | Zsh initialization and proxy helpers |
| `dot_zshenv`, `dot_config/zsh/` | `.zshenv`, `.config/zsh/` | macOS Zsh configuration |
| `dot_config/aerospace/` | `.config/aerospace/` | AeroSpace window manager for macOS |
| `dot_config/sketchybar/` | `.config/sketchybar/` | SketchyBar for macOS |
| `.chezmoitemplates/yazi/` | `.config/yazi/`, `AppData/Roaming/yazi/config/` | Yazi file manager |
| `dot_config/tinycast/` | `.config/tinycast/` | TinyCast settings |
| `dot_config/yasb/` | `.config/yasb/` | YASB status bar for Windows |
| `AppData/Roaming/leopardwm/` | `AppData/Roaming/leopardwm/` | LeopardWM window manager for Windows |
| `dot_config/zed/*.tmpl` | `.config/zed/` | Zed settings and keymap for macOS/Linux |
| `AppData/Roaming/Zed/*.tmpl` | `AppData/Roaming/Zed/` | Zed settings and keymap for Windows |
| `dot_ideavimrc` | `.ideavimrc` | Main IdeaVim configuration |
| `dot_ideavimrc.vim.tmpl` | `.ideavimrc.vim` | Separate platform-specific IdeaVim file |

`dot_` becomes a leading `.`, `.tmpl` files are rendered, `executable_` marks executable files, and `symlink_` defines a symbolic link. `.chezmoitemplates/` contains shared templates rather than deployed files.

`README*.md`, `docs/`, `keyboard-layouts/` and `scripts/` are also currently managed and can be copied into the target directory. They are not excluded by `.chezmoiignore`.

`.chezmoiignore` deploys zsh, AeroSpace, SketchyBar, Paneru, and TinyCast only on macOS, and LeopardWM, whkd, and YASB only on Windows. LazyGit, Yazi, and Zed use platform-specific destinations. Check `chezmoi managed` before applying.

## Claude Code Configuration

Claude Code configuration, rules and skills are managed in a separate repository. This chezmoi source no longer contains `dot_claude/` or `dot_claude_settings.json.tmpl` and does not deploy `~/.claude/` or `~/.claude_settings.json`. Maintain those targets through the separate repository; do not re-add them to chezmoi.

The existing Claude skills documents under `docs/` are historical references, not instructions for configurations currently shipped by this repository.

## Zed

Cross-platform Zed editor configuration using chezmoi's shared template mechanism (`.chezmoitemplates/`). The same settings and keymap are deployed to platform-specific paths:

- **Windows:** `AppData/Roaming/Zed/`
- **macOS / Linux:** `~/.config/zed/`

Edit `.chezmoitemplates/zed-settings.json` and `.chezmoitemplates/zed-keymap.json` for shared changes. Preview with `chezmoi diff`, then run `chezmoi apply` to deploy on the current machine. Both platform templates use these shared files; other machines receive changes after updating and applying the repository.

## LazyGit, Yazi, and mise

LazyGit and Yazi use shared templates under `.chezmoitemplates/`. On macOS, LazyGit uses `~/Library/Application Support/lazygit/config.yml`; on Windows it uses `%LOCALAPPDATA%/lazygit/config.yml`; on Linux it uses `~/.config/lazygit/config.yml`. Check the effective path using `lazygit --print-config-dir`.

Yazi uses `~/.config/yazi/` on macOS and Linux, and `%APPDATA%/yazi/config/` on Windows. After applying the config, run `ya pkg install` to restore the packages pinned in `package.toml`.

Zed includes the Homebrew Java paths only on macOS. The mise tool list is shared across platforms.

## IdeaVim

IdeaVim configuration for JetBrains IDEs (IntelliJ IDEA, PyCharm, etc.) with custom keybindings optimized for development workflow.

## LeopardWM

Windows uses official LeopardWM 0.4.4 with YASB, aligned with `archive/macos-window-managers/rift/config.toml`. Install with `scoop install -g extras/leopardwm extras/whkd extras/yasb`. Chezmoi deploys the official TOML at `AppData/Roaming/leopardwm/config/config.toml` to `%APPDATA%/leopardwm/config/config.toml` on Windows only. Komorebi stable/nightly and GlazeWM have been uninstalled; their old configurations are archived and no longer deployed.

- Native widths `[0.5, 0.9, 1.0]`, default 90%; `Alt + R` cycles without a helper script.
- `centering_mode = "just_in_view"` keeps fully visible columns stationary on focus changes and scrolls only to reveal an off-screen column; `center_past_edges = false` clamps scrolling to content boundaries; 8 logical-pixel gaps and 100ms ease-out animation.
- `Alt + H/L` wraps focus; `Alt + J/K` focuses vertically; `Alt + Shift + H/J/K/L` moves columns/windows.
- `Alt + 1–9` selects workspaces, `Alt + Shift + 1–9` moves windows; `Alt + D` returns to the last workspace; `Alt + Left/Right` selects adjacent workspaces.
- `Alt + F` fullscreen; `Alt + Shift + F` toggles full column width within gaps; `Alt + Shift + Space` floats; `Alt + Shift + Q` closes; `Alt + S` tabs a column; `Alt + B` equalizes widths.
- Alt + Ctrl + H/L changes column width by 50px; Alt + Ctrl + J/K still steps height presets.
- `Alt + Shift + R` reloads; `Alt + Z` pauses; `Win + Ctrl + Escape` restores windows in emergencies.
- whkd mirrors existing Alt actions for right Alt, and handles 50px width changes and terminal launch. Right-Alt H/L uses .config/leopardwm/focus-cycle.cs to invoke official FocusPrev/FocusNext IPC, preserving column/window traversal and wraparound; other bindings use the official CLI.
- YASB uses the official GlazeWM-compatible endpoint at localhost:6123, numeric workspace labels and app icons. Only occupied and current workspaces appear, with at most three app icons each; selected buttons retain their highlight on hover. Bar animation is 180ms; unused weather definitions and legacy Komorebi styles are removed. Do not share that port with GlazeWM.
- MuMu main windows and Clash Party have tile rules; app permissions/window types can still prevent management.

Login startup is managed by `.chezmoiscripts/run_onchange_after_windows-window-manager.ps1.tmpl`: official `lwm autostart enable` plus one current-user Run entry each for whkd and YASB, all using global Scoop executables. The old GlazeWM startup shortcut has been removed. Use `lwm doctor`, `lwm query hotkeys`, and `lwm stop` for diagnostics, bindings, and shutdown.

Automatic single-column expansion, continuous height resizing and orientation switching remain unmatched. Use Alt + Shift + F for a full-width column. Three-finger gestures are skipped on this desktop without a touchpad. The focus bridge is built on demand with the Windows compiler under global Scoop persist/leopardwm-tools to avoid per-keypress PowerShell startup.

## GlazeWM

Retired; configuration is preserved under `archive/windows-window-managers/glazewm/` and is not deployed by chezmoi.

## YASB

Custom status bar configuration for Windows, providing system information and quick access to common functions.

## Keyboard Layouts

Custom keyboard layouts and keybindings, including specialized layouts for coding and productivity.

## Installation

Install [chezmoi](https://www.chezmoi.io/install/) for your platform first. Applications and their dependencies must be installed separately.

```bash
# Download the source without applying it
chezmoi init https://github.com/Orangex-position0/dotfiles.git

# Inspect the source location, managed targets and proposed changes
chezmoi source-path
chezmoi managed
chezmoi diff

# Apply only after reviewing and adapting the configuration
chezmoi apply
```

Back up existing files before applying. These are personal configurations: `.zshrc` includes a machine-specific Miniconda path, Homebrew plugin loading and proxy port `7897`. Chezmoi deploys `.zshenv` and the files in `~/.config/zsh` directly. On macOS, chezmoi runs `mise install` after the first apply and whenever the rendered `[tools]` section changes. On Windows and Linux, run `mise install` from your home directory after applying the configuration. Declare additional runtime versions in the projects that need them.

The SketchyBar configuration uses SbarLua. Before applying it, install Paneru, SketchyBar, jq, `Hack Nerd Font`, and `sketchybar-app-font`, and provide a compatible Lua interpreter at `~/.local/bin/lua-sketchybar` and SbarLua module at `~/.local/share/sketchybar_lua/sketchybar.so`. Chezmoi does not manage the interpreter or module. Legacy shell plugins have been removed from the source.

SketchyBar reads Paneru virtual workspaces through a macOS LaunchAgent. After the first deployment, start Paneru and SketchyBar, then load the agent once with `launchctl bootstrap "gui/$(id -u)" "$HOME/Library/LaunchAgents/local.sketchybar.paneru-events.plist"`. Rift's former configuration is preserved in [archive/macos-window-managers/rift](archive/macos-window-managers/rift/).

### First-run check on native Windows

Install Git, chezmoi, and mise and update the chezmoi source to the revision you want to test. Use PowerShell. Confirm the config path with `mise doctor` if you set `MISE_CONFIG_DIR` or `XDG_CONFIG_HOME`. Apply just the mise config first so you can validate the toolchain independently of the Windows desktop hooks.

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

Build a real Rust project with `mise exec -- cargo build` and run the Vue or TypeScript project's documented pnpm build. Rust's MSVC target also needs the matching MSVC Build Tools and Windows SDK.

After installation works via `mise exec`, follow the [PowerShell setup](https://mise.jdx.dev/shell-setup.html#powershell) for interactive commands. For an editor launched from the desktop, verify its tool paths separately using the [IDE integration guide](https://mise.jdx.dev/ide-integration.html).

Before a full apply on a machine with an existing `.gitconfig`, preserve it as `.gitconfig-local` in the same directory. If `.gitconfig-local` already exists, merge any machine-specific settings you still need. Review the full `chezmoi diff` before applying.

## Daily Maintenance

```bash
# Edit a managed target's source, preview, then deploy
chezmoi edit ~/.zshrc
chezmoi diff ~/.zshrc
chezmoi apply ~/.zshrc

# Import changes made directly to a target back into the source
chezmoi add ~/.zshrc

# Enter the source repository to review and commit changes
chezmoi cd
git status
```

For Zed, edit the shared templates directly rather than importing rendered target files. Changes to the source are not deployed until `chezmoi apply` runs, and are not shared with other machines until committed and pushed.

Optional Git hook setup, from the source repository:

```bash
bash scripts/install-hooks.sh
```

This sets `core.hooksPath` to `.githooks/`. The pre-push hook blocks branch pushes when its merge-base check finds the local branch behind the remote; it does not modify local history.

## Documentation

- [Historical Claude skills documentation](docs/Claude-skills.md)
- [Keyboard layouts](keyboard-layouts/readme-keyboard-layouts.md)

## Contributing

These configurations are personalized for my workflow. Feel free to fork and adapt them for your own needs.

## License

No repository-wide `LICENSE` file is currently present. Do not assume an MIT license; confirm applicable permissions before redistribution.

Retired window-manager configurations, helper scripts, and historical versions are preserved in [archive/windows-window-managers](archive/windows-window-managers/) for recovery. The directory is excluded by `.chezmoiignore` and is never deployed; `komorebi.json` and `glazewm/config.yaml` contain the pre-cleanup configuration snapshots.
