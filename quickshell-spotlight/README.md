# Quickshell Spotlight

A Spotlight-style launcher for Hyprland (CachyOS / Arch), built with Quickshell.
It looks like the dynamic island: pywal colours, 32 px radius, and it morphs from a small
pill into the search box, then grows as results appear, staying centered on the screen.

## Install

**Option A: as a package (recommended on CachyOS)**

    ./build.sh --install        # builds quickshell-spotlight and installs it with pacman
    # or build only:   ./build.sh --pkg    then   sudo pacman -U dist/*.pkg.tar.zst

The package puts the config in `/usr/share/quickshell-spotlight` and the command in `/usr/bin/qs-spotlight`.
Example keybindings are in `/usr/share/quickshell-spotlight/examples/`.

**Option B: user install, no package**

    ./install.sh                # installs dependencies and copies files under ~/.local
    ./install.sh --uninstall

Then add to your Hyprland config:

    -- hyprland.lua
    require("spotlight")
    # hyprland.conf
    source = ~/.config/hypr/spotlight.conf

## Using it

| Type | What happens |
|---|---|
| `firefox`, `vsc` | Apps, fuzzy and by initials. Most-used apps rank first. |
| `2*(3+4)^2`, `sqrt(144)`, `sin(pi/2)` | Calculator. Enter copies the result. |
| `/ report` or `f report` | File search in your home folder. Shift+Enter shows it in the folder. |
| `cb ` or `v ` | Clipboard history. Enter copies the entry back. |
| `> ls -la` | Run a shell command. |
| `yt lofi`, `g query`, `aur paru`, `aw hyprland` | Web search with an engine key. |
| `github.com` | Open a URL. |
| `lock`, `sleep`, `logout`, `reboot`, `shutdown` | System actions. Logout, reboot and shutdown ask for a second Enter. |

Keys: `↑ ↓` / `Tab` / `Ctrl+J K` move, `Enter` run, `Shift+Enter` alternate action, `Esc` close.

Default binds: `SUPER+SPACE` or `ALT+SPACE` toggle, `SUPER+CTRL+V` clipboard, `SUPER+SHIFT+F` files.

## Customise

Everything is in `shell/Config.qml`: radius, width, bar/row height, rows, fonts, terminal, search engines.
Set `keepBarFixed: true` to keep the search bar at the exact screen center with results hanging below it
(default: the whole launcher stays centered and grows up and down).
For a user install the live copy is `~/.local/share/quickshell-spotlight/Config.qml`.

## Troubleshooting

- Nothing opens: run `qs-spotlight daemon` in a terminal; QML errors are printed there.
- App icons are missing: Quickshell needs an icon theme. Try `QS_ICON_THEME=Papirus qs-spotlight daemon`
  (use the theme you have installed), or set it in your Hyprland env.
- Kitty is not your terminal: set `TERMINAL` in your environment or edit `Config.terminal`.
- Clipboard mode is empty: history must be recorded with `wl-paste --watch cliphist store`.
- Colours are the defaults: run `wal -i <image> -n` once so `~/.cache/wal/colors.json` exists.
