#!/usr/bin/env bash
# Watch a checkpoint. No argument = the newest checkpoint of any run.
#   ./scripts/play.sh
#   ./scripts/play.sh /full/path/to/model_250.pt
#   VIEWER=native ./scripts/play.sh
#   ./scripts/play.sh --video True --video-length 300     # extra options go to `uv run play`
# If your mjlab version rejects the flag spelling: CKPT_FLAG=--checkpoint_file ./scripts/play.sh
set -euo pipefail
# shellcheck source=env.sh
source "$(dirname "${BASH_SOURCE[0]}")/env.sh"
need_mjlab
# First argument is a checkpoint path unless it starts with "--" (then it is an extra option).
if [ $# -ge 1 ] && [ "${1#--}" = "$1" ]; then ckpt="$1"; shift; else ckpt=$(newest_checkpoint); fi
echo "Playing $ckpt"
cd "$MJLAB_DIR"
exec uv run play "$TASK" "${CKPT_FLAG:---checkpoint-file}" "$ckpt" --viewer "${VIEWER:-viser}" "$@"
