-- Paneru 配置
-- 保存后自动重新加载。

-- 1. 动画、窗口布局与工作区
local workspace_count = 9

paneru.setup {
    default_workspaces = workspace_count,

    options = {
        -- 动画。数值越大收尾越快，0.0 关闭窗口动画。
        animation_speed = 50.0,
        virtual_workspace_animations = false,

        -- 窗口布局。⌥R 按顺序循环预设列宽。
        preset_column_widths = { 0.5, 0.9, 1.0 },
        preset_stack_heights = { 0.25, 0.5, 0.75 },

        window_resize_cycle = true,
        window_resize_step = 0.05,
        sliver_width = 5,

        -- 焦点与鼠标。
        focus_follows_mouse = false,
        mouse_follows_focus = false,
        window_hidden_ratio = 0.0,

        -- 虚拟工作区。
        reap_empty_workspaces = false,
        create_virtual_workspace_automatically = false,
        insert_windows_mid_strip = true,
    },

    -- 屏幕边缘的留白。
    padding = {
        top = 8,
        bottom = 8,
        left = 8,
        right = 8,
    },

    -- 新窗口默认宽度与窗口间距。
    windows = {
        default = {
            title = ".*",
            width = 0.5,
            horizontal_padding = 4,
            vertical_padding = 4,
        },
        utm = {
            title = ".*",
            bundle_id = "com.utmapp.UTM",
            -- 仅在 UTM 窗口有焦点时透传与 Niri 重叠的按键。
            bindings_passthrough = {
                "alt - h",
                "alt - l",
                "alt - j",
                "alt - k",
                "alt + shift - h",
                "alt + shift - j",
                "alt + shift - k",
                "alt + shift - l",
                "alt - d",
                "alt - leftarrow",
                "alt - rightarrow",
                "alt - f",
                "alt + shift - f",
                "alt + shift - q",
                "alt - v",
                "alt + shift - v",
                "alt - s",
                "alt - r",
                "alt - c",
                "alt + ctrl - h",
                "alt + ctrl - l",
                "alt + ctrl - j",
                "alt + ctrl - k",
                "alt - o",
                "alt + shift - r",
                "alt - 1",
                "alt + shift - 1",
                "alt - 2",
                "alt + shift - 2",
                "alt - 3",
                "alt + shift - 3",
                "alt - 4",
                "alt + shift - 4",
                "alt - 5",
                "alt + shift - 5",
                "alt - 6",
                "alt + shift - 6",
                "alt - 7",
                "alt + shift - 7",
                "alt - 8",
                "alt + shift - 8",
                "alt - 9",
                "alt + shift - 9",
            },
        },
    },

    -- 触控板手势。
    swipe = {
        sensitivity = 0.4,
        deceleration = 4.0,
        continuous = false,

        gesture = {
            fingers_count = 3,
            direction = "Natural",
            vertical = false,
            paging = false,
        },
    },

    -- 工作区由 SketchyBar 显示。
    decorations = {
        workspace_popup_status = false,
    },

    -- 启动时恢复已有窗口布局。
    restore = {
        enabled = true,
        startup_grace_ms = 2000,
    },
}

-- 2. 快捷键

-- 聚焦窗口

