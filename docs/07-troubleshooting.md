# 07 Troubleshooting

Run `./scripts/doctor.sh` first and include its output when asking for help.

| Symptom | Cause | Fix |
|---|---|---|
| `nvidia-smi` fails or shows no GPU | No working NVIDIA driver | Install the driver ([01](01-setup.md)) and reboot |
| `uv: command not found` | uv is in `~/.local/bin`, not yet on PATH | `source $HOME/.local/bin/env` or open a new terminal. Permanent: `echo 'source $HOME/.local/bin/env' >> ~/.bashrc` |
| A strange `^[[200~` glued to the start of a command | A stray paste marker | Retype the command or paste again |
| Paste does nothing in the terminal | Ctrl+V is not the terminal paste shortcut | Ctrl+Shift+V |
| Demo prints endless "solver iterations limit reached" | MuJoCo Warp warnings, not errors | Ignore unless a Traceback appears |
| W&B says "Invalid choice" | Only 1, 2 and 3 are valid | Type 1, 2 or 3 |
| Cannot copy the W&B API key | The full key is shown once, at creation | Create a new key and copy it from the dialog immediately |
| "unrecognized arguments" or a flag is rejected | The flag name or form differs in your version | `cd ~/mjlab && uv run train Mjlab-Velocity-Flat-Unitree-G1 --help`. Use hyphens, and give booleans an explicit `True`/`False`. For play: `CKPT_FLAG=--checkpoint_file ./scripts/play.sh` |
| `Checkpoint file not found` | A placeholder (`PATH/TO/...`, `...`) was typed literally | `./scripts/list_checkpoints.sh`, then use a real path |
| `No checkpoints found` | Training has not reached its first checkpoint (50 iterations), or the log path differs | Wait for iteration 50, or set `EXPERIMENT` / `MJLAB_DIR` in `scripts/env.sh` |
| `KeyboardInterrupt` traceback at the end of a log | The run was stopped with Ctrl+C | Expected. `./scripts/resume.sh` |
| CUDA out of memory | Too many environments, or the viewer is open | Halve `NENVS`, close the viewer and other GPU programs |
| Training stops when the terminal closes or the laptop sleeps | The process was tied to the terminal, or the machine suspended | Use tmux and disable suspend ([03](03-training.md#monitor-and-run-unattended)), then resume |
| NaN values or numerical errors | The simulation or training blew up | `./scripts/train.sh --enable-nan-guard True` to locate it; try a lower learning rate |
| The robot keeps falling in the viewer | An early checkpoint, a dummy agent (`--agent zero`), or training that is not improving | Check which checkpoint loaded, then the reward curves ([02 section 18](02-rl-and-ppo.md#18-reading-the-training-log)) |
| Training is slower while the viewer is open | They share the GPU | Close the viewer when not looking |
| The reward curve is flat for a very long time | A stuck policy, or rewards that do not guide it | Compare with a known-good run, read the reward terms ([08](08-customization.md)), try a lower learning rate |
| Resume loaded the wrong run | It picks the newest run folder | `RUN=<folder> ./scripts/resume.sh` |
| Python simulator: window opens but `Time` stays 0 | Joystick setup killed the physics thread | `USE_JOYSTICK = False` ([05](05-sim-to-sim.md#path-b-the-python-unitree_mujoco-what-has-been-tested-for-commands)) |
