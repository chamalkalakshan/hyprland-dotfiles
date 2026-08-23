-- User Hyprland settings (loaded last by ~/.config/hypr/hyprland.lua).
-- Works on desktops and laptops; the Nvidia block only applies with the Nvidia driver.

-- Layout: default dwindle, but a lone window keeps a 16:9 shape (centred on
-- an ultrawide; no visible effect on a 16:9 screen).
hl.config({
    layout = {
        single_window_aspect_ratio = { 16, 9 },
    },
})

-- Monitor: Hyprland's "preferred" mode may not be the refresh rate you want.
-- Uncomment and fill in yours (see `hyprctl monitors`), e.g.:
-- hl.monitor({
--     output   = "DP-1",            -- or "desc:<make model serial>" to match one screen only
--     mode     = "3440x1440@100",
--     position = "auto",
--     scale    = 1,
-- })

-- Nvidia: only where the Nvidia driver is loaded, so the same file works on
-- any machine.
local nv = io.open("/proc/driver/nvidia/version")
if nv then
    nv:close()
    hl.env("LIBVA_DRIVER_NAME", "nvidia")
    hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
    hl.env("NVD_BACKEND", "direct")
end

-- Desktop widgets + buddy (~/.config/quickshell/desk-widgets): frosted glass
-- behind the cards, and start them with Hyprland.
hl.layer_rule({ match = { namespace = "desk-widgets" }, blur = true, ignore_alpha = 0.3 })
hl.on("hyprland.start", function()
    hl.exec_cmd("qs -c desk-widgets -d")
end)

-- Dolphin in Hyprland: with this its "Open With" menu lists all apps
-- (it reads /etc/xdg/menus/plasma-applications.menu).
hl.env("XDG_MENU_PREFIX", "plasma-")

-- Clipboard (Super+V): own picker with a "Clear clipboard history" entry on
-- top (~/.local/bin/clipboard-menu). Falls back to Caelestia's if missing.
local clipmenu = os.getenv("HOME") .. "/.local/bin/clipboard-menu"
local cm = io.open(clipmenu)
if cm then
    cm:close()
    hl.unbind("SUPER + V")
    hl.bind("SUPER + V", hl.dsp.exec_cmd("pkill fuzzel || " .. clipmenu))
end

-- Snappy window animations (overrides ~/.config/hypr/hyprland/animations.lua).
-- Speed is in 100 ms units (Caelestia default 5 = 0.5 s). Delete this block
-- to go back to Caelestia's animations.
hl.curve("snapPop",   { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } }) -- slight overshoot
hl.curve("snapOut",   { type = "bezier", points = { { 0.3, 0 }, { 0.8, 0.15 } } })
hl.curve("snapQuick", { type = "bezier", points = { { 0.15, 0 }, { 0.1, 1 } } })
hl.animation({ leaf = "windowsIn",   enabled = true, speed = 3.5, bezier = "snapPop",   style = "popin 85%" })
hl.animation({ leaf = "windowsOut",  enabled = true, speed = 2.5, bezier = "snapOut",   style = "popin 85%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 3.5, bezier = "snapPop" })
hl.animation({ leaf = "workspaces",  enabled = true, speed = 3.5, bezier = "snapQuick", style = "slide" })
hl.animation({ leaf = "fade",        enabled = true, speed = 4,   bezier = "snapQuick" })
hl.animation({ leaf = "border",      enabled = true, speed = 4,   bezier = "snapQuick" })

-- A window alone on a workspace floats, smaller and centred (terminals
-- 1400x900, other apps 2200x1240); when another window joins it goes back to
-- tiling (~/.local/bin/lone-window-float). Skipped if the script is missing.
local lonewin = os.getenv("HOME") .. "/.local/bin/lone-window-float"
local lw = io.open(lonewin)
if lw then
    lw:close()
    hl.on("hyprland.start", function()
        hl.exec_cmd(lonewin)
    end)
end
