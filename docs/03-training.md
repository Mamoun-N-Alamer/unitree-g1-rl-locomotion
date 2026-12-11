# 03 Training

Defaults live in [`scripts/env.sh`](../scripts/env.sh): task `Mjlab-Velocity-Flat-Unitree-G1`, 2048 environments, 5000
iterations. Override any of them inline. Each script prints the exact command it runs, so you can also copy it.

## Start a run

```bash
./scripts/train.sh                              # 2048 environments, 5000 iterations
NENVS=512 ITERS=2000 ./scripts/train.sh         # smaller GPU or a short test
```

Equivalent to:

```bash
cd ~/mjlab
TASK=Mjlab-Velocity-Flat-Unitree-G1
uv run train $TASK --env.scene.num-envs 2048 --agent.max-iterations 5000
```

| Part | Meaning |
|---|---|
| `uv run train` | mjlab's training script, run in its private environment |
| `$TASK` | The task: a G1 learning to follow velocity commands on flat ground |
| `--env.scene.num-envs N` | Parallel robots. Newer docs pages also show `--num-envs`; check `uv run train $TASK --help` |
| `--agent.max-iterations N` | Iterations to run (on a resume: *additional* iterations). Always set it explicitly |
| `--agent.resume True` | Continue from the newest checkpoint |
| `--gpu-ids 0 1` | Use several GPUs |
| `--video True` | Record rollout videos (slows training) |
| `--enable-nan-guard True` | Debug aid for numerical blow-ups |

Syntax rules from the docs: option names use hyphens, and boolean options need an explicit `True` or `False`
(`--agent.resume True`, not `--agent.resume`).

A checkpoint is saved every 50 iterations, so do not stop a run before the first one appears.

## How many environments

More environments use more GPU memory. Starting points **(my suggestion, not official numbers; always measure)**:

| GPU memory | Start with `NENVS` |
|---|---|
| 4 to 6 GB | 512, then try 1024 to 2048 if memory stays low |
| 8 to 12 GB | 2048 |
| 16 GB or more | 4096 (the number used in the docs' examples) |

- Watch memory in a second terminal: `./scripts/monitor_gpu.sh`. Far below capacity: raise `NENVS` next run. Out-of-memory
  error: halve it.
- **Bigger is not automatically faster.** Once GPU utilization is near 100%, doubling the environments roughly doubles the
  time per iteration; what you gain is a smoother learning signal. Compare reward curves against **wall-clock time** in
  W&B, not iteration count *(my suggestion)*.

## How long

- The G1 example config in the docs has `max_iterations` = 30,000, but the docs' resume section mentions a default of 300.
  They disagree, so **always set `ITERS`**.
- A first run of about 5000 iterations is *(my suggestion)*. Look at the curves and the viewer, then extend with resume if
  the robot has not converged.
- How long a good gait takes depends on the GPU, environments and settings. **(unverified)**. Judge by the curves.

## Resume

```bash
./scripts/resume.sh                                   # newest checkpoint, ITERS more iterations
RUN=2026-11-17_14-46-47 ./scripts/resume.sh           # a specific run folder (see list_checkpoints.sh)
RUN=2026-11-17_14-46-47 CKPT=model_250.pt ./scripts/resume.sh
```

- **Carried over:** the learned policy and the iteration count. A resume from `model_1250.pt` continues from about 1250.
- **Not carried over:** progress after the last checkpoint (up to about 50 iterations). W&B starts a *new* run, so you get a
  second curve. To keep one curve, set the old run's ID (not display name):
  `WANDB_RUN_ID=OLD_RUN_ID WANDB_RESUME=must ./scripts/resume.sh`.
- **Newest run is used by default.** If you started a short test run afterwards, name the run you want with `RUN`.
- Changing `NENVS` on a resume should work but is untested here; check the curve. Changing the network size breaks loading.
  Changing a reward works but shifts the curve, because the policy now optimizes something new.

## Where results go

```text
~/mjlab/logs/rsl_rl/g1_velocity/YYYY-MM-DD_HH-MM-SS/
    model_50.pt, model_100.pt, ...    policy checkpoints
    params/env.yaml                   the full environment settings used
    params/agent.yaml                 the full PPO and runner settings used
```

```bash
./scripts/list_checkpoints.sh        # one line per run, newest first
```

### Read a run's settings

```bash
./scripts/show_run_config.sh          # newest run: env.yaml, then agent.yaml (q to quit, :n for next file)
```

Keep a record of any run you care about:

```bash
./scripts/snapshot_run.sh baseline    # copies both YAML files + metadata into experiments/
```

## Monitor and run unattended

```bash
./scripts/monitor_gpu.sh              # second terminal: utilization, memory, temperature, power
nvidia-smi -q -d PERFORMANCE | grep -i -A8 throttle    # "Not Active" next to most reasons is what you want
```

| Reading | Meaning |
|---|---|
| Utilization 80 to 100% | Good, the GPU is working |
| Memory far below capacity | Room for more environments |
| Memory near capacity | Close to out-of-memory: lower `NENVS` |
| Temperature | Laptops commonly run in the 70s to 80s C under load. Sustained high 80s can cause slowdowns. Limits differ per GPU **(check your model)** |

Before leaving a run for hours:

- Plug the laptop in (on battery the GPU is throttled), keep the lid open and the vents clear.
- Stop the machine suspending (Ubuntu with GNOME; to undo, use `'suspend'` instead of `'nothing'`):
  ```bash
  gsettings set org.gnome.settings-daemon.plugins.power sleep-inactive-ac-type 'nothing'
  ```
- Close the viewer and other GPU-heavy programs.
- Run inside **tmux** so closing the terminal does not kill training:
  ```bash
  sudo apt install -y tmux
  tmux new -s train        # start ./scripts/train.sh inside; detach with Ctrl+B then D
  tmux attach -t train     # come back later
  ```

## More than one GPU

```bash
nvidia-smi -L                         # only NVIDIA GPUs count; integrated Intel/AMD graphics cannot train
```

If it lists two or more, the docs describe `--gpu-ids`:

```bash
./scripts/train.sh --gpu-ids 0 1
```

**(untested here)**. Whether `NENVS` is per GPU or in total is covered on mjlab's *Distributed Training* docs page. With one
GPU, a larger `NENVS` is how to use it fully.
