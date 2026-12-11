# 08 Customization

## Where things live in mjlab

```bash
cd ~/mjlab
ls src/mjlab/tasks/velocity/config/g1/                 # the G1 velocity task: environment and PPO runner settings
less src/mjlab/tasks/velocity/mdp/rewards.py            # the reward functions
```

The official docs also have pages on Observations, Actions, Rewards, Terminations, Commands, Events, Domain Randomization,
Curriculum, Distributed Training and Cloud Training.

## Check rewards and randomization in your run

Every run saves the exact settings it used. Use them to confirm what the policy is really trained on (and to document it
in the [project brief](project-brief.md)):

```bash
RUN=$(find ~/mjlab/logs/rsl_rl/g1_velocity -mindepth 1 -maxdepth 1 -type d | sort | tail -n1)
grep -n -i -A3 reward "$RUN/params/env.yaml" | head -60
```

```bash
RUN=$(find ~/mjlab/logs/rsl_rl/g1_velocity -mindepth 1 -maxdepth 1 -type d | sort | tail -n1)
grep -n -i -E "event|randomi|friction|push|noise" "$RUN/params/env.yaml" | head -40
```

What to look for:

- **Rewards:** velocity tracking, body orientation (balance), and penalties on action changes, joint speed or energy use.
  Those are what "balance, velocity tracking and energy efficiency" map to.
- **Randomization:** random friction, mass or pushes, and observation noise.
- **Standing:** whether the task has a standing behavior or whether a zero velocity command makes it stand **(unverified;
  test it in the viewer)**.

Write what you find into [`project-brief.md`](project-brief.md).

## Change settings from the command line

Every field of the configuration can be overridden with dot-separated flags:

```bash
cd ~/mjlab
uv run train Mjlab-Velocity-Flat-Unitree-G1 --help | grep -i learning-rate
```

```bash
./scripts/train.sh --agent.algorithm.learning-rate 3e-4
```

## A simple experiment plan

Change **one** thing per run, keep everything else the same, and compare the W&B curves. Record each with
`./scripts/snapshot_run.sh NAME`.

| Experiment | How | What to watch |
|---|---|---|
| Lower learning rate | `--agent.algorithm.learning-rate 3e-4` | Is the reward curve smoother? Slower? |
| More exploration | Raise `entropy_coef` (find its flag with `--help`) | Does the action noise std stay higher longer? Is the final walk better? |
| Bigger batch | Double `NENVS` | Reward per hour of wall-clock time, not per iteration |
| Reward weight | Edit one weight in the reward config | Which behavior changes, and which other terms react? |
| Rough terrain | `TASK=Mjlab-Velocity-Rough-Unitree-G1 ./scripts/train.sh` | How much longer does it take to learn? |

## Keep your own work in your own package

The mjlab docs recommend depending on mjlab from your own uv project instead of editing mjlab:

```bash
uv init --package my_rl_project
cd my_rl_project
uv add --editable ~/mjlab
```

Your tasks, rewards and settings then live in your package. The docs describe registering a task (a
`register_mjlab_task` call); use the G1 velocity task as a template, and see the tutorials section for a step-by-step
environment tutorial (it uses a simple cart-pole).

## Other built-in tasks

- **Rough terrain:** `Mjlab-Velocity-Rough-Unitree-G1` (same commands, more compute).
- **Motion imitation:** `Mjlab-Tracking-Flat-Unitree-G1` learns to copy a reference motion. Motions are stored through a
  W&B registry; read the docs' motion-imitation page first. The training command has this shape:
  ```bash
  TASK=Mjlab-Tracking-Flat-Unitree-G1 ./scripts/train.sh --registry-name ORG/motions/MOTION
  ```
  Replace `ORG/motions/MOTION` with your registry path.
