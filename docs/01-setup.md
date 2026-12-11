# 01 Setup

## Requirements

| Item | Requirement |
|---|---|
| Operating system | Linux for training. macOS and Windows (WSL) can evaluate but not train |
| GPU | NVIDIA, with a working driver. CUDA 12.4 or newer is recommended by the mjlab docs |
| Python | 3.10 or newer. `uv` installs and manages it |
| Disk and network | A few GB of downloads on the first run **(approximate)** |
| Optional | A free [Weights & Biases](https://wandb.ai) account for training curves |

## Install

The script does everything below and is safe to rerun:

```bash
./scripts/setup.sh
./scripts/doctor.sh
```

### What it does, step by step

1. **Checks the GPU driver.** `nvidia-smi` must work. On Ubuntu, if it does not:

   ```bash
   sudo ubuntu-drivers install
   sudo reboot
   ```

   On other distributions, follow your distribution's NVIDIA driver instructions. You normally do not install the CUDA
   toolkit yourself, because the Python packages bring their own CUDA libraries **(unverified for every setup)**.

2. **Installs [uv](https://astral.sh/uv)** with the official installer, if missing.
   `uv` reads a project's package list, creates a private environment inside the project folder, installs exact versions,
   and runs commands there with `uv run`. You never activate anything. If a terminal says `uv: command not found`, run
   `source $HOME/.local/bin/env` or open a new terminal.

3. **Clones mjlab** to `~/mjlab` (change with `MJLAB_DIR`).

### First run

```bash
cd ~/mjlab && uv run demo
```

The first run downloads PyTorch, GPU libraries and MuJoCo Warp, then compiles GPU code. A viewer opens with a
pre-trained G1 dancing. **It never ends on its own: press Ctrl+C.** Repeated "solver iterations limit reached" lines are
warnings, not errors. If another Python virtual environment is active in that terminal, run `deactivate` first.

## Weights & Biases (optional but recommended)

W&B plots reward and episode length while you train, which is the best way to judge progress.

1. In your browser: user settings, API keys, **New key**. **Copy the full key immediately.** It is shown only once; the
   list afterwards shows a shortened form that cannot be used to log in.
2. In a terminal: `cd ~/mjlab && uv run wandb login`, then paste with **Ctrl+Shift+V** (nothing appears on screen).

When training starts it may ask `(1) Create a W&B account (2) Use an existing account (3) Don't visualize my results`.
Only 1, 2 or 3 are valid.

> **Never commit the key.** `.gitignore` excludes `.env` and `*.key`, but the safest habit is to keep it out of the
> repository entirely. If it leaks, delete it on the W&B settings page and create a new one.

## Check

`./scripts/doctor.sh` prints `ok` or `FAIL` for the driver, `uv` and mjlab, plus versions. Include its output when
reporting a problem.
