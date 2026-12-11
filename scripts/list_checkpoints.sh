#!/usr/bin/env bash
# One line per run, newest first.
set -euo pipefail
# shellcheck source=env.sh
source "$(dirname "${BASH_SOURCE[0]}")/env.sh"
runs=$(find "$LOG_ROOT" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | sort -r || true)
[ -n "$runs" ] || { echo "No runs found under $LOG_ROOT" >&2; exit 1; }
while read -r run; do
  n=$(find "$run" -maxdepth 1 -name 'model_*.pt' | wc -l)
  newest=$(find "$run" -maxdepth 1 -name 'model_*.pt' | sort -V | tail -n1)
  echo "$(basename "$run")   checkpoints: $n   newest: $(basename "${newest:-none}")"
done <<< "$runs"
