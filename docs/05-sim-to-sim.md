# 05 Sim-to-sim

**Status: planned.** This page is the plan, based on Unitree's `unitree_rl_mjlab` README. Read that README alongside it: it
is the authority and it changes.

## Why

A policy trained in one physics engine can quietly exploit that engine's quirks. Running it in a *second* simulator, through
the *same code path the real robot will use*, finds problems cheaply and safely: mismatched observation order, wrong joint
order, a wrong robot variant, communication errors. If it fails here, it would have failed on hardware.

## Prerequisite: train with Unitree's task

Unitree's deploy controller feeds the policy a specific list of inputs in a specific order and sends outputs to specific
joints. The policy must be trained with the **matching** task. The built-in mjlab task
(`Mjlab-Velocity-Flat-Unitree-G1`) is excellent for learning, but it is **not verified** to match Unitree's deploy code.
Unitree's repo defines its own G1 tasks, such as `Unitree-G1-Flat` and `Unitree-G1-23Dof-Flat`. Pick the one matching your
robot's joint count (29 or 23 degrees of freedom).

## Path A: Unitree's own pipeline (recommended)

Per the unitree_rl_mjlab README:

1. **Install the repo** following its setup guide (`doc/setup_en.md` in that repo). It needs Unitree's C++ SDK and related
   dependencies for the controller.
2. **Train with Unitree's task.** The README's example (scale `num-envs` down for a smaller GPU):
   ```bash
   python scripts/train.py Unitree-G1-Flat --env.scene.num-envs=4096
   ```
   Results appear under `logs/rsl_rl/g1_velocity/<timestamp>/model_<iteration>.pt`.
3. **Check it in the viewer:**
   ```bash
   python scripts/play.py Unitree-G1-Flat --checkpoint_file=logs/rsl_rl/g1_velocity/<timestamp>/model_<iteration>.pt
   ```
4. **Export.** Training also writes `policy.onnx` and `policy.onnx.data`. Place them in
   `deploy/robots/g1/config/policy/velocity/v0/exported`. *(Check the README for the exact export step in your version.)*
5. **Build the controller:**
   ```bash
   cd deploy/robots/g1
   mkdir build && cd build
   cmake .. && make
   ```
6. **Start the simulator.** The repo integrates a C++ `unitree_mujoco` in its `simulate/` folder. Build it and select the G1
   in its config as the README describes. **The README notes that a gamepad must be connected** (it is how you command the
   robot). If you have no gamepad, a workaround is **unverified**: look for a joystick option in the simulator's config.
7. **Run the controller against the simulator** (loopback network):
   ```bash
   cd deploy/robots/g1/build
   ./g1_ctrl --network=lo
   ```
8. **Drive it** with the gamepad and watch.

## Path B: the Python `unitree_mujoco` (what has been tested for commands)

Used earlier in this project to confirm the DDS interface: it publishes `rt/lowstate` and subscribes to `rt/lowcmd`, the
same topics as the real G1. Settings that worked in `simulate_python/config.py`:

```python
ROBOT = "g1"
USE_JOYSTICK = False        # essential without a gamepad, see below
ENABLE_ELASTIC_BAND = True  # in the window: 9 toggles the band, 7 and 8 lower and raise it
DOMAIN_ID = 1
INTERFACE = "lo"
```

**Lesson learned:** with `USE_JOYSTICK = True` and no gamepad, the joystick setup failed inside the *physics thread*, which
died silently. The window still opened, but the info panel's `Time` stayed at 0.000, every state value stayed 0, and
commands did nothing. If `Time` does not count up, look at this first.

Whether Unitree's `g1_ctrl` works with the Python simulator is **untested**. The controller and the simulator must use the
same DDS domain ID, and the README's value is not verified here. Prefer Path A.

## What "passing" looks like

| Check | Pass |
|---|---|
| Stands | Holds a stable stance with zero command, without drifting steadily |
| Tracks commands | Forward, sideways and turning commands produce matching motion |
| Smooth | No violent joint snapping or high-frequency shaking |
| Robust | Recovers from small pushes (mouse perturbation or the elastic band) |
| Software | No repeated DDS or timing errors in the controller output |

## If it fails

| Symptom | Likely cause (general guidance) |
|---|---|
| Collapses immediately | Wrong robot variant (23 vs 29 DOF), joint-order mismatch, or a policy trained with a task that does not match the deploy code |
| Shakes or jitters | Policy not converged, or control gains/timing differ from training |
| Controller runs but the robot does nothing | DDS network or domain ID mismatch, or the simulator physics is not running (check `Time`) |
| Works in mjlab, not here | Expected sometimes: the second simulator exposes weaknesses. Add observation noise or domain randomization and retrain |

Record the outcome in `experiments/` ([README](../experiments/README.md)).