-- 按当前工作区的窗口顺序循环。同一个窗口 ID 只访问一次。
local function cycle_window(ws, step)
    local id = ws:focused()
    local workspace = ws:current()
    if not id or not workspace then return end

    local order, seen = {}, {}
    local current
    for _, window in ipairs(ws:workspace_windows(workspace)) do
        if not seen[window.id] then
            seen[window.id] = true
            order[#order + 1] = window.id
            if window.id == id then current = #order end
        end
    end

    if current and #order > 1 then
        local index = (current - 1 + step) % #order + 1
        return ws:focus(order[index])
    end
end

paneru.bind("alt - h", function(ws)
    return cycle_window(ws, -1)
end)

paneru.bind("alt - l", function(ws)
    return cycle_window(ws, 1)
end)

-- 保留堆叠内的上下导航。
paneru.bind("alt - j", "window focus south")
paneru.bind("alt - k", "window focus north")

-- 移动窗口

paneru.bind("alt + shift - h", "window swap west")
paneru.bind("alt + shift - j", "window swap south")
paneru.bind("alt + shift - k", "window swap north")
paneru.bind("alt + shift - l", "window swap east")

-- 切换工作区与发送窗口

-- 记录上一个工作区，供 ⌥D 使用。
local function switch_workspace(ws, target)
    local current = ws:current()

    if current == target then
        return
    end

    paneru.state.set("previous_workspace", current)

    return ws:view(target)
end

-- ⌥1–9 切换工作区。
-- ⌥⇧1–9 发送窗口，焦点留在当前工作区。
for i = 1, workspace_count do
    local target = i

    paneru.bind("alt - " .. target, function(ws)
        return switch_workspace(ws, target)
    end)

    paneru.bind("alt + shift - " .. target, function(ws)
        local id = ws:focused()

        if id then
            return ws:shift(id, target, false)
        end
    end)
end

-- 在最近切换的两个工作区之间往返。
paneru.bind("alt - d", function(ws)
    local previous = paneru.state.get("previous_workspace")

    if previous then
        return switch_workspace(ws, previous)
    end
end)

-- 上一个编号，首尾循环。
paneru.bind("alt - leftarrow", function(ws)
    local current = ws:current()
    local target = (current - 2) % workspace_count + 1

    return switch_workspace(ws, target)
end)

-- 下一个编号，首尾循环。
paneru.bind("alt - rightarrow", function(ws)
    local current = ws:current()
    local target = current % workspace_count + 1

    return switch_workspace(ws, target)
end)

-- 窗口状态与关闭

-- 切换全宽。
paneru.bind("alt - f", "window fullwidth")
paneru.bind("alt + shift - f", "window fullwidth")

-- 在平铺和浮动之间切换。
paneru.bind("alt + shift - space", "window manage")

-- 通过 macOS 的 ⌘W 关闭当前窗口。
paneru.bind("alt + shift - q", function()
    os.execute([[
        /usr/bin/osascript -e \
        'tell application "System Events" to keystroke "w" using command down' \
        >/dev/null 2>&1 &
    ]])
end)

-- 堆叠、标签页与列宽

-- 在独立列和左侧堆叠之间切换。
paneru.bind("alt - v", function(ws)
    local id = ws:focused()
    if not id then return end

    local columns = ws:columns()
    for index, column in ipairs(columns) do
        for _, window in ipairs(column) do
            if window == id then
                if #column > 1 then
                    return ws:unstack(id)
                end

                local left = columns[index - 1]
                if left then
                    return ws:stack(id, left[1])
                end
                return
            end
        end
    end
end)

-- 从堆叠中拆出当前窗口。
paneru.bind("alt + shift - v", "window unstack")

-- 切换堆叠的标签页显示。
paneru.bind("alt - s", "window tabbeddisplay")

-- 将列宽统一为当前列宽。
paneru.bind("alt - b", "window balance")

-- 将当前列与相邻列各设为可用区域的一半。优先配对左侧列。
paneru.bind("alt + shift - b", function(ws)
    local id = ws:focused()
    local workspace = ws:current()
    if not id or not workspace or ws:workspace_of(id) ~= workspace then return end

    local index = ws:column_of(id)
    if not index then return end

    local columns = ws:columns()
    local adjacent = columns[index - 1] or columns[index + 1]
    if adjacent and adjacent[1] ~= id then
        return ws:width(adjacent[1], 0.5):width(id, 0.5)
    end
end)

-- 检查应用最终接受的窗口宽度。查询在后台等待布局稳定后执行。
local function report_wide_columns(workspace, native_space, target, ids)
    local command = ([=[
        (
            /bin/sleep 1
            message=$(/opt/homebrew/bin/paneru query virtual-workspaces 2>/dev/null |
                /opt/homebrew/bin/jq -r --argjson workspace %d --argjson space %d \
                    --argjson target %d --argjson ids '[%s]' '
                    [ .[] | select(.number == $workspace and .native_workspace_id == $space)
                      | .windows[]
                      | select(.window_id as $id | $ids | index($id))
                      | select(.frame.width > $target + 1) ]
                    | unique_by(.window_id)
                    | map("\(.app_name) 多 \(.frame.width - $target) 点")
                    | join("；")
                ')
            if [ -n "$message" ]; then
                /usr/bin/osascript -e 'on run argv' \
                    -e 'display notification (item 1 of argv) with title "Paneru 半宽校准"' \
                    -e 'end run' "$message"
            fi
        ) >/dev/null 2>&1 &
    ]=]):format(workspace, native_space, target, table.concat(ids, ","))
    os.execute(command)
end

-- 校准当前工作区的近半宽列。保留小于 45% 或大于 55% 的列。
local function fit_workspace_columns(ws)
    local workspace = ws:current()
    local active = paneru.query_active()
    if not workspace or not active or not active.native_workspace_id then return end

    local ids = {}
    local target
    local layout = ws
    for _, column in ipairs(ws:columns()) do
        local id = column[1]
        local window = id and ws:window(id)
        local display = window and ws:display_of(id)
        if display and window.frame and display.width > 0 then
            local width = window.frame.width / display.width
            if width >= 0.45 and width <= 0.55 then
                local padding = paneru.config.padding
                target = math.floor((display.width - padding.left - padding.right) / 2 + 0.5)
                ids[#ids + 1] = id
                layout = layout:width(id, 0.5)
            end
        end
    end

    if #ids == 0 then
        paneru.flash("当前工作区没有接近半宽的列")
        return
    end

    paneru.log(("半宽校准：工作区 %d，%d 列，目标约 %d 点"):format(workspace, #ids, target))
    report_wide_columns(workspace, active.native_workspace_id, target, ids)
    return layout
end
paneru.bind("alt - 0", fit_workspace_columns)

-- 按预设顺序循环列宽。
paneru.bind("alt - r", "window resize")

-- 居中当前窗口。
paneru.bind("alt - c", "window center")

-- 微调窗口尺寸

paneru.bind("alt + ctrl - h", "window step shrink")
paneru.bind("alt + ctrl - l", "window step grow")

paneru.bind("alt + ctrl - j", "window vertical step grow")
paneru.bind("alt + ctrl - k", "window vertical step shrink")

-- 启动 Ghostty

paneru.bind("alt - return", function()
    os.execute("/usr/bin/open -a Ghostty &")
end)

-- 概览与重启 Paneru

-- 打开或关闭工作区概览。
paneru.bind("alt - o", "overview")

-- 重启 Paneru。
paneru.bind("alt + shift - r", "restart")

-- 3. 应用分配
-- 左边是 Bundle ID，右边是目标工作区编号。
local app_workspaces = {
    ["com.brave.Browser"]        = 1,
    ["org.chromium.Thorium"]     = 1,
    ["com.microsoft.Outlook"]    = 2,
    ["com.microsoft.teams2"]     = 3,
    ["com.microsoft.Word"]       = 4,
    ["com.microsoft.Powerpoint"] = 4,
    ["com.microsoft.Excel"]      = 4,
    ["com.mitchellh.ghostty"]    = 5,
    ["com.apple.MobileSMS"]      = 6,
    ["tv.plex.plexamp"]          = 7,
}

-- 新建平铺窗口时应用上表规则。
paneru.on("window_spawned", function(event, ws)
    local target = app_workspaces[event.bundle_id]

    if not target or event.floating or not event.managed then
        return
    end

    if ws:workspace_of(event.window_id) ~= target then
        return ws:shift(event.window_id, target, false)
    end
end)
