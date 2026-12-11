#!/usr/bin/env bash
# One short line every N seconds (default 2). Run it in a second terminal while training.
set -euo pipefail
exec nvidia-smi --query-gpu=name,utilization.gpu,memory.used,memory.total,temperature.gpu,power.draw \
  --format=csv -l "${1:-2}"
