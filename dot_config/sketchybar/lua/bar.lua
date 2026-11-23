package.cpath = package.cpath .. ";" .. os.getenv("HOME") .. "/.local/share/sketchybar_lua/?.so"
local sbar = require("sketchybar")

local color = {
  base = 0xff1e1e2e,
  surface = 0xff313244,
  text = 0xffcdd6f4,
  muted = 0xff7f849c,
  accent = 0xffcba6f7,
  sky = 0xff89dceb,
  green = 0xffa6e3a1,
  yellow = 0xfff9e2af,
  red = 0xfff38ba8,
}

local app_icons = {
  ["Brave Browser"] = ":brave_browser:",
  ["ChatGPT"] = ":chatgpt:",
  ["Ghostty"] = ":ghostty2:",
  ["Logseq"] = ":logseq:",
  ["Microsoft Edge"] = ":microsoft_edge:",
  ["Microsoft Excel"] = ":microsoft_excel:",
  ["Microsoft Outlook"] = ":microsoft_outlook:",
  ["Microsoft PowerPoint"] = ":microsoft_powerpoint:",
  ["Microsoft Word"] = ":microsoft_word:",
  ["Obsidian"] = ":obsidian:",
  ["微信"] = ":wechat:",
  ["网易云音乐"] = ":netease_music:",
  ["Zed"] = ":zed:",
}

sbar.begin_config()
sbar.bar({ position = "top", height = 44, margin = 0, padding_left = 14,
  padding_right = 14, notch_width = 230, color = 0x001e1e2e, display = "main" })
sbar.default({
  padding_left = 4, padding_right = 4,
  icon = { font = "Hack Nerd Font:Bold:14.0", color = color.text },
  label = { font = "SF Pro:Semibold:13.0", color = color.text },
})
sbar.add("event", "aerospace_workspace_change")
sbar.add("event", "aerospace_mode_change")

