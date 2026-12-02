#!/usr/bin/env bash
# Upload bandwidth across all active interfaces,
# excluding loopback. Samples /proc/net/dev twice, 1 second apart.

interval=1

read_bytes() {
    awk '
    NR > 2 {
        iface = $1
        gsub(":", "", iface)
        if (iface != "lo") {
            tx += $10
        }
    }
    END { print tx+0 }
    ' /proc/net/dev
}

tx1=$(read_bytes)
sleep "$interval"
tx2=$(read_bytes)

tx_rate=$(( (tx2 - tx1) / interval ))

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

human "$tx_rate"
