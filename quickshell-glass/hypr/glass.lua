-- Glass widgets (Quickshell): launcher, power menu, music card
-- Saved as ~/.config/hypr/glass.lua. In hyprland.lua add:   require("glass")

local glass = "@BIN@"

-- Autostart
hl.on("hyprland.start", function()
    hl.exec_cmd(glass .. " daemon")
end)

-- Keys. SUPER+M is Hyprland's example 'exit' bind: remove that one if you have it.
hl.bind("SUPER + A",                hl.dsp.exec_cmd(glass .. " launcher"))
hl.bind("SUPER + BACKSPACE",     hl.dsp.exec_cmd(glass .. " power"))
hl.bind("SUPER + M",         hl.dsp.exec_cmd(glass .. " music"))
hl.bind("SUPER + CTRL + SHIFT + M", hl.dsp.exec_cmd(glass .. " music pin"))

-- Real blur behind the glass. ignore_alpha keeps the empty (fully transparent) part of each
-- window from being blurred. Hyprland's own layer animation is off: the widgets animate themselves.
hl.layer_rule({
    name = "glass-widgets",
    match = { namespace = "^glass-(launcher|power|music)$" },
    blur = true,
    ignore_alpha = 0.2,
    no_anim = true,
})