local spaces = {}
local left_members = {}
for sid = 1, 9 do
  local name = "space." .. sid
  local item = sbar.add("item", name, {
    position = "left",
    icon = { string = tostring(sid), color = color.muted,
      padding_left = 6, padding_right = 6 },
    label = { drawing = false, font = "sketchybar-app-font:Regular:14.0",
      color = color.muted, padding_left = 0, padding_right = 6 },
    background = { drawing = false, color = color.accent,
      corner_radius = 1, height = 2, y_offset = -14 },
  })
  item:subscribe("mouse.clicked", function()
    sbar.exec("aerospace workspace " .. sid)
  end)
  spaces[sid] = item
  left_members[#left_members + 1] = name
end

local front_app = sbar.add("item", "front_app", {
  position = "left",
  icon = { drawing = false },
  label = { font = "SF Pro:Black:12.0" },
})
front_app:subscribe("front_app_switched", function(env)
  front_app:set({ label = { string = env.INFO } })
end)
left_members[#left_members + 1] = "front_app"

local mode_item = sbar.add("item", "mode_indicator", {
  position = "left", drawing = false, updates = true,
  icon = { drawing = false },
  label = { color = color.yellow, font = "SF Pro:Bold:11.0" },
})
local function show_mode(mode)
  mode = tostring(mode or ""):match("^%s*(.-)%s*$")
  mode_item:set({ drawing = mode ~= "" and mode ~= "main",
    label = { string = "[" .. mode .. "]" } })
end
mode_item:subscribe("aerospace_mode_change", function(env)
  show_mode(env.MODE)
end)
left_members[#left_members + 1] = "mode_indicator"

local clock = sbar.add("item", "clock", {
  position = "right", padding_left = 12, padding_right = 10,
  icon = { drawing = false },
  label = { font = "SF Pro:Semibold:14.0" }, update_freq = 10,
})
local function update_clock()
  clock:set({ label = { string = os.date("%b %d, %I:%M %p") } })
end
clock:subscribe({ "routine", "forced" }, update_clock)
clock:subscribe("mouse.clicked", function()
  sbar.exec("open /System/Applications/Calendar.app")
end)

local cpu = sbar.add("item", "cpu", {
  position = "right", drawing = false, updates = true, update_freq = 30,
  padding_left = 8, padding_right = 8,
  icon = { string = "󰻠", color = color.yellow,
    font = "Hack Nerd Font:Bold:18.0", width = 18 },
  label = { padding_left = 3 },
})
local function update_cpu()
  sbar.exec("top -l 1 -n 0 | grep 'CPU usage:'", function(output)
    local user, system = tostring(output):match("([%d.]+)%% user, ([%d.]+)%% sys")
    if not user or not system then return end
    local percent = math.floor(tonumber(user) + tonumber(system) + 0.5)
    cpu:set({ drawing = true, label = { string = percent .. "%" } })
  end)
end
cpu:subscribe({ "routine", "forced", "system_woke" }, update_cpu)
cpu:subscribe("mouse.clicked", function()
  sbar.exec("open '/System/Applications/Utilities/Activity Monitor.app'")
end)

local memory = sbar.add("item", "memory", {
  position = "right", drawing = false, updates = true, update_freq = 60,
  padding_left = 8, padding_right = 8,
  icon = { string = "󰍛", color = color.sky,
    font = "Hack Nerd Font:Bold:18.0", width = 18 },
  label = { padding_left = 3 },
})
local function update_memory()
  sbar.exec("memory_pressure -Q", function(output)
    local free = tostring(output):match("System%-wide memory free percentage: (%d+)%%")
    if not free then return end
    memory:set({ drawing = true, label = { string = free .. "% free" } })
  end)
end
memory:subscribe({ "routine", "forced", "system_woke" }, update_memory)
memory:subscribe("mouse.clicked", function()
  sbar.exec("open '/System/Applications/Utilities/Activity Monitor.app'")
end)

local volume = sbar.add("item", "volume", {
  position = "right", padding_left = 8, padding_right = 8,
  icon = { color = color.sky, font = "Hack Nerd Font:Bold:18.0", width = 18 },
  label = { padding_left = 3 },
})
volume:subscribe("volume_change", function(env)
  local value = tonumber(env.INFO) or 0
  local icon = value == 0 and "󰖁" or (value < 30 and "󰕿" or (value < 60 and "󰖀" or "󰕾"))
  volume:set({ icon = { string = icon }, label = { string = tostring(value) .. "%" } })
end)

local battery = sbar.add("item", "battery", {
  position = "right", padding_left = 8, padding_right = 8,
  icon = { font = "Hack Nerd Font:Bold:18.0", width = 18 },
  label = { padding_left = 3 }, update_freq = 120,
})
local function update_battery()
  sbar.exec("pmset -g batt", function(output)
    local charge = tonumber(output:match("(%d+)%%"))
    if not charge then return end
    local icon = output:find("AC Power") and "" or
      (charge >= 90 and "" or charge >= 60 and "" or charge >= 30 and "" or "")
    local tint = charge < 20 and color.red or (charge < 60 and color.yellow or color.green)
    battery:set({ icon = { string = icon, color = tint },
      label = { string = charge .. "%" } })
  end)
end
battery:subscribe({ "routine", "forced", "system_woke", "power_source_change" }, update_battery)

local island = { drawing = true, color = 0xd11e1e2e,
  border_color = 0x8045475a, border_width = 1,
  corner_radius = 12, height = 34, padding_left = 8, padding_right = 8 }
sbar.add("bracket", "left_island", left_members, { background = island })
sbar.add("bracket", "right_island", { "clock", "cpu", "memory", "volume", "battery" }, { background = island })

local observer = sbar.add("item", "workspace_observer", { drawing = false, updates = true, update_freq = 60 })
local function update_spaces()
  sbar.exec("aerospace list-workspaces --focused", function(focused)
    focused = tonumber(tostring(focused):match("%d+"))
    sbar.exec("aerospace list-windows --all --format '%{workspace}|%{app-name}'", function(output)
      local apps = {}
      local seen = {}
      for line in tostring(output):gmatch("[^\r\n]+") do
        local sid_text, app = line:match("^(%d+)|(.+)$")
        local sid = tonumber(sid_text)
        if sid and app then
          apps[sid] = apps[sid] or {}
          seen[sid] = seen[sid] or {}
          local glyph = app_icons[app]
          if glyph and not seen[sid][glyph] and #apps[sid] < 2 then
            apps[sid][#apps[sid] + 1] = glyph
            seen[sid][glyph] = true
          end
        end
      end
      for sid, item in ipairs(spaces) do
        local active = sid == focused
        local glyphs = apps[sid] and table.concat(apps[sid], " ") or ""
        item:set({
          drawing = active or apps[sid] ~= nil,
          background = { drawing = active },
          icon = { color = active and color.text or color.muted },
          label = { drawing = glyphs ~= "", string = glyphs },
        })
      end
    end)
  end)
end
observer:subscribe({ "aerospace_workspace_change", "space_windows_change", "routine", "forced" }, update_spaces)

sbar.hotload(true)
sbar.end_config()
update_spaces()
update_clock()
update_cpu()
update_memory()
update_battery()
sbar.exec("aerospace list-windows --focused --format '%{app-name}'", function(name)
  front_app:set({ label = { string = tostring(name):gsub("%s+$", "") } })
end)
sbar.exec("aerospace list-modes --current", show_mode)
sbar.event_loop()
