# Quickshell Glass

Three glass-style widgets for Hyprland (CachyOS / Arch), in one Quickshell config:

| Widget | Command | Default key |
|---|---|---|
| App-grid **launcher** (search + icon grid) | `qs-glass launcher` | `SUPER+A` |
| **Power menu** (lock, log out, sleep, restart, shut down) | `qs-glass power` | `SUPER+BACKSPACE` |
| **Music** card (art, seek bar, controls) | `qs-glass music` | `SUPER+M` (`SUPER+CTRL+SHIFT+M` pins it) |

Colours come from pywal, panels use a 32 px radius, and every panel is translucent with a glass
finish. Real blur comes from a Hyprland layer rule (already in `hypr/glass.lua`).

## Install

**Option A: as a package (recommended on CachyOS)**

    ./build.sh --install        # builds quickshell-glass and installs it with pacman
    # or build only:   ./build.sh --pkg    then   sudo pacman -U dist/*.pkg.tar.zst

**Option B: user install, no package**

    ./install.sh                # installs dependencies and copies files under ~/.local
    ./install.sh --uninstall

Then add to your Hyprland config:

    -- hyprland.lua
    require("glass")
    # hyprland.conf
    source = ~/.config/hypr/glass.conf

The package puts the config in `/usr/share/quickshell-glass`, the command in `/usr/bin/qs-glass`, and
example key snippets in `/usr/share/quickshell-glass/examples/`.

## Using it

- **Launcher:** type to filter; `← → ↑ ↓` / `Tab` move, `Enter` launches, `Esc` closes. Most-used apps come first.
- **Power menu:** `← →` select, `Enter` confirm, or press the tile's letter (`L` `O` `S` `R` `P`).
  Log out, Restart and Shut down need a second press within 4 seconds.
- **Music:** shows whichever player is playing; the exchange button switches player when several are
  running (browser, Spotify, phone through KDE Connect). Click outside to close it, or pin it with
  `qs-glass music pin` to keep it on screen. Also: `qs-glass music playpause|next|previous`.

## Customise

`shell/Config.qml` (live copy: `~/.local/share/quickshell-glass/Config.qml`):
- `glassOpacity` — 0.4 very clear … 0.9 almost solid
- `radius`, fonts, `terminal`
- `musicYOffset` — how far below the screen centre the music card sits

The shared window sizes are in each window file (`contentW`, `contentH`).

## Troubleshooting

- Nothing opens: run `qs-glass daemon` in a terminal; QML errors are printed there.
- No blur: make sure `hypr/glass.lua` is loaded (`hyprctl layers` should list `glass-launcher` etc.)
  and that `decoration.blur` is enabled in your Hyprland config.
- Missing app icons: Quickshell needs an icon theme, e.g. `QS_ICON_THEME=Papirus qs-glass daemon`.
- Key does nothing: another bind may use it. Check with `hyprctl binds`.
- Media keys: this package does not bind them, so it never clashes with the dynamic island's. Bind
  `XF86AudioPlay` to `qs-glass music playpause` if you want that.
- Colours are the defaults: run `wal -i <image> -n` once so `~/.cache/wal/colors.json` exists.
