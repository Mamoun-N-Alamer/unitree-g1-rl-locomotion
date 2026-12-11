#!/usr/bin/env bash
# Start a training run. Extra arguments are passed to `uv run train`.
#   ./scripts/train.sh
#   NENVS=512 ITERS=2000 ./scripts/train.sh
set -euo pipefail
# shellcheck source=env.sh
source "$(dirname "${BASH_SOURCE[0]}")/env.sh"
need_mjlab
cd "$MJLAB_DIR"
echo "Training $TASK: $NENVS environments, $ITERS iterations"
exec uv run train "$TASK" --env.scene.num-envs "$NENVS" --agent.max-iterations "$ITERS" "$@"
