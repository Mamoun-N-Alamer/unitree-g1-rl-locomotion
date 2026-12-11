#!/usr/bin/env bash
# Continue from the newest checkpoint. ITERS = ADDITIONAL iterations.
#   ./scripts/resume.sh
#   RUN=2026-11-17_14-46-47 ./scripts/resume.sh          # a specific run folder
#   RUN=2026-11-17_14-46-47 CKPT=model_250.pt ./scripts/resume.sh
set -euo pipefail
# shellcheck source=env.sh
source "$(dirname "${BASH_SOURCE[0]}")/env.sh"
need_mjlab
cd "$MJLAB_DIR"
args=(--agent.resume True)
if [ -n "${RUN:-}" ]; then args+=(--agent.load-run "$RUN"); fi
if [ -n "${CKPT:-}" ]; then args+=(--agent.load-checkpoint "$CKPT"); fi
echo "Resuming $TASK: $NENVS environments, $ITERS more iterations"
exec uv run train "$TASK" --env.scene.num-envs "$NENVS" --agent.max-iterations "$ITERS" "${args[@]}" "$@"
