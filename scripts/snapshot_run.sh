#!/usr/bin/env bash
# Save a run's settings + metadata into experiments/ so the result can be reproduced.
#   ./scripts/snapshot_run.sh baseline
#   ./scripts/snapshot_run.sh lr-3e-4 /path/to/run_folder --with-checkpoint
set -euo pipefail
# shellcheck source=env.sh
source "$(dirname "${BASH_SOURCE[0]}")/env.sh"

name=""; run=""; with_ckpt=0
for a in "$@"; do
  case "$a" in
    --with-checkpoint) with_ckpt=1 ;;
    *) if [ -z "$name" ]; then name="$a"; else run="$a"; fi ;;
  esac
done
[ -n "$name" ] || { echo "usage: snapshot_run.sh NAME [RUN_DIR] [--with-checkpoint]" >&2; exit 1; }
[ -n "$run" ] || run=$(newest_run)

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
out="$root/experiments/$(date +%Y-%m-%d)_$name"
mkdir -p "$out"
cp "$run/params/env.yaml" "$run/params/agent.yaml" "$out/"
{
  echo "date: $(date -Iseconds)"
  echo "run_dir: $run"
  echo "mjlab_commit: $(git -C "$MJLAB_DIR" rev-parse HEAD 2>/dev/null || echo unknown)"
  echo "uv: $(uv --version 2>/dev/null || echo unknown)"
  echo "gpu: $(nvidia-smi --query-gpu=name,driver_version,memory.total --format=csv,noheader 2>/dev/null | head -n1 || echo unknown)"
  echo "checkpoints: $(find "$run" -maxdepth 1 -name 'model_*.pt' | wc -l)"
} > "$out/metadata.txt"
cp "$root/experiments/TEMPLATE.md" "$out/notes.md"
if [ "$with_ckpt" = 1 ]; then
  ckpt=$(find "$run" -maxdepth 1 -name 'model_*.pt' | sort -V | tail -n1)
  [ -n "$ckpt" ] || { echo "No checkpoint in $run to copy" >&2; exit 1; }
  cp "$ckpt" "$out/"
fi
echo "Saved to $out  (fill in notes.md, then git add + commit)"
