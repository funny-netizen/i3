#!/usr/bin/env bash
nvidia-smi --query-gpu=temperature.gpu --format=csv,noheader,nounits | awk '{printf "%d°C", $1}'
