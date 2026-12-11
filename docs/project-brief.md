# Project brief

## Goal

Train standing and walking locomotion policies for the Unitree G1 in simulation with reinforcement learning (typically
PPO), using reward shaping for balance, velocity tracking and energy efficiency. Domain randomization and sim-to-real
transfer are the main challenges before a policy can run on the physical G1.

## How the project addresses each part

| Part of the goal | How | Status |
|---|---|---|
| Locomotion policies in simulation (MuJoCo) | mjlab on MuJoCo Warp, `Mjlab-Velocity-Flat-Unitree-G1` | Working |
| Reinforcement learning, typically PPO | PPO through RSL-RL ([02](02-rl-and-ppo.md)) | Working |
| Walking | The velocity task trains walking and turning on command | In progress |
| Standing | A zero velocity command should give standing; to be verified in the viewer | To verify |
| Velocity tracking | The task's core objective | By design of the task |
| Reward shaping: balance, energy efficiency | The task's reward terms. Real list not yet reviewed | To review ([08](08-customization.md#check-rewards-and-randomization-in-your-run)) |
| Domain randomization | mjlab events and noise. Real list not yet reviewed; extend if missing | To review |
| Sim-to-real transfer | Sim-to-sim first ([05](05-sim-to-sim.md)), then hardware ([06](06-sim-to-real.md)) | Not started |

Do not claim sim-to-real results until a policy has actually run on the physical robot.

## Milestones

- [x] Install mjlab and run the demo
- [x] Train a first G1 velocity policy; checkpoints are saved
- [x] Watch checkpoints in the viewer
- [ ] Review the reward terms and randomization in `env.yaml`; document them here
- [ ] Train to convergence (flat reward curve, steady walking)
- [ ] Run controlled experiments (learning rate, environments, reward weights) and record them in `experiments/`
- [ ] Verify standing with a zero command
- [ ] Retrain with Unitree's task for your G1 variant
- [ ] Sim-to-sim test
- [ ] Real G1 test on a gantry, following [06](06-sim-to-real.md)

## Risks

| Risk | Mitigation |
|---|---|
| The built-in mjlab task does not match Unitree's deploy code | Retrain with Unitree's task before deploying |
| Slow training on a small GPU | Tune `NENVS`, run long jobs in tmux, consider a bigger or cloud GPU |
| Sim-to-real gap | Domain randomization, a second simulator, a cautious gantry test protocol |
| mjlab changes quickly | Record the mjlab commit with `snapshot_run.sh`; link to the official docs |
| Hardware safety | [06](06-sim-to-real.md) |
