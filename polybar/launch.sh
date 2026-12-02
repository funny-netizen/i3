#!/usr/bin/env bash

# Standalone: resolve path dari lokasi script ini sendiri,
# tidak lagi bergantung pada environment.d atau .xprofile.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export polybar="$SCRIPT_DIR"

killall polybar
while pgrep -u $UID -x polybar >/dev/null; do sleep 1; done

polybar main -c "$SCRIPT_DIR/config.ini" &
