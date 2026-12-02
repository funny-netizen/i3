#!/usr/bin/env bash
# Total bandwidth (download + upload) across all active interfaces,
# excluding loopback. Samples /proc/net/dev twice, 1 second apart.

interval=1

read_bytes() {
    awk '
    NR > 2 {
        iface = $1
        gsub(":", "", iface)
        if (iface != "lo") {
            rx += $2
            tx += $10
        }
    }
    END { print rx+0, tx+0 }
    ' /proc/net/dev
}

read -r rx1 tx1 <<< "$(read_bytes)"
sleep "$interval"
read -r rx2 tx2 <<< "$(read_bytes)"

rx_rate=$(( (rx2 - rx1) / interval ))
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

printf "%s %s" "$(human "$rx_rate")" "$(human "$tx_rate")"
