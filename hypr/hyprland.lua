-- Hyprland 0.56.1 — config en Lua, OPTIMIZADA PARA BATERÍA Y CPU
-- Cambios marcados con [BAT] (ahorro) y [FIX] (errores corregidos).

---@module 'hl'

-- Paquetes necesarios para nueva instalación
-- sudo pacman -S hyprland hyprshot waybar rofi swaync hyprlock hypridle brightnessctl nvim kitty fastfetch brave audacity elisa thunar peaclock calcurse figlet playerctl quickshell thunar steam onlyoffice ark hyprshot
-- pywal
-- Chino:  sudo pacman -S fcitx5-im fcitx5-chinese-addons fcitx5-configtool
-- Fuentes chino: sudo pacman -S adobe-source-han-sans-cn-fonts adobe-source-han-serif-cn-fonts noto-fonts-cjk wqy-microhei wqy-microhei-lite wqy-bitmapfont wqy-zenhei ttf-arphic-ukai ttf-arphic-uming
-- yay -S nordzy-icon-theme-git

---------------------------------------------------------------------------
-- COLORES DE PYWAL
---------------------------------------------------------------------------
-- [FIX] Antes `ok_colors` nunca existía y `colors_hyprland` era local dentro
-- de un if/else, así que SIEMPRE se usaban los colores de respaldo. Ahora se
-- lee el archivo y se extraen las variables `$colorN = rgb(...)`/`rgba(...)`.
--
require("spotlight")
require("glass")
require("dynamic-island")
local function hex_to_argb(value)
if not value then return nil end
    local hex = value:match("rgba?%((%x+)%)")
    if not hex then return nil end
        if #hex == 6 then return "0xff" .. hex end
            if #hex == 8 then return "0x" .. hex:sub(7, 8) .. hex:sub(1, 6) end -- RRGGBBAA -> AARRGGBB
                return nil
                end

                local function load_wal_colors(path)
                local colors = {}
                local f = io.open(path, "r")
                if not f then return colors end
                    for line in f:lines() do
                        local name, value = line:match("^%s*%$(%w+)%s*=%s*(.-)%s*$")
                        if name then colors[name] = hex_to_argb(value) end
                            end
                            f:close()
                            return colors
                            end

                            local wal = load_wal_colors(os.getenv("HOME") .. "/.cache/wal/colors-hyprland.conf")
                            local color1 = wal.color1 or "0xff89b4fa"
                            local color2 = wal.color2 or "0xff313244"
                            local color3 = wal.color3 or "0xff181825"
                            local color4 = wal.color4 or "0xfff5c2e7"

                            ---------------------------------------------------------------------------
                            -- INTERRUPTORES DE AHORRO (cambia a true solo si te compensa el consumo)
                            ---------------------------------------------------------------------------
                            local use_glass      = false -- [BAT] plugin hyprglass: efecto de vidrio = shader pesado en GPU
                            local use_animations = true  -- animaciones sutiles y cortas (ver bloque ANIMACIONES); false = todo apagado

                            ---------------------------------------------------------------------------
                            -- MONITORES
                            ---------------------------------------------------------------------------
                            -- [BAT] Si tu panel es de alta tasa (120/144/165 Hz), bajarlo a 60 Hz es el
                            -- ahorro más grande que puedes hacer en pantalla. Mira tu modo con
                            -- `hyprctl monitors` y descomenta/ajusta (reemplaza el bloque de abajo):
                            -- hl.monitor({ output = "eDP-1", mode = "1920x1080@60", position = "0x0", scale = 1 })
                            hl.monitor({
                                output   = "",
                                mode     = "preferred",
                                position = "auto",
                                scale    = "auto",
                            })

                            ---------------------------------------------------------------------------
                            -- PROGRAMAS
                            ---------------------------------------------------------------------------
                            local mainMod = "SUPER"
                            local terminal = "kitty"
                            local fileManager = "walfm"
                            local browser = "firefox"
                            local notification = "swaync-client -t -sw"
                            local menu = "~/.config/rofi/themes/line.sh"
                            local logout = "~/.config/rofi/themes/powermenu.sh"

                            ---------------------------------------------------------------------------
                            -- VARIABLES DE ENTORNO
                            ---------------------------------------------------------------------------
                            hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
                            hl.env("QT_STYLE_OVERRIDE", "kvantum")
                            hl.env("HYPRCURSOR_THEME", "WinSur-Dark-Cursors")
                            -- OJO: un tamaño de 6 es diminuto (lo normal es 24). Lo dejo como lo tenías.
                            hl.env("XCURSOR_SIZE", 6)
                            hl.env("HYPRCURSOR_SIZE", 6)
                            -- [BAT] Se quitó WLR_NO_HARDWARE_CURSORS: Hyprland ya no usa wlroots, no hacía nada.

                            ---------------------------------------------------------------------------
                            -- PERMISOS
                            ---------------------------------------------------------------------------
                            -- TODO: manual review: permission = "/usr/(bin|local/bin)/grim", "screencopy", "allow"
                            -- TODO: manual review: permission = "/usr/(lib|libexec|lib64)/xdg-desktop-portal-hyprland", "screencopy", "allow"
                            -- TODO: manual review: permission = "/usr/(bin|local/bin)/hyprpm", "plugin", "allow"

                            ---------------------------------------------------------------------------
                            -- APARIENCIA
                            ---------------------------------------------------------------------------
                            hl.config({
                                general = {
                                    gaps_in = 4,
                                    gaps_out = 8,
                                    border_size = 2,
                                    resize_on_border = true,
                                    allow_tearing = false,
                                    layout = "dwindle",
                                    col = {
                                        active_border = { colors = { color4, color1 }, angle = 45 },
                                        inactive_border = color2,
                                    },
                                },
                            })

                            hl.config({
                                decoration = {
                                    rounding = 12,
                                    rounding_power = 2,
                                    active_opacity = 1.0,   -- [BAT] ventanas opacas = sin alpha-blend por frame
                                    inactive_opacity = 1.0,
                                    shadow = {
                                        enabled = false,    -- [BAT] sombras apagadas
                                        range = 3,
                                        render_power = 2,
                                        color = color3,
                                    },
                                    blur = {
                                        enabled = true,     -- se usa en rofi/thunar/swaync (layer rules)
                            size = 4,           -- [BAT] antes 8: el costo crece con el tamaño
                            passes = 2,
                            vibrancy = 0.0,
                            new_optimizations = true,
                            ignore_opacity = false,
                            xray = false,
                                    },
                                },
                            })

                            hl.config({
                                animations = {
                                    enabled = use_animations,
                                },
                            })

                            ---------------------------------------------------------------------------
                            -- ANIMACIONES SUTILES Y EQUILIBRADAS
                            ---------------------------------------------------------------------------
                            -- La velocidad (speed) va en décimas de segundo: menor = más rápida.
                            -- Todo dura ~0.3-0.4 s, sin rebotes ni efectos largos.
                            if use_animations then
                                -- Curvas: arranque rápido y frenado suave (se siente ágil, no "flotante")
                                hl.curve("smooth", { type = "bezier", points = { {0.23, 1}, {0.32, 1} } }) -- easeOutQuint
                                hl.curve("quick",  { type = "bezier", points = { {0.4, 0}, {0.2, 1} } })    -- ease in-out suave

                                -- Ventanas: aparecen con un pop muy ligero (94 %), cierran un pelo más rápido
                                hl.animation({ leaf = "windowsIn",   enabled = true, speed = 3.5, bezier = "smooth", style = "popin 94%" })
                                hl.animation({ leaf = "windowsOut",  enabled = true, speed = 3,   bezier = "quick",  style = "popin 94%" })
                                hl.animation({ leaf = "windowsMove", enabled = true, speed = 3.5, bezier = "smooth" })

                                -- Fundidos cortos
                                hl.animation({ leaf = "fade", enabled = true, speed = 3, bezier = "quick" })

                                -- Rofi, waybar, swaync, etc.
                                hl.animation({ leaf = "layersIn",  enabled = true, speed = 3,   bezier = "smooth", style = "popin 94%" })
                                hl.animation({ leaf = "layersOut", enabled = true, speed = 2.5, bezier = "quick",  style = "fade" })

                                -- Cambio de workspace: deslizamiento mínimo con fundido
                                hl.animation({ leaf = "workspaces",       enabled = true, speed = 3.5, bezier = "smooth", style = "slidefade 12%" })
                                hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 3.5, bezier = "smooth", style = "slidefadevert 12%" })

                                -- [BAT] El borde con gradiente rotando es una animación infinita: obliga a
                                -- redibujar para siempre y rompe el ahorro de VFR. Se deja apagada.
                                hl.animation({ leaf = "borderangle", enabled = false })
                                hl.animation({ leaf = "border",      enabled = true, speed = 4, bezier = "quick" })
                                end

                                hl.config({ dwindle = { preserve_split = true } })
                                hl.config({ master = { new_status = "master" } })

                                hl.config({
                                    misc = {
                                        disable_hyprland_logo = true,
                                        disable_splash_rendering = true,        -- [BAT] no dibuja el splash
                                        vrr = 1,                                -- [BAT] VRR en fullscreen (si el panel lo soporta)
                                animate_manual_resizes = false,         -- [BAT]
                                animate_mouse_windowdragging = false,   -- [BAT]
                                mouse_move_enables_dpms = true,         -- despierta la pantalla tras hypridle
                                key_press_enables_dpms = true,
                                    },
                                })

                                hl.config({
                                    render = {
                                        direct_scanout = true, -- [BAT] fullscreen sin composición extra. Si ves parpadeos, ponlo en false
                                    },
                                })

                                hl.config({
                                    cursor = {
                                        no_hardware_cursors = false, -- cursor por hardware = menos trabajo de GPU
                                    },
                                })

                                ---------------------------------------------------------------------------
                                -- INPUT
                                ---------------------------------------------------------------------------
                                hl.config({
                                    input = {
                                        kb_layout = "latam",
                                        follow_mouse = 1,
                                        sensitivity = 0,
                                        touchpad = {
                                            natural_scroll = true,
                                        },
                                    },
                                })

                                -- TODO: manual review: gesture = 3, "horizontal", "workspace"

                                hl.device({
                                    name = "epic-mouse-v1",
                                    sensitivity = -0.5,
                                })

                                ---------------------------------------------------------------------------
                                -- ATAJOS
                                ---------------------------------------------------------------------------
                                hl.bind(mainMod .. " + T", hl.dsp.exec_cmd(terminal))
                                hl.bind(mainMod .. " + Q", hl.dsp.window.close())
                                hl.bind(mainMod .. " + L", hl.dsp.exit())
                                hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
                                hl.bind(mainMod .. " + V", hl.dsp.window.float())
                                --hl.bind(mainMod .. " + A", hl.dsp.exec_cmd(menu))
                                hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
                                hl.bind(mainMod .. " + F", hl.dsp.exec_cmd(browser))
                                hl.bind(mainMod .. " + B", hl.dsp.exec_cmd("brave"))
                                hl.bind(mainMod .. " + G", hl.dsp.exec_cmd("godot"))
                                -- [FIX] El bind de logout estaba duplicado ("Backspace" y "BackSpace"); queda uno.
                                --hl.bind(mainMod .. " + BackSpace", hl.dsp.exec_cmd(logout))
                                hl.bind(mainMod .. " + N", hl.dsp.exec_cmd(notification))

                                hl.bind("PRINT", hl.dsp.exec_cmd("hyprshot -o ~/Imágenes/hyprshot -m region"))
                                hl.bind(mainMod .. " + PRINT", hl.dsp.exec_cmd("hyprshot -o ~/Imágenes/hyprshot -m window"))
                                hl.bind(mainMod .. " + SHIFT + PRINT", hl.dsp.exec_cmd("hyprshot -o ~/Imágenes/hyprshot -m output"))

                                hl.bind(mainMod .. " + left", hl.dsp.focus({ direction = "left" }))
                                hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
                                hl.bind(mainMod .. " + up", hl.dsp.focus({ direction = "up" }))
                                hl.bind(mainMod .. " + down", hl.dsp.focus({ direction = "down" }))

                                -- Workspaces 1-10 (más corto que 20 líneas repetidas; mismo resultado)
                                for i = 1, 10 do
                                    local key = i % 10 -- la tecla 0 va al workspace 10
                                    hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
                                    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
                                    end

                                    hl.bind(mainMod .. " + CTRL + right", hl.dsp.focus({ workspace = "+1" }))
                                    hl.bind(mainMod .. " + CTRL + left", hl.dsp.focus({ workspace = -1 }))

                                    hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"))
                                    hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

                                    hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
                                    hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))
                                    hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
                                    hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

                                    -- Multimedia
                                    hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
                                    hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
                                    hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
                                    hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })

                                    -- Rofi
                                    -- OJO: aquí se usa "wallpaper_rofi.sh" (guion bajo) y en el autostart
                                    -- "wallpaper-rofi.sh" (guion medio). Revisa cuál es el nombre real.
                                    hl.bind(mainMod .. " + TAB", hl.dsp.exec_cmd("~/.config/rofi/themes/window.sh"))

                                    ---------------------------------------------------------------------------
                                    -- REGLAS DE VENTANAS Y LAYERS
                                    ---------------------------------------------------------------------------
                                    hl.layer_rule({ match = { namespace = "rofi" }, animation = "popin" })

                                    hl.window_rule({
                                        match = { class = "kitty" },
                                        opacity = "0.85 0.85 "
                                    })
                                    hl.window_rule({
                                        match = {class = "aly-music-player"},
                                        opacity = "0.85 0.85"
                                    })
                                    hl.window_rule({
                                        match = { class = "thunar" },
                                        opacity = "0.85 0.85"
                                    })
                                    hl.window_rule({
                                        match = { class = "org.kde.elisa"},
                                        opacity = "0.85 0.85"
                                    })

                                    ---------------------------------------------------------------------------
                                    -- AUTOSTART (solo lo imprescindible: cada proceso residente consume batería)
                                    ---------------------------------------------------------------------------
                                    hl.on("hyprland.start", function()
                                    -- [BAT] hypridle: oscurece, bloquea, apaga pantalla y suspende por inactividad.
                                    -- Es el mayor ahorro real cuando dejas la laptop sin tocar. Ver hypridle.conf.
                                    hl.exec_cmd("hypridle")

                                    hl.exec_cmd("dex --autostart --environment Hyprland") -- revisa ~/.config/autostart: lanza TODO lo que haya ahí
                                    hl.exec_cmd("nm-applet")  -- [BAT] si el módulo de red de waybar te basta, quítalo
                                    hl.exec_cmd("waybar")
                                    -- awww (antes swww) es el nombre correcto; no era un typo.
                                    hl.exec_cmd("awww-daemon")
                                    -- [BAT] En tu script usa `--transition-type none`: las transiciones animadas
                                    -- de wallpaper disparan CPU/GPU en cada cambio.
                                    --hl.exec_cmd("~/.config/hypr/wallpaper-rofi.sh")

                                    hl.exec_cmd("XDG_MENU_PREFIX=arch- kbuildsycoca6")
                                    --hl.exec_cmd("nwg-dock-hyprland -d -i 36 -mb 5 -c \"" .. os.getenv("HOME") .. "/.config/rofi/themes/launcher.sh\" -lp start")
                                    hl.exec_cmd("fcitx5")

                                    -- [BAT] hyprpm solo si de verdad cargas plugins
                                    if use_glass then
                                        hl.exec_cmd("hyprpm reload -n")
                                        end

                                        -- [BAT] gsettings ahora corre UNA vez al inicio, no en cada recarga del config
                                        hl.exec_cmd("gsettings set org.gnome.desktop.interface color-scheme \"prefer-dark\"")
                                        hl.exec_cmd("gsettings set org.gnome.desktop.interface gtk-theme \"Simply_Circles_Dark_Envolved\"")
                                        end)


                                    -- HyprMod managed settings
                                    require("hyprland-gui")

                                    ~
                                    ❯ cat ~/.config/hypr/dynamic-island.lua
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


                                        ~
                                        ❯ cat ~/.config/hypr/hyprland.lua
                                        -- Hyprland 0.56.1 — config en Lua, OPTIMIZADA PARA BATERÍA Y CPU
                                        -- Cambios marcados con [BAT] (ahorro) y [FIX] (errores corregidos).

                                        ---@module 'hl'

                                        -- Paquetes necesarios para nueva instalación
                                        -- sudo pacman -S hyprland hyprshot waybar rofi swaync hyprlock hypridle brightnessctl nvim kitty fastfetch brave audacity elisa thunar peaclock calcurse figlet playerctl quickshell thunar steam onlyoffice ark hyprshot
                                        -- pywal
                                        -- Chino:  sudo pacman -S fcitx5-im fcitx5-chinese-addons fcitx5-configtool
                                        -- Fuentes chino: sudo pacman -S adobe-source-han-sans-cn-fonts adobe-source-han-serif-cn-fonts noto-fonts-cjk wqy-microhei wqy-microhei-lite wqy-bitmapfont wqy-zenhei ttf-arphic-ukai ttf-arphic-uming
                                        -- yay -S nordzy-icon-theme-git

                                        ---------------------------------------------------------------------------
                                        -- COLORES DE PYWAL
                                        ---------------------------------------------------------------------------
                                        -- [FIX] Antes `ok_colors` nunca existía y `colors_hyprland` era local dentro
                                        -- de un if/else, así que SIEMPRE se usaban los colores de respaldo. Ahora se
                                        -- lee el archivo y se extraen las variables `$colorN = rgb(...)`/`rgba(...)`.
                                        --
                                        require("spotlight")
                                        require("glass")
                                        require("dynamic-island")
                                        local function hex_to_argb(value)
                                        if not value then return nil end
                                            local hex = value:match("rgba?%((%x+)%)")
                                            if not hex then return nil end
                                                if #hex == 6 then return "0xff" .. hex end
                                                    if #hex == 8 then return "0x" .. hex:sub(7, 8) .. hex:sub(1, 6) end -- RRGGBBAA -> AARRGGBB
                                                        return nil
                                                        end

                                                        local function load_wal_colors(path)
                                                        local colors = {}
                                                        local f = io.open(path, "r")
                                                        if not f then return colors end
                                                            for line in f:lines() do
                                                                local name, value = line:match("^%s*%$(%w+)%s*=%s*(.-)%s*$")
                                                                if name then colors[name] = hex_to_argb(value) end
                                                                    end
                                                                    f:close()
                                                                    return colors
                                                                    end

                                                                    local wal = load_wal_colors(os.getenv("HOME") .. "/.cache/wal/colors-hyprland.conf")
                                                                    local color1 = wal.color1 or "0xff89b4fa"
                                                                    local color2 = wal.color2 or "0xff313244"
                                                                    local color3 = wal.color3 or "0xff181825"
                                                                    local color4 = wal.color4 or "0xfff5c2e7"

                                                                    ---------------------------------------------------------------------------
                                                                    -- INTERRUPTORES DE AHORRO (cambia a true solo si te compensa el consumo)
                                                                    ---------------------------------------------------------------------------
                                                                    local use_glass      = false -- [BAT] plugin hyprglass: efecto de vidrio = shader pesado en GPU
                                                                    local use_animations = true  -- animaciones sutiles y cortas (ver bloque ANIMACIONES); false = todo apagado

                                                                    ---------------------------------------------------------------------------
                                                                    -- MONITORES
                                                                    ---------------------------------------------------------------------------
                                                                    -- [BAT] Si tu panel es de alta tasa (120/144/165 Hz), bajarlo a 60 Hz es el
                                                                    -- ahorro más grande que puedes hacer en pantalla. Mira tu modo con
                                                                    -- `hyprctl monitors` y descomenta/ajusta (reemplaza el bloque de abajo):
                                                                    -- hl.monitor({ output = "eDP-1", mode = "1920x1080@60", position = "0x0", scale = 1 })
                                                                    hl.monitor({
                                                                        output   = "",
                                                                        mode     = "preferred",
                                                                        position = "auto",
                                                                        scale    = "auto",
                                                                    })

                                                                    ---------------------------------------------------------------------------
                                                                    -- PROGRAMAS
                                                                    ---------------------------------------------------------------------------
                                                                    local mainMod = "SUPER"
                                                                    local terminal = "kitty"
                                                                    local fileManager = "walfm"
                                                                    local browser = "firefox"
                                                                    local notification = "swaync-client -t -sw"
                                                                    local menu = "~/.config/rofi/themes/line.sh"
                                                                    local logout = "~/.config/rofi/themes/powermenu.sh"

                                                                    ---------------------------------------------------------------------------
                                                                    -- VARIABLES DE ENTORNO
                                                                    ---------------------------------------------------------------------------
                                                                    hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
                                                                    hl.env("QT_STYLE_OVERRIDE", "kvantum")
                                                                    hl.env("HYPRCURSOR_THEME", "WinSur-Dark-Cursors")
                                                                    -- OJO: un tamaño de 6 es diminuto (lo normal es 24). Lo dejo como lo tenías.
                                                                    hl.env("XCURSOR_SIZE", 6)
                                                                    hl.env("HYPRCURSOR_SIZE", 6)
                                                                    -- [BAT] Se quitó WLR_NO_HARDWARE_CURSORS: Hyprland ya no usa wlroots, no hacía nada.

                                                                    ---------------------------------------------------------------------------
                                                                    -- PERMISOS
                                                                    ---------------------------------------------------------------------------
                                                                    -- TODO: manual review: permission = "/usr/(bin|local/bin)/grim", "screencopy", "allow"
                                                                    -- TODO: manual review: permission = "/usr/(lib|libexec|lib64)/xdg-desktop-portal-hyprland", "screencopy", "allow"
                                                                    -- TODO: manual review: permission = "/usr/(bin|local/bin)/hyprpm", "plugin", "allow"

                                                                    ---------------------------------------------------------------------------
                                                                    -- APARIENCIA
                                                                    ---------------------------------------------------------------------------
                                                                    hl.config({
                                                                        general = {
                                                                            gaps_in = 4,
                                                                            gaps_out = 8,
                                                                            border_size = 2,
                                                                            resize_on_border = true,
                                                                            allow_tearing = false,
                                                                            layout = "dwindle",
                                                                            col = {
                                                                                active_border = { colors = { color4, color1 }, angle = 45 },
                                                                                inactive_border = color2,
                                                                            },
                                                                        },
                                                                    })

                                                                    hl.config({
                                                                        decoration = {
                                                                            rounding = 12,
                                                                            rounding_power = 2,
                                                                            active_opacity = 1.0,   -- [BAT] ventanas opacas = sin alpha-blend por frame
                                                                            inactive_opacity = 1.0,
                                                                            shadow = {
                                                                                enabled = false,    -- [BAT] sombras apagadas
                                                                                range = 3,
                                                                                render_power = 2,
                                                                                color = color3,
                                                                            },
                                                                            blur = {
                                                                                enabled = true,     -- se usa en rofi/thunar/swaync (layer rules)
                                                                    size = 4,           -- [BAT] antes 8: el costo crece con el tamaño
                                                                    passes = 2,
                                                                    vibrancy = 0.0,
                                                                    new_optimizations = true,
                                                                    ignore_opacity = false,
                                                                    xray = false,
                                                                            },
                                                                        },
                                                                    })

                                                                    hl.config({
                                                                        animations = {
                                                                            enabled = use_animations,
                                                                        },
                                                                    })

                                                                    ---------------------------------------------------------------------------
                                                                    -- ANIMACIONES SUTILES Y EQUILIBRADAS
                                                                    ---------------------------------------------------------------------------
                                                                    -- La velocidad (speed) va en décimas de segundo: menor = más rápida.
                                                                    -- Todo dura ~0.3-0.4 s, sin rebotes ni efectos largos.
                                                                    if use_animations then
                                                                        -- Curvas: arranque rápido y frenado suave (se siente ágil, no "flotante")
                                                                        hl.curve("smooth", { type = "bezier", points = { {0.23, 1}, {0.32, 1} } }) -- easeOutQuint
                                                                        hl.curve("quick",  { type = "bezier", points = { {0.4, 0}, {0.2, 1} } })    -- ease in-out suave

                                                                        -- Ventanas: aparecen con un pop muy ligero (94 %), cierran un pelo más rápido
                                                                        hl.animation({ leaf = "windowsIn",   enabled = true, speed = 3.5, bezier = "smooth", style = "popin 94%" })
                                                                        hl.animation({ leaf = "windowsOut",  enabled = true, speed = 3,   bezier = "quick",  style = "popin 94%" })
                                                                        hl.animation({ leaf = "windowsMove", enabled = true, speed = 3.5, bezier = "smooth" })

                                                                        -- Fundidos cortos
                                                                        hl.animation({ leaf = "fade", enabled = true, speed = 3, bezier = "quick" })

                                                                        -- Rofi, waybar, swaync, etc.
                                                                        hl.animation({ leaf = "layersIn",  enabled = true, speed = 3,   bezier = "smooth", style = "popin 94%" })
                                                                        hl.animation({ leaf = "layersOut", enabled = true, speed = 2.5, bezier = "quick",  style = "fade" })

                                                                        -- Cambio de workspace: deslizamiento mínimo con fundido
                                                                        hl.animation({ leaf = "workspaces",       enabled = true, speed = 3.5, bezier = "smooth", style = "slidefade 12%" })
                                                                        hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 3.5, bezier = "smooth", style = "slidefadevert 12%" })

                                                                        -- [BAT] El borde con gradiente rotando es una animación infinita: obliga a
                                                                        -- redibujar para siempre y rompe el ahorro de VFR. Se deja apagada.
                                                                        hl.animation({ leaf = "borderangle", enabled = false })
                                                                        hl.animation({ leaf = "border",      enabled = true, speed = 4, bezier = "quick" })
                                                                        end

                                                                        hl.config({ dwindle = { preserve_split = true } })
                                                                        hl.config({ master = { new_status = "master" } })

                                                                        hl.config({
                                                                            misc = {
                                                                                disable_hyprland_logo = true,
                                                                                disable_splash_rendering = true,        -- [BAT] no dibuja el splash
                                                                                vrr = 1,                                -- [BAT] VRR en fullscreen (si el panel lo soporta)
                                                                        animate_manual_resizes = false,         -- [BAT]
                                                                        animate_mouse_windowdragging = false,   -- [BAT]
                                                                        mouse_move_enables_dpms = true,         -- despierta la pantalla tras hypridle
                                                                        key_press_enables_dpms = true,
                                                                            },
                                                                        })

                                                                        hl.config({
                                                                            render = {
                                                                                direct_scanout = true, -- [BAT] fullscreen sin composición extra. Si ves parpadeos, ponlo en false
                                                                            },
                                                                        })

                                                                        hl.config({
                                                                            cursor = {
                                                                                no_hardware_cursors = false, -- cursor por hardware = menos trabajo de GPU
                                                                            },
                                                                        })

                                                                        ---------------------------------------------------------------------------
                                                                        -- INPUT
                                                                        ---------------------------------------------------------------------------
                                                                        hl.config({
                                                                            input = {
                                                                                kb_layout = "latam",
                                                                                follow_mouse = 1,
                                                                                sensitivity = 0,
                                                                                touchpad = {
                                                                                    natural_scroll = true,
                                                                                },
                                                                            },
                                                                        })

                                                                        -- TODO: manual review: gesture = 3, "horizontal", "workspace"

                                                                        hl.device({
                                                                            name = "epic-mouse-v1",
                                                                            sensitivity = -0.5,
                                                                        })

                                                                        ---------------------------------------------------------------------------
                                                                        -- ATAJOS
                                                                        ---------------------------------------------------------------------------
                                                                        hl.bind(mainMod .. " + T", hl.dsp.exec_cmd(terminal))
                                                                        hl.bind(mainMod .. " + Q", hl.dsp.window.close())
                                                                        hl.bind(mainMod .. " + L", hl.dsp.exit())
                                                                        hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
                                                                        hl.bind(mainMod .. " + V", hl.dsp.window.float())
                                                                        --hl.bind(mainMod .. " + A", hl.dsp.exec_cmd(menu))
                                                                        hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
                                                                        hl.bind(mainMod .. " + F", hl.dsp.exec_cmd(browser))
                                                                        hl.bind(mainMod .. " + B", hl.dsp.exec_cmd("brave"))
                                                                        hl.bind(mainMod .. " + G", hl.dsp.exec_cmd("godot"))
                                                                        -- [FIX] El bind de logout estaba duplicado ("Backspace" y "BackSpace"); queda uno.
                                                                        --hl.bind(mainMod .. " + BackSpace", hl.dsp.exec_cmd(logout))
                                                                        hl.bind(mainMod .. " + N", hl.dsp.exec_cmd(notification))

                                                                        hl.bind("PRINT", hl.dsp.exec_cmd("hyprshot -o ~/Imágenes/hyprshot -m region"))
                                                                        hl.bind(mainMod .. " + PRINT", hl.dsp.exec_cmd("hyprshot -o ~/Imágenes/hyprshot -m window"))
                                                                        hl.bind(mainMod .. " + SHIFT + PRINT", hl.dsp.exec_cmd("hyprshot -o ~/Imágenes/hyprshot -m output"))

                                                                        hl.bind(mainMod .. " + left", hl.dsp.focus({ direction = "left" }))
                                                                        hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
                                                                        hl.bind(mainMod .. " + up", hl.dsp.focus({ direction = "up" }))
                                                                        hl.bind(mainMod .. " + down", hl.dsp.focus({ direction = "down" }))

                                                                        -- Workspaces 1-10 (más corto que 20 líneas repetidas; mismo resultado)
                                                                        for i = 1, 10 do
                                                                            local key = i % 10 -- la tecla 0 va al workspace 10
                                                                            hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
                                                                            hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
                                                                            end

                                                                            hl.bind(mainMod .. " + CTRL + right", hl.dsp.focus({ workspace = "+1" }))
                                                                            hl.bind(mainMod .. " + CTRL + left", hl.dsp.focus({ workspace = -1 }))

                                                                            hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"))
                                                                            hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

                                                                            hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
                                                                            hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))
                                                                            hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
                                                                            hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

                                                                            -- Multimedia
                                                                            hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
                                                                            hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
                                                                            hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
                                                                            hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })

                                                                            -- Rofi
                                                                            -- OJO: aquí se usa "wallpaper_rofi.sh" (guion bajo) y en el autostart
                                                                            -- "wallpaper-rofi.sh" (guion medio). Revisa cuál es el nombre real.
                                                                            hl.bind(mainMod .. " + TAB", hl.dsp.exec_cmd("~/.config/rofi/themes/window.sh"))

                                                                            ---------------------------------------------------------------------------
                                                                            -- REGLAS DE VENTANAS Y LAYERS
                                                                            ---------------------------------------------------------------------------
                                                                            hl.layer_rule({ match = { namespace = "rofi" }, animation = "popin" })

                                                                            hl.window_rule({
                                                                                match = { class = "kitty" },
                                                                                opacity = "0.85 0.85 "
                                                                            })
                                                                            hl.window_rule({
                                                                                match = {class = "aly-music-player"},
                                                                                opacity = "0.85 0.85"
                                                                            })
                                                                            hl.window_rule({
                                                                                match = { class = "thunar" },
                                                                                opacity = "0.85 0.85"
                                                                            })
                                                                            hl.window_rule({
                                                                                match = { class = "org.kde.elisa"},
                                                                                opacity = "0.85 0.85"
                                                                            })

                                                                            ---------------------------------------------------------------------------
                                                                            -- AUTOSTART (solo lo imprescindible: cada proceso residente consume batería)
                                                                            ---------------------------------------------------------------------------
                                                                            hl.on("hyprland.start", function()
                                                                            -- [BAT] hypridle: oscurece, bloquea, apaga pantalla y suspende por inactividad.
                                                                            -- Es el mayor ahorro real cuando dejas la laptop sin tocar. Ver hypridle.conf.
                                                                            hl.exec_cmd("hypridle")

                                                                            hl.exec_cmd("dex --autostart --environment Hyprland") -- revisa ~/.config/autostart: lanza TODO lo que haya ahí
                                                                            hl.exec_cmd("nm-applet")  -- [BAT] si el módulo de red de waybar te basta, quítalo
                                                                            hl.exec_cmd("waybar")
                                                                            -- awww (antes swww) es el nombre correcto; no era un typo.
                                                                            hl.exec_cmd("awww-daemon")
                                                                            -- [BAT] En tu script usa `--transition-type none`: las transiciones animadas
                                                                            -- de wallpaper disparan CPU/GPU en cada cambio.
                                                                            --hl.exec_cmd("~/.config/hypr/wallpaper-rofi.sh")

                                                                            hl.exec_cmd("XDG_MENU_PREFIX=arch- kbuildsycoca6")
                                                                            --hl.exec_cmd("nwg-dock-hyprland -d -i 36 -mb 5 -c \"" .. os.getenv("HOME") .. "/.config/rofi/themes/launcher.sh\" -lp start")
                                                                            hl.exec_cmd("fcitx5")

                                                                            -- [BAT] hyprpm solo si de verdad cargas plugins
                                                                            if use_glass then
                                                                                hl.exec_cmd("hyprpm reload -n")
                                                                                end

                                                                                -- [BAT] gsettings ahora corre UNA vez al inicio, no en cada recarga del config
                                                                                hl.exec_cmd("gsettings set org.gnome.desktop.interface color-scheme \"prefer-dark\"")
                                                                                hl.exec_cmd("gsettings set org.gnome.desktop.interface gtk-theme \"Simply_Circles_Dark_Envolved\"")
                                                                                end)


                                                                            -- HyprMod managed settings
                                                                            require("hyprland-gui")
