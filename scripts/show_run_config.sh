#!/usr/bin/env bash
# Open the env and agent settings a run actually used (q to quit, :n for the next file).
#   ./scripts/show_run_config.sh                      # newest run
#   ./scripts/show_run_config.sh /path/to/run_folder
set -euo pipefail
# shellcheck source=env.sh
source "$(dirname "${BASH_SOURCE[0]}")/env.sh"
run="${1:-$(newest_run)}"
echo "Run: $run"
exec "${PAGER:-less}" "$run/params/env.yaml" "$run/params/agent.yaml"
