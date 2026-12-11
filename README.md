# Unitree G1 RL Locomotion

Train a **Unitree G1 humanoid** to stand and walk with **reinforcement learning (PPO)** in simulation, using
[mjlab](https://github.com/mujocolab/mjlab) (Isaac Lab's API on GPU-accelerated MuJoCo Warp), and prepare the policy for
sim-to-sim and sim-to-real testing.

This repository is the working project: a reproducible setup, small helper scripts, a detailed explanation of how the
learning works, experiment records, and a checklist for taking a policy toward the real robot. It does **not** copy mjlab;
it drives it.

## Status

| Stage | Status | Notes |
|---|---|---|
| Setup and training pipeline (mjlab, PPO, G1 velocity task) | Working | Training runs, checkpoints are saved, the viewer works |
| Training to a good walking policy | In progress | See [experiments/](experiments/) for the runs so far |
| Reward and domain-randomization review | To do | [docs/08](docs/08-customization.md#check-rewards-and-randomization-in-your-run) |
| Sim-to-sim (a second simulator) | Planned | [docs/05](docs/05-sim-to-sim.md) |
| Real G1 | Not started | [docs/06](docs/06-sim-to-real.md). Needs the robot, a gantry and Unitree's task |

## The pipeline

```mermaid
flowchart LR
    A["1. Train in mjlab<br/>PPO, thousands of parallel G1s"] --> B["2. Evaluate checkpoints<br/>uv run play"]
    B --> C["3. Sim-to-sim<br/>a second simulator"]
    C --> D["4. Real G1<br/>gantry, remote, safety"]
```

## Quick start

Requires Linux with an **NVIDIA GPU and driver** (macOS cannot train). Python is installed for you by `uv`.

```bash
git clone https://github.com/Mamoun-N-Alamer/unitree-g1-rl-locomotion.git
cd unitree-g1-rl-locomotion
chmod +x scripts/*.sh tests/*.sh   # once, if the scripts are not executable after cloning
./scripts/setup.sh                 # installs uv, clones mjlab to ~/mjlab
./scripts/doctor.sh                # checks GPU, uv and mjlab
NENVS=512 ITERS=500 ./scripts/train.sh
```

The first run downloads several GB (PyTorch, GPU libraries) and compiles GPU code, so expect a few minutes before the
iteration counter appears. A checkpoint is written every 50 iterations. In a **second terminal**:

```bash
./scripts/play.sh                  # newest checkpoint, opens a viewer in your browser (Viser)
./scripts/monitor_gpu.sh           # GPU load, memory and temperature
```

If you have more than about 6 GB of GPU memory, raise `NENVS` (see [docs/03-training.md](docs/03-training.md)).
Optional: `cd ~/mjlab && uv run wandb login` for live training curves.

## Scripts

All scripts read their defaults from [`scripts/env.sh`](scripts/env.sh). Override any value inline, for example
`NENVS=1024 ./scripts/train.sh`.

| Script | What it does |
|---|---|
| `setup.sh` | Installs `uv` and clones mjlab (safe to rerun) |
| `doctor.sh` | Checks the NVIDIA driver, uv and mjlab; prints versions |
| `train.sh` | Starts training (`TASK`, `NENVS`, `ITERS`; extra arguments are passed through) |
| `resume.sh` | Continues from the newest checkpoint (`RUN` and `CKPT` pick a specific one) |
| `play.sh [path]` | Watches a checkpoint (default: the newest). `VIEWER=native` for a desktop window |
| `monitor_gpu.sh [seconds]` | One short GPU status line every few seconds |
| `list_checkpoints.sh` | One line per run: how many checkpoints, which is the newest |
| `show_run_config.sh [run]` | Opens the exact `env.yaml` and `agent.yaml` a run used |
| `snapshot_run.sh NAME` | Saves a run's settings and metadata into `experiments/` |

`bash tests/test_scripts.sh` checks the scripts without a GPU.

## Documentation

| Doc | Contents |
|---|---|
| [01 Setup](docs/01-setup.md) | Requirements, installation, Weights & Biases |
| [02 RL and PPO explained](docs/02-rl-and-ppo.md) | How the learning works, in detail, with the G1's real settings |
| [03 Training](docs/03-training.md) | Commands, environments, iterations, resuming, long runs, multi-GPU |
| [04 Evaluation](docs/04-evaluation.md) | Viewing checkpoints, recording video, reading the training log |
| [05 Sim-to-sim](docs/05-sim-to-sim.md) | Testing a policy in a second simulator |
| [06 Sim-to-real](docs/06-sim-to-real.md) | Checklist and safety for the physical G1 |
| [07 Troubleshooting](docs/07-troubleshooting.md) | Errors and fixes |
| [08 Customization](docs/08-customization.md) | Reading and changing rewards, settings, tasks |
| [Project brief](docs/project-brief.md) | Goals, what is covered, milestones |
| [Glossary](docs/glossary.md) | RL terms in plain language |

## Results

*Fill this in as the project progresses. Add images to `docs/img/`.*

| Run | Environments | Iterations | Final mean reward | Notes |
|---|---|---|---|---|
| baseline | | | | [experiments/](experiments/) |

- Reward curve: *(screenshot or W&B link)*
- Video of the best checkpoint: *(link)*

## Safety

A policy that works in simulation can still fall or move violently on a real humanoid. Read
[docs/06-sim-to-real.md](docs/06-sim-to-real.md) before running anything on hardware, and always test on a gantry with an
emergency stop within reach.

## Credits and licenses

Built on: [mjlab](https://github.com/mujocolab/mjlab), [MuJoCo Warp](https://github.com/google-deepmind/mujoco_warp),
[RSL-RL](https://github.com/leggedrobotics/rsl_rl), and Unitree's
[unitree_rl_mjlab](https://github.com/unitreerobotics/unitree_rl_mjlab) and
[unitree_mujoco](https://github.com/unitreerobotics/unitree_mujoco). Each has its own license, so check them before
redistributing anything from them. This repository's own files are under the [MIT License](LICENSE).

Learning resources: [Sutton and Barto, *Reinforcement Learning: An Introduction*](http://incompleteideas.net/book/the-book-2nd.html),
[OpenAI Spinning Up](https://spinningup.openai.com), the [PPO paper](https://arxiv.org/abs/1707.06347) and the
[GAE paper](https://arxiv.org/abs/1506.02438).
