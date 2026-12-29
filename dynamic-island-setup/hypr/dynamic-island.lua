-- ───────── Dynamic Island (Quickshell) ─────────
-- Guárdalo como ~/.config/hypr/dynamic-island.lua y en hyprland.lua añade:
--     require("dynamic-island")

-- Colores de pywal (los genera la plantilla ~/.config/wal/templates/colors-hyprland.lua)
local ok, c = pcall(dofile, os.getenv("HOME") .. "/.cache/wal/colors-hyprland.lua")
if not ok or type(c) ~= "table" then
    c = { color0 = "rgb(444444)", color4 = "rgb(8ab4f8)", color5 = "rgb(c58af9)" }
end

hl.config({
    general = {
        col = {
            active_border   = { colors = { c.color4, c.color5 }, angle = 45 },
            inactive_border = c.color0,
        },
    },
})

-- Arranque
hl.on("hyprland.start", function()
    hl.exec_cmd("qs -c dynamic-island")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
    hl.exec_cmd("~/.config/quickshell/dynamic-island/scripts/restore-wallpaper.sh")
end)

-- Abrir paneles
local island = "qs -c dynamic-island ipc call island"
local function go(keys, arg)
    hl.bind(keys, hl.dsp.exec_cmd(island .. " " .. arg))
end

go("SUPER + D", "toggle home")
go("SUPER + SHIFT + A", "toggle volume")
go("SUPER + SHIFT + M", "toggle media")
go("SUPER + N", "toggle notifications")
go("SUPER + SHIFT + B", "toggle bluetooth")
go("SUPER + W", "toggle wifi")
go("SUPER + K", "toggle kdeconnect")
go("SUPER + SHIFT + V", "toggle clipboard")
go("SUPER + SHIFT + W", "toggle wallpapers")

-- Teclas multimedia (la isla muestra el OSD sola)
local rep = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), rep)
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%-"), rep)
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -c backlight set 5%+"), rep)
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -c backlight set 5%-"), rep)
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd(island .. " playpause"), { locked = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd(island .. " next"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd(island .. " previous"), { locked = true })

-- Glass: real blur behind the island (needs decoration.blur enabled, which is the default).
-- The island draws a translucent background; ignore_alpha keeps the empty part of its
-- window (fully transparent) from being blurred.
hl.layer_rule({
    name = "dynamic-island-glass",
    match = { namespace = "dynamic-island" },
    blur = true,
    ignore_alpha = 0.2,
})
