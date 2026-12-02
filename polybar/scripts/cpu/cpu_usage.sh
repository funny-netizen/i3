#!/usr/bin/env bash
# CPU usage via mpstat (sysstat package), sampled over 1 second
line=$(mpstat 1 1 | tail -1)
idle=$(echo "$line" | awk '{print $NF}')

if [ -z "$idle" ]; then
    echo "N/A"
else
    awk -v idle="$idle" 'BEGIN{printf "%.0f%%", 100-idle}'
fi
