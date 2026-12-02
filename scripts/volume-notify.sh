#!/usr/bin/env bash
# Volume control with dunst notification (progress-bar style)
# Usage: volume-notify.sh [up|down|mute|toggle|get]

STEP=5%
TIMEOUT=2000

get_sink() { pactl info | awk '/Default Sink/ {print $3}'; }
get_volume() { pactl get-sink-volume @DEFAULT_SINK@ | grep -Po '[0-9]{1,3}(?=%)' | head -1; }
get_muted() { pactl get-sink-mute @DEFAULT_SINK@ | grep -Po '(?<=Mute: )(yes|no)'; }

mode="${1:-toggle}"

case "$mode" in
    up)
        # Unmute then increase volume
        pactl set-sink-mute @DEFAULT_SINK@ 0
        vol=$(get_volume)
        if [ $((vol + 5)) -gt 100 ]; then
            pactl set-sink-volume @DEFAULT_SINK@ 100%
        else
            pactl set-sink-volume @DEFAULT_SINK@ +${STEP}
        fi
        ;;
    down)
        pactl set-sink-volume @DEFAULT_SINK@ -${STEP}
        ;;
    mute|toggle)
        pactl set-sink-mute @DEFAULT_SINK@ toggle
        ;;
    get)
        ;;
    *)
        echo "Unknown mode: $mode (use up|down|mute|toggle|get)" >&2
        exit 2
        ;;
esac

vol=$(get_volume)
muted=$(get_muted)

summary="Volume"
[[ "$muted" == "yes" ]] && summary="Volume — Muted"

notify-send -t $TIMEOUT "$summary" "${vol}%" \
    -h string:x-dunst-stack-tag:volume -h int:value:$vol -h string:x-canonical-private-synchronous:volume
