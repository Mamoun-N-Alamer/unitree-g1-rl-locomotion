#!/usr/bin/env bash
# Shared defaults for every script. Override by exporting a variable first, e.g.
#   NENVS=1024 ./scripts/train.sh
# shellcheck disable=SC1091
if [ -f "$HOME/.local/bin/env" ]; then . "$HOME/.local/bin/env"; fi   # puts uv on PATH

export MJLAB_DIR="${MJLAB_DIR:-$HOME/mjlab}"
export TASK="${TASK:-Mjlab-Velocity-Flat-Unitree-G1}"
export NENVS="${NENVS:-2048}"
export ITERS="${ITERS:-5000}"
# Folder name mjlab uses for this task's logs (the G1 velocity task logs to g1_velocity).
export EXPERIMENT="${EXPERIMENT:-g1_velocity}"
export LOG_ROOT="$MJLAB_DIR/logs/rsl_rl/$EXPERIMENT"

need_mjlab() {
  command -v uv >/dev/null || { echo "uv not found. Run scripts/setup.sh first." >&2; exit 1; }
  [ -d "$MJLAB_DIR" ] || { echo "mjlab not found at $MJLAB_DIR. Run scripts/setup.sh first." >&2; exit 1; }
}

# Run folders are named by start time (YYYY-MM-DD_HH-MM-SS), so sorting by name sorts by time.
newest_run() {
  local d
  d=$(find "$LOG_ROOT" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | sort | tail -n1 || true)
  [ -n "$d" ] || { echo "No runs found under $LOG_ROOT" >&2; return 1; }
  printf '%s\n' "$d"
}

# Highest-numbered checkpoint of the newest run that has any.
newest_checkpoint() {
  local run f
  while read -r run; do
    f=$(find "$run" -maxdepth 1 -name 'model_*.pt' 2>/dev/null | sort -V | tail -n1 || true)
    if [ -n "$f" ]; then printf '%s\n' "$f"; return 0; fi
  done < <(find "$LOG_ROOT" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | sort -r)
  echo "No checkpoints found under $LOG_ROOT" >&2
  return 1
}
