# 04 Evaluation

Evaluation uses `uv run play`. Training itself shows no robot window: it simulates thousands of robots without drawing
them, which keeps it fast.

## Watch a checkpoint

```bash
./scripts/play.sh                                    # highest checkpoint of the newest run, in your browser (Viser)
./scripts/play.sh /full/path/to/model_250.pt         # a specific file
VIEWER=native ./scripts/play.sh                      # a desktop MuJoCo window instead
```

- Viser starts a small web server. Open the address the terminal prints (typically `http://localhost:8080`).
- Use a **real full path**. Typing a placeholder such as `PATH/TO/model.pt` literally gives "Checkpoint file not found".
  `./scripts/list_checkpoints.sh` shows what exists.
- If your mjlab version rejects the flag spelling: `CKPT_FLAG=--checkpoint_file ./scripts/play.sh`.
- Newer mjlab docs also accept `--checkpoint-file latest`; the script resolves the newest checkpoint itself so it does not
  depend on that.

## While training runs

Use a **second terminal** and rerun `./scripts/play.sh` (Ctrl+C first) to see newer checkpoints. The mjlab changelog mentions
a Checkpoints tab in the Viser viewer for swapping checkpoints without restarting, and a panel with one bar per reward term;
these depend on the version **(unverified for yours)**.

- The viewer shares GPU memory and compute with training. Close it when not looking, and first if you hit an out-of-memory
  error.
- The native viewer supports pushing the robot with the mouse; Viser does not (per the docs).
- In the viewer the robot only resets when it falls: the play configuration has no time limit and no randomization.

## Check the setup without a policy

```bash
cd ~/mjlab && uv run play Mjlab-Velocity-Flat-Unitree-G1 --agent zero
```

`--agent zero` sends zero actions and `--agent random` random ones. If a robot flops, check you did not leave one on.

## Record video

```bash
./scripts/train.sh --video True              # rollout videos during training (slower); saved under the run's videos/train
./scripts/play.sh --video True --video-length 300   # a short clip of the newest checkpoint
```

Some docs pages show `--video` without a value. If one form is rejected, try the other or check `--help`
**(version dependent)**.

## What to expect

- **First few hundred iterations:** the robot falls, shuffles or stands briefly. That is normal and means the pipeline works.
- Over training it typically stays up longer, then steps, then walks and turns on command *(typical pattern, not a schedule)*.
- Compare an early and a late checkpoint side by side.
- The viewer shows **one** checkpoint at one moment; the W&B curves show the whole run. Use both.
- If a long run still only falls and the reward curve is flat, read the log table in
  [02 section 18](02-rl-and-ppo.md#18-reading-the-training-log) and [07](07-troubleshooting.md), then review the rewards.
