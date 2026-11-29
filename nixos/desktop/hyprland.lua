-- Hyprland config. Only settings that differ from Hyprland's defaults.
-- Home Manager adds the systemd session hooks above this file.
-- Reference: https://wiki.hypr.land/configuring/

local mainMod = "SUPER"
local terminal = "ghostty +new-window"
local browser = "chromium --new-window"
local menu = "qs ipc call launcher toggle"
local powermenu = "qs ipc call launcher power"

hl.monitor({ output = "DP-1", mode = "3840x2160@144", position = "auto", scale = 1.5 })

hl.config({
  general = {
    gaps_in = 1,
    gaps_out = 1,
    col = {
      active_border = { colors = { "rgba(7aa2f7ee)", "rgba(bb9af7ee)" }, angle = 45 },
      inactive_border = "rgba(414868aa)",
    },
    allow_tearing = true,
  },

  decoration = {
    rounding = 10,
    shadow = { color = "rgba(1a1b26ee)" },
    blur = { size = 3 },
  },

  dwindle = { preserve_split = true },

  input = {
    kb_options = "compose:caps",
    repeat_rate = 60,
    repeat_delay = 300,
    natural_scroll = true,
    touchpad = { natural_scroll = true },
  },

  misc = {
    disable_hyprland_logo = true,
    vrr = 2, -- fullscreen only
  },

  render = {
    direct_scanout = 2, -- games only
    cm_auto_hdr = 0, -- HDR video in fullscreen would modeset to 8-bit HDR and wash out
  },

  xwayland = { force_zero_scaling = true },
})

-- Animations

hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.curve("linear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })
hl.curve("almostLinear", { type = "bezier", points = { { 0.5, 0.5 }, { 0.75, 1 } } })
hl.curve("quick", { type = "bezier", points = { { 0.15, 0 }, { 0.1, 1 } } })

local function animate(leaf, speed, bezier, style)
  hl.animation({ leaf = leaf, enabled = true, speed = speed, bezier = bezier, style = style })
end

animate("global", 10, "default")
animate("border", 5.39, "easeOutQuint")
animate("windows", 4.79, "easeOutQuint")
animate("windowsIn", 4.1, "easeOutQuint", "popin 87%")
animate("windowsOut", 1.49, "linear", "popin 87%")
animate("fadeIn", 1.73, "almostLinear")
animate("fadeOut", 1.46, "almostLinear")
animate("fade", 3.03, "quick")
animate("layers", 3.81, "easeOutQuint")
animate("layersIn", 4, "easeOutQuint", "fade")
animate("layersOut", 1.5, "linear", "fade")
animate("fadeLayersIn", 1.79, "almostLinear")
animate("fadeLayersOut", 1.39, "almostLinear")
animate("workspaces", 1.94, "almostLinear", "fade")
animate("workspacesIn", 1.21, "almostLinear", "fade")
animate("workspacesOut", 1.94, "almostLinear", "fade")

-- Rules

hl.window_rule({
  name = "fullscreen-game",
  match = { fullscreen = true },
  content = "game",
  no_blur = true,
  no_shadow = true,
  no_anim = true,
  border_size = 0,
  rounding = 0,
})

hl.layer_rule({
  name = "blur-bar",
  match = { namespace = "bar" },
  blur = true,
  ignore_alpha = 0,
})

-- Keybinds

local function run(cmd)
  return hl.dsp.exec_cmd(cmd)
end

hl.bind(mainMod .. " + Q", run(terminal))
hl.bind(mainMod .. " + B", run(browser))
hl.bind(mainMod .. " + R", run(menu))
hl.bind(mainMod .. " + L", run("hyprlock"))
hl.bind(mainMod .. " + SHIFT + L", run(powermenu))
hl.bind(mainMod .. " + C", hl.dsp.window.close())
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"))
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen())

-- Swallow Alt+Space so it never reaches apps.
hl.bind("ALT + SPACE", hl.dsp.no_op())

-- Screenshots
hl.bind("PRINT", run("hyprshot -m region"))
hl.bind("SHIFT + PRINT", run("hyprshot -m window"))
hl.bind("CTRL + PRINT", run("hyprshot -m output"))

-- Hex: hold F9 to dictate (Hyprland ignores the key set in Hex)
hl.bind("F9", run("hex dictation start"))
hl.bind("F9", run("hex dictation stop"), { release = true })

-- Focus
for _, dir in ipairs({ "left", "right", "up", "down" }) do
  hl.bind(mainMod .. " + " .. dir, hl.dsp.focus({ direction = dir }))
end

-- Workspaces 1-10 (key 0 is workspace 10)
for i = 1, 10 do
  local key = i % 10
  hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
  hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Scroll through workspaces
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- Move and resize with the mouse
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Media keys work on the lock screen too
local volume = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume", run("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), volume)
hl.bind("XF86AudioLowerVolume", run("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), volume)
hl.bind("XF86AudioMute", run("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), volume)
hl.bind("XF86AudioMicMute", run("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), volume)

local media = { locked = true }
hl.bind("XF86AudioNext", run("playerctl next"), media)
hl.bind("XF86AudioPause", run("playerctl play-pause"), media)
hl.bind("XF86AudioPlay", run("playerctl play-pause"), media)
hl.bind("XF86AudioPrev", run("playerctl previous"), media)
