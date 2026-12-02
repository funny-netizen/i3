#!/usr/bin/env bash
# Reads CPU package temp from lm_sensors (k10temp on AMD Ryzen -> Tctl)
temp=$(sensors 2>/dev/null | awk '/^Tctl:/ {print $2}' | tr -d '+°C')

if [ -z "$temp" ]; then
    # fallback for chips that report Tdie instead of Tctl
    temp=$(sensors 2>/dev/null | awk '/^Tdie:/ {print $2}' | tr -d '+°C')
fi

if [ -z "$temp" ]; then
    echo "N/A"
else
    printf "%.0f°C" "$temp"
fi