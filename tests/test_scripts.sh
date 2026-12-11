#!/usr/bin/env bash
# Checks the helper scripts without a GPU, using a fake `uv` that only records its arguments.
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT

cp -r "$here" "$tmp/repo"
mkdir -p "$tmp/bin" "$tmp/home"
cat > "$tmp/bin/uv" <<'EOF'
#!/usr/bin/env bash
echo "uv $*" >> "$UV_LOG"
EOF
chmod +x "$tmp/bin/uv"

# run_a (older, 1 checkpoint), run_b (has model_50 and model_100), run_c (newest, no checkpoints yet)
logs="$tmp/mjlab/logs/rsl_rl/g1_velocity"
mkdir -p "$tmp/mjlab/src/mjlab" "$logs"/run_{a,b,c}/params
touch "$logs/run_a/model_50.pt" "$logs/run_b/model_50.pt" "$logs/run_b/model_100.pt"
echo "x: 1" > "$logs/run_b/params/env.yaml"; echo "y: 2" > "$logs/run_b/params/agent.yaml"

export PATH="$tmp/bin:$PATH" HOME="$tmp/home" MJLAB_DIR="$tmp/mjlab" UV_LOG="$tmp/uv.log"
s="$tmp/repo/scripts"
fails=0
ok()   { echo "ok    $1"; }
fail() { echo "FAIL  $1"; fails=1; }
expect() {  # expect "description" "text that must appear in the last uv call"
  if tail -n1 "$UV_LOG" | grep -qF -- "$2"; then ok "$1"; else fail "$1 (wanted: $2, got: $(tail -n1 "$UV_LOG"))"; fi
}

"$s/train.sh" >/dev/null;                         expect "train defaults" "train Mjlab-Velocity-Flat-Unitree-G1 --env.scene.num-envs 2048 --agent.max-iterations 5000"
NENVS=512 ITERS=10 "$s/train.sh" >/dev/null;      expect "train overrides" "--env.scene.num-envs 512 --agent.max-iterations 10"
"$s/train.sh" --video True >/dev/null;            expect "train passes extra args" "--video True"
"$s/resume.sh" >/dev/null;                        expect "resume" "--agent.resume True"
RUN=run_a CKPT=model_50.pt "$s/resume.sh" >/dev/null; expect "resume run + checkpoint" "--agent.load-run run_a --agent.load-checkpoint model_50.pt"
"$s/play.sh" >/dev/null;                          expect "play: highest checkpoint of newest run that has one" "--checkpoint-file $logs/run_b/model_100.pt --viewer viser"
"$s/play.sh" --video True >/dev/null;            expect "play: extra option without a path" "model_100.pt --viewer viser --video True"
"$s/play.sh" /some/path/model_9.pt >/dev/null;    expect "play: explicit path" "/some/path/model_9.pt"
CKPT_FLAG=--checkpoint_file VIEWER=native "$s/play.sh" >/dev/null; expect "play: flag and viewer overrides" "--checkpoint_file $logs/run_b/model_100.pt --viewer native"

out=$("$s/list_checkpoints.sh")
if grep -q "run_b   checkpoints: 2   newest: model_100.pt" <<< "$out"; then ok "list_checkpoints"; else fail "list_checkpoints"; fi
out=$(env PAGER=cat "$s/show_run_config.sh" "$logs/run_b")
if grep -q "y: 2" <<< "$out"; then ok "show_run_config"; else fail "show_run_config"; fi

"$s/snapshot_run.sh" test "$logs/run_b" --with-checkpoint >/dev/null
d=$(echo "$tmp"/repo/experiments/*_test)
if [ -f "$d/env.yaml" ] && [ -f "$d/agent.yaml" ] && [ -f "$d/metadata.txt" ] && [ -f "$d/notes.md" ] && [ -f "$d/model_100.pt" ]; then
  ok "snapshot_run"; else fail "snapshot_run"; fi

mkdir -p "$tmp/empty"
out=$(MJLAB_DIR="$tmp/empty" "$s/play.sh" 2>&1 || true)
if grep -q "No checkpoints found" <<< "$out"; then ok "play without checkpoints gives a clear error"; else fail "play without checkpoints"; fi

exit "$fails"
