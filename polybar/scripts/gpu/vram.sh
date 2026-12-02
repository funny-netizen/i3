#!/usr/bin/env bash
nvidia-smi --query-gpu=memory.used,memory.total --format=csv,noheader,nounits | awk -F', ' '{printf "%.1f/%.1fGB", $1/1024, $2/1024}'
