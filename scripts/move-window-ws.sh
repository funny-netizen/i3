#!/usr/bin/env bash
# =============================================================================
# Move focused window to next/prev workspace (circular navigation)
# Usage: move-window-ws.sh next|prev
#
# - Hanya pindahkan window yang difokuskan (leaf con), bukan container lain.
# - Navigasi circular 1..10 -> 1 (juga workspace nama `N:kanji`).
# - Workspace tujuan tidak perlu aktif.
# - Setelah pindah, workspace ikut di-switch ke workspace tujuan.
# =============================================================================

set -euo pipefail

DIRECTION="${1:-}"
TOTAL_WS=10

usage() {
    echo "Usage: $0 {next|prev}" >&2
    exit 1
}

case "$DIRECTION" in
    next|prev) ;;
    *) usage ;;
esac

command -v i3-msg >/dev/null 2>&1 || { echo "i3-msg tidak ditemukan" >&2; exit 1; }
command -v jq >/dev/null 2>&1 || { echo "jq tidak ditemukan" >&2; exit 1; }

# -----------------------------------------------------------------------------
# Ambil current workspace number (i3 .num) dari focused workspace
# -----------------------------------------------------------------------------
CURRENT_WS="$(
    i3-msg -t get_workspaces | jq -r '
        [ .[] | select(.focused) | .num ][0] // empty
    '
)"

# Fallback parse nama workspace (e.g. "3:三" -> 3)
if [[ ! "${CURRENT_WS}" =~ ^[0-9]+$ ]]; then
    CURRENT_NAME="$(
        i3-msg -t get_workspaces | jq -r '
            [ .[] | select(.focused) | .name ][0] // empty
        '
    )"
    CURRENT_WS="${CURRENT_NAME%%:*}"
fi

# Kalau tetap gagal, default 1
if [[ ! "${CURRENT_WS}" =~ ^[0-9]+$ ]]; then
    CURRENT_WS=1
fi

# Normalize current workspace ke 1..TOTAL_WS
if (( CURRENT_WS < 1 )); then CURRENT_WS=1; fi
if (( CURRENT_WS > TOTAL_WS )); then CURRENT_WS=$TOTAL_WS; fi

# -----------------------------------------------------------------------------
# Hitung target workspace circular:
#   next: current % TOTAL + 1
#   prev: (current + TOTAL - 2) % TOTAL + 1
# -----------------------------------------------------------------------------
if [[ "$DIRECTION" == "next" ]]; then
    TARGET_WS=$(( (CURRENT_WS % TOTAL_WS) + 1 ))
else
    TARGET_WS=$(( ((CURRENT_WS + TOTAL_WS - 2) % TOTAL_WS) + 1 ))
fi

# -----------------------------------------------------------------------------
# Cari focused leaf window (window != null). Rekursif supaya nested container OK.
# Pastikan hanya window yang dipindahkan, bukan container.
# -----------------------------------------------------------------------------
WINDOW_ID="$(
    i3-msg -t get_tree | jq -r '
        [ .. | objects
          | select(.focused == true and .window != null)
          | .id
        ][0] // empty
    '
)"

if [[ -z "${WINDOW_ID}" ]]; then
    echo "No focused window" >&2
    exit 1
fi

# -----------------------------------------------------------------------------
# Target workspace full name.
# Prefer workspace existing kalau sudah listed, otherwise construct `N:kanji`.
# (Workspace kosong/non-aktif tidak selalu listed oleh i3-msg get_workspaces.)
# -----------------------------------------------------------------------------
KANJI=("" "一" "二" "三" "四" "五" "六" "七" "八" "九" "十")

TARGET_NAME="$(
    i3-msg -t get_workspaces | jq -r --argjson n "$TARGET_WS" '
        [ .[] | select(.num == $n) | .name ][0] // empty
    '
)"

if [[ -z "${TARGET_NAME}" ]]; then
    TARGET_NAME="${TARGET_WS}:${KANJI[$TARGET_WS]}"
fi

echo "Moving window $WINDOW_ID to workspace $TARGET_NAME (from $CURRENT_WS)"

# Pindahkan HANYA window via con_id
i3-msg -q "[con_id=$WINDOW_ID] move container to workspace \"$TARGET_NAME\""

# Follow: switch workspace ke tujuan (walupun sebelumnya tidak aktif)
i3-msg -q workspace "\"$TARGET_NAME\""

