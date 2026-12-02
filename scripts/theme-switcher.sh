#!/usr/bin/env bash
#
# Ganti tema (colorscheme) polybar + i3 + kitty sekaligus lewat rofi.
# Keybinding i3: $mod+Shift+t
#
set -euo pipefail

I3_DIR="$HOME/.config/i3"
POLYBAR_DIR="$I3_DIR/polybar"
PB_COLOR_DIR="$POLYBAR_DIR/colorscheme"          # colorscheme/*.ini
I3_COLOR_DIR="$I3_DIR/colorschemes"              # colorschemes-*.conf
PB_CONFIG="$POLYBAR_DIR/config.ini"
I3_CONFIG="$I3_DIR/colorschemes.conf"            # file aktif yang di-include i3
KITTY_DIR="$I3_DIR/kitty"
KITTY_THEME_DIR="$KITTY_DIR/themes"              # kitty/themes/themes-*.conf
KITTY_CONFIG="$KITTY_DIR/themes/themes-mocha.conf" # file aktif yang di-include kitty
ROFI_THEME="$HOME/.config/rofi/launchers/type-2/style-1.rasi"

notify() {
    if command -v notify-send >/dev/null 2>&1; then
        notify-send -a "Theme" "$1"
    fi
}

die() {
    notify "$1"
    exit 1
}

[[ -d "$PB_COLOR_DIR" ]] || die "Folder polybar colorscheme tidak ditemukan"
[[ -d "$I3_COLOR_DIR" ]] || die "Folder i3 colorschemes tidak ditemukan"
[[ -f "$PB_CONFIG" ]]    || die "config.ini polybar tidak ditemukan"
[[ -f "$I3_CONFIG" ]]    || die "colorschemes.conf tidak ditemukan"

# Tema yang aktif di polybar (dari baris include-file colorscheme).
current="$(sed -n 's|^[[:space:]]*include-file[[:space:]]*=[[:space:]]*.*/colorscheme/\([^/]*\)\.ini.*|\1|p' "$PB_CONFIG" | head -n1)"
current="${current:-mocha}"

# Daftar tema: hanya nama yang punya kedua sisi (polybar .ini + i3 colorschemes-*.conf).
menu=()
selected_row=0
i=0
for f in "$PB_COLOR_DIR"/*.ini; do
    name="$(basename "$f" .ini)"
    [[ -f "$I3_COLOR_DIR/colorschemes-$name.conf" ]] || continue
    if [[ "$name" == "$current" ]]; then
        menu+=("$name  ·  aktif")
        selected_row=$i
    else
        menu+=("$name")
    fi
    i=$((i + 1))
done

(( ${#menu[@]} )) || die "Tidak ada tema yang punya pasangan polybar + i3"

chosen="$(printf '%s\n' "${menu[@]}" | rofi -dmenu -i -no-custom \
    -p "Theme" \
    -theme "$ROFI_THEME" \
    -theme-str 'configuration { show-icons: false; }' \
    -theme-str 'window { width: 380px; }' \
    -selected-row "$selected_row")" || exit 0

[[ -z "$chosen" ]] && exit 0
name="${chosen%% *}"

[[ -f "$PB_COLOR_DIR/$name.ini" ]]                       || die "Polybar scheme '$name' tidak ditemukan"
[[ -f "$I3_COLOR_DIR/colorschemes-$name.conf" ]]         || die "i3 scheme 'colorschemes-$name.conf' tidak ditemukan"

if [[ "$name" == "$current" ]]; then
    notify "Tema sudah aktif: $name"
    exit 0
fi

# --- 1) Polybar: tulis ulang hanya baris include colorscheme ---
tmp="$(mktemp)"
awk -v scheme="$name.ini" '
    /^[[:space:]]*include-file[[:space:]]*=[[:space:]]*.*\/colorscheme\/.*\.ini/ {
        sub(/colorscheme\/.*\.ini/, "colorscheme/" scheme)
    }
    { print }
' "$PB_CONFIG" > "$tmp"
cat "$tmp" > "$PB_CONFIG"
rm -f "$tmp"

# --- 2) i3: salin scheme pilihan menimpa colorschemes.conf ---
cp "$I3_COLOR_DIR/colorschemes-$name.conf" "$I3_CONFIG"

# --- 3) kitty: salin theme pilihan menimpa themes/themes-<nama>.conf (opsional) ---
if [[ -f "$KITTY_THEME_DIR/themes-$name.conf" ]]; then
    cp "$KITTY_THEME_DIR/themes-$name.conf" "$KITTY_CONFIG"
    if command -v kitten >/dev/null 2>&1; then
        # kitty memuat ulang kitty.conf (yang include themes/themes-mocha.conf).
        kitten @ --to unix:@kitty load-config >/dev/null 2>&1 || true
    fi
fi

# --- 4) Reload ---
# Polybar memuat ulang konfigurasi saat menerima SIGUSR1.
if pgrep -x polybar >/dev/null 2>&1; then
    killall -USR1 polybar 2>/dev/null || true
else
    "$POLYBAR_DIR/launch.sh" >/dev/null 2>&1 &
fi

# i3 membaca ulang config + colorschemes.conf.
if command -v i3-msg >/dev/null 2>&1; then
    i3-msg reload >/dev/null 2>&1 || true
fi

notify "Tema: $name"
