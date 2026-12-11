#!/usr/bin/env bash
# One-time setup: installs uv (if missing) and clones mjlab. Safe to run again.
set -euo pipefail
# shellcheck source=env.sh
source "$(dirname "${BASH_SOURCE[0]}")/env.sh"

command -v nvidia-smi >/dev/null || echo "WARNING: nvidia-smi not found. Install the NVIDIA driver before training."

if ! command -v uv >/dev/null; then
  curl -LsSf https://astral.sh/uv/install.sh | sh   # official installer
  # shellcheck disable=SC1091
  . "$HOME/.local/bin/env"
fi

if [ ! -d "$MJLAB_DIR" ]; then
  git clone https://github.com/mujocolab/mjlab.git "$MJLAB_DIR"
fi

echo "Setup done. Next:"
echo "  ./scripts/doctor.sh                 # check the setup"
echo "  cd $MJLAB_DIR && uv run demo        # first run downloads a lot; Ctrl+C to stop"
echo "  cd $MJLAB_DIR && uv run wandb login # optional dashboard"
echo "  ./scripts/train.sh                  # start training"
