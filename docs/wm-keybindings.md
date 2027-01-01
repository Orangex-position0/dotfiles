# 三端窗口管理快捷键

Paneru（macOS）、Niri（NixOS）和 LeopardWM（Windows）共用一套核心键位。高频的屏内移动使用 `Alt+Shift`，尺寸调整使用 `Alt+Ctrl`，括号键用于跨屏。平台特有的动作列在后面。

这份清单记录统一目标和各端实现差异。部署状态见「配置入口」，修改快捷键前以目标机器的生效配置为准。

## 窗口导航、移动与尺寸

| 操作 | 字母键 | 方向键 |
| --- | --- | --- |
| 左右聚焦 | `Alt+h/l` | `Alt+←/→` |
| 聚焦列内下／上窗口 | `Alt+j/k` | `Alt+↓/↑` |
| 向左／右移动列 | `Alt+Shift+h/l` | `Alt+Shift+←/→` |
| 在列内向下／上移动窗口 | `Alt+Shift+j/k` | `Alt+Shift+↓/↑` |
| 缩窄／加宽列 | `Alt+Ctrl+h/l` | `Alt+Ctrl+←/→` |
| 加高／缩短窗口 | `Alt+Ctrl+j/k` | `Alt+Ctrl+↓/↑` |
| 关闭当前窗口 | `Alt+Shift+q` | |

左右聚焦在各端略有差异。Paneru 的 `Alt+h/l` 在当前工作区按窗口顺序循环，首尾相接，`Alt+←/→` 按方向聚焦。Niri 和 LeopardWM 的这两组键都按方向聚焦。

尺寸步长由各端配置决定。Windows 的 `Alt+Ctrl+h/l` 由 whkd 调用 LeopardWM CLI，步长为 50 像素。物理方向键由 LeopardWM 切换尺寸预设。Paneru 在列内没有上下窗口时，原生上下聚焦可能切换到上下排列的显示器。

## 工作区与概览

| 快捷键 | 操作 | 实现差异 |
| --- | --- | --- |
| `Alt+1…9` | 切换到对应编号的工作区 | Niri 按名称定位 `ws-1` 至 `ws-9`，空工作区也会保留。 |
| `Alt+Shift+1…9` | 将当前窗口送到对应工作区，焦点留在原工作区 | Niri 使用 `focus=false`，LeopardWM 使用 `follow_window_to_workspace = false`。 |
| `Alt+d` | 在最近两个工作区之间往返 | Paneru 记录通过数字键切换的工作区。Niri 和 LeopardWM 使用原生的上一工作区动作。 |
| `Alt+o` | 切换窗口或工作区概览 | 概览范围由窗口管理器决定。 |

如果首次热重载后，Noctalia 把 `ws-1` 显示成 9，用 `niri msg workspaces` 核对名称和位置。Niri 热重载会把新命名工作区逐个插入顶部，新会话则按配置声明顺序创建。单屏会话可用 `niri msg action move-workspace-to-index 1 --reference ws-1` 把对应工作区移到编号位置，依次对 `ws-1` 至 `ws-9` 执行即可。[Niri 命名工作区文档](https://niri-wm.github.io/niri/Configuration%3A-Named-Workspaces.html)

## 左右显示器

| 快捷键 | 操作 |
| --- | --- |
| `Alt+[` / `Alt+]` | 聚焦左／右显示器。 |
| `Alt+Shift+[` / `Alt+Shift+]` | 把当前窗口送往左／右显示器。 |

这组键用于左右并排的显示器。跨屏发送后的焦点遵循各端原生动作。Paneru 使用 `displaysend` 留在原屏，聚焦屏幕时也会移动指针。Niri 的原有并入／移出相邻列动作移到 `Alt+g` / `Alt+Shift+g`。

## 应用启动器

| 快捷键 | macOS | NixOS | Windows |
| --- | --- | --- | --- |
| `Ctrl+Space` | TinyCast | Vicinae | uTools |

在 UTM 内测试 `Ctrl+Space` 时确认实际打开的是 Vicinae。TinyCast 的全局快捷键由 TinyCast 自己处理。测试 `Alt+Ctrl` 系列时也要留意 UTM 默认用 `Ctrl+Option` 切换输入捕获。

## 平台特有键位

| 快捷键 | Paneru | Niri | LeopardWM |
| --- | --- | --- | --- |
| `Alt+r` | 循环列宽 | 循环预设列宽 | 循环预设列宽 |
| `Alt+Shift+r` | 重启 Paneru | 反向循环预设列宽 | 重载 LeopardWM |
| `Alt+f` | 切换满宽 | 最大化列 | 切换全屏 |
| `Alt+Shift+f` | 切换满宽 | 切换全屏 | 最大化列 |
| `Alt+s` | 切换列的标签页布局 | 打开 Noctalia 控制中心 | 切换列的标签页布局 |
| `Alt+b` | 均分列宽 | | 均分列宽 |
| `Mod+T` | | 启动 Ghostty | |

如果 `Mod+T` 提示 Ghostty 未安装，请安装 Ghostty 并确认 `command -v ghostty` 能找到它。如果桌面通知服务不可用，提示会写到标准错误。chezmoi 提供 [Ghostty 配置](../dot_config/ghostty/config.ghostty)。

## 配置入口

| 平台 | 配置入口 | 当前状态 |
| --- | --- | --- |
| macOS | 本机 `~/.config/paneru/init.lua`、[Paneru 源配置](../dot_config/paneru/init.lua)、[TinyCast](../dot_config/tinycast/settings.json) | 统一键位已写入本机 Paneru，仓库模板尚未同步。 |
| NixOS | [Niri 源配置](../dot_config/niri/config.kdl) → `~/.config/niri/config.kdl` | chezmoi 仅在 NixOS 部署。源仓库发布更新后，在虚拟机执行 `chezmoi update`。 |
| Windows | [LeopardWM](../AppData/Roaming/leopardwm/config/config.toml)、[whkd](../dot_config/whkdrc)、uTools 应用设置 | LeopardWM 和 whkd 源配置已调整，Windows 上的应用状态待确认。 |
| UTM | 本机 Paneru 的 `windows.utm.bindings_passthrough` | UTM 的 Bundle ID 为 `com.utmapp.UTM`。匹配窗口有焦点时透传与 Paneru 冲突的键。 |

## 修改与验证

1. 先用上面的表确认动作、键位和作用范围。已有冲突时，核对该行是否属于平台特有键位。改动统一键位时同步更新本表。
2. 修改 Paneru 或 Niri 后核对 UTM 的透传清单。修改 LeopardWM 后核对 whkd 中已有的右 Alt 镜像和尺寸绑定。Windows 可用 `lwm query hotkeys` 核对生效键位。
3. 分别验证窗口聚焦、移动、尺寸、`Alt+d` 和启动器。跨屏测试使用两个并排的显示器。在 UTM 中测试一次，再切回 macOS 验证 Paneru 恢复处理同名快捷键。
