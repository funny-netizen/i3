#!/usr/bin/env bash
# Download bandwidth across all active interfaces,
# excluding loopback. Samples /proc/net/dev twice, 1 second apart.

interval=1

read_bytes() {
    awk '
    NR > 2 {
        iface = $1
        gsub(":", "", iface)
        if (iface != "lo") {
            rx += $2
        }
    }
    END { print rx+0 }
    ' /proc/net/dev
}

rx1=$(read_bytes)
sleep "$interval"
rx2=$(read_bytes)

rx_rate=$(( (rx2 - rx1) / interval ))

human() {
    local bytes=$1
    if [ "$bytes" -ge 1048576 ]; then
        awk -v b="$bytes" 'BEGIN{printf "%.1fMB/s", b/1048576}'
    elif [ "$bytes" -ge 1024 ]; then
        awk -v b="$bytes" 'BEGIN{printf "%.0fKB/s", b/1024}'
    else
        printf "%dB/s" "$bytes"
    fi
}

human "$rx_rate"
