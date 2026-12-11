#!/usr/bin/env bash
# Checks the setup and prints what it found. Exit code 1 if something is missing.
set -uo pipefail
# shellcheck source=env.sh
source "$(dirname "${BASH_SOURCE[0]}")/env.sh"

fail=0
chk() { local what="$1"; shift; if "$@" >/dev/null 2>&1; then echo "ok    $what"; else echo "FAIL  $what"; fail=1; fi; }

chk "NVIDIA driver works (nvidia-smi)" nvidia-smi
chk "uv installed" uv --version
chk "mjlab cloned at $MJLAB_DIR" test -d "$MJLAB_DIR/src/mjlab"

echo
nvidia-smi --query-gpu=name,driver_version,memory.total --format=csv,noheader 2>/dev/null || true
uv --version 2>/dev/null || true
echo "mjlab commit: $(git -C "$MJLAB_DIR" rev-parse --short HEAD 2>/dev/null || echo unknown)"
echo "task: $TASK   envs: $NENVS   iterations: $ITERS"
exit "$fail"
