# i3

Personal [i3](https://i3wm.org/) window manager configuration ("dotfiles") for Arch Linux, including kitty, polybar, dunst, picom, rofi integration, colorschemes and helper scripts.

## Structure

| Path | Contents |
|------|----------|
| `config` | Main i3 config; modular setup |
| `bindings.conf` | Keybindings (separated from config for easier maintenance) |
| `autostart.conf` | Programs started with i3 |
| `rules.conf` | Window rules (`for_window` / `assign`) |
| `workspaces.conf` | Workspace definitions and movement keybindings |
| `colorschemes.conf`, `colorschemes/` | i3 colorschemes (`dracula`, `gruvbox`, `nord`, `onedark`, Catppuccin `frappe`/`latte`/`macchiato`/`mocha`, ...) |
| `kitty/` | kitty terminal config + themes (`kitty.conf`, `current-theme.conf`, `themes/`) |
| `polybar/` | Polybar bar; see `polybar/README.md` |
| `dunst/` | Notification daemon config |
| `picom/` | Compositor config |
| `scripts/` | Helper scripts: `theme-switcher.sh`, `move-window-ws.sh`, `volume-notify.sh` |

Main config facts: `$mod` = Mod4 (Super), terminal = kitty, file manager = thunar, screenshots = flameshot, i3 gaps, font `Noto Sans Regular 10`.

### Modular structure

Config is split into modular files for easier maintenance:
- `bindings.conf` — all keybindings (layout, focus, launchers, gaps mode)
- `workspaces.conf` — workspace definitions
- `rules.conf` — window rules
- `colorschemes.conf` — color variables
- `autostart.conf` — startup programs

Keybindings (selection):

- `$mod+d` — rofi app launcher
- `$mod+Shift+e` — rofi powermenu
- `$mod+Shift+t` — theme switcher (`scripts/theme-switcher.sh`, changes i3 + kitty + polybar colorscheme at once via rofi dmenu)
- `$mod+$alt+Left` / `$mod+$alt+Right` — move window to previous/next workspace (`scripts/move-window-ws.sh`)
- `XF86Audio*` — volume keys with notification (`scripts/volume-notify.sh`)
- `$mod+Shift+g` — gaps mode (adjust outer/inner gaps with `o`, `i`, `+`, `-`, `0`)

## Requirements

- i3 (with gaps support)
- kitty, polybar, dunst, picom, **rofi**, thunar, flameshot
- `notify-send` (dunst) for notifications
- Fonts: Noto Sans; a [Nerd Font](https://www.nerdfonts.com/) (e.g. JetBrainsMono Nerd Font) for icons

## Install

Copy or symlink this directory to `~/.config/i3`, then reload i3 (`$mod+Shift+r`):

```bash
git clone https://github.com/funny-netizen/i3.git ~/.config/i3
```

Validate config:

```bash
i3 -C -c ~/.config/i3/config
```

Polybar is launched by `polybar/launch.sh` (standalone; resolves its own directory, no `POLYBAR_COLLECTION` env needed). See `polybar/README.md` for polybar details.

## Rofi

This config uses [**rofi**](https://github.com/davatorium/rofi) — a window switcher, application launcher and dmenu replacement.

### Rofi source

Rofi itself: **https://github.com/davatorium/rofi**

Rofi themes (launchers, powermenus, applets, colorschemes) used here come from:

**https://github.com/adi1090x/rofi** — *"A huge collection of Rofi based custom Applets, Launchers & Powermenus"* by **adi1090x**.

### What this config uses

| Feature | Script | Trigger |
|---------|--------|---------|
| App launcher **type-3** | `~/.config/rofi/launchers/type-3/launcher.sh` | `$mod+d` |
| Powermenu **type-2** | `~/.config/rofi/powermenu/type-2/powermenu.sh` | `$mod+Shift+e`, polybar `murz` powermenu click |
| Theme switcher dmenu | `-theme ~/.config/rofi/launchers/type-2/style-1.rasi` | `scripts/theme-switcher.sh` (`$mod+Shift+t`) |

### Install rofi + themes

```bash
# 1. rofi itself (Arch)
sudo pacman -S rofi

# 2. rofi themes from https://github.com/adi1090x/rofi
git clone --depth=1 https://github.com/adi1090x/rofi.git
cd rofi
chmod +x setup.sh
./setup.sh          # installs configs to ~/.config/rofi, backs up existing configs
```

> **Note:** upstream states everything is created on rofi **1.7.4** (see the adi1090x/rofi README; branch `1.7.0` for older rofi versions). The rofi themes live in `~/.config/rofi` and are **not** part of this repo.
