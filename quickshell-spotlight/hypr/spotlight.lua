-- Spotlight launcher (Quickshell)
-- Saved as ~/.config/hypr/spotlight.lua. In hyprland.lua add:   require("spotlight")

local spot = "@BIN@"

-- Autostart
hl.on("hyprland.start", function()
    hl.exec_cmd(spot .. " daemon")
end)

-- Open / close
hl.bind("SUPER + SPACE", hl.dsp.exec_cmd(spot .. " toggle"))
hl.bind("ALT + SPACE",   hl.dsp.exec_cmd(spot .. " toggle"))

-- Jump straight into a mode
hl.bind("SUPER + CTRL + V",  hl.dsp.exec_cmd(spot .. " query 'cb '"))  -- clipboard history (SUPER+SHIFT+V is the island's)
hl.bind("SUPER + SHIFT + F", hl.dsp.exec_cmd(spot .. " query '/'"))    -- file search

-- Glass: real blur behind the launcher. Hyprland's own layer animation would stack on top of
-- the launcher's morph animation, so it is switched off.
hl.layer_rule({
    name = "spotlight-glass",
    match = { namespace = "spotlight" },
    blur = true,
    ignore_alpha = 0.2,
    no_anim = true,
})
