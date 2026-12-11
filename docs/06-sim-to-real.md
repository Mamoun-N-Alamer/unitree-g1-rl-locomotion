# 06 Sim-to-real

**Status: not started.** Do not run anything on the physical robot until [05](05-sim-to-sim.md) passes.

> **Safety first.** A learned policy that looks good in simulation can still fall or move violently on hardware, because
> the real robot's motors, floor and sensors differ from the simulation. A humanoid of this size can injure people and
> damage itself. Never test an unproven policy on a free-standing robot. Follow Unitree's own safety instructions at all
> times; this page is a checklist, not a substitute.

## Prerequisites

- [ ] The policy is trained to convergence (flat reward curve, steady walking in the viewer), not an early checkpoint.
- [ ] It was trained with Unitree's task for **your** variant (29-DOF or 23-DOF).
- [ ] It passed sim-to-sim without strange behavior.
- [ ] You have read the current unitree_rl_mjlab README and Unitree's G1 documentation.

## Physical setup

- [ ] The robot is **hanging from a gantry or hoist** (or firmly supported), with the area around it clear.
- [ ] A person holds the remote / emergency stop within reach **for the entire test**.
- [ ] The first run is short and slow. Stop at the first abnormal movement.

## Connection and controller

From the unitree_rl_mjlab README at the time of writing **(verify against Unitree's current documentation)**:

1. Put the robot in zero-torque mode, then enter debug mode with the remote control (the README gives the button
   combination, L2+R2 for debug mode).
2. Connect your PC by ethernet and give it a static IP in the robot's subnet (the README uses 192.168.123.222 with mask
   255.255.255.0).
3. Find the name of the wired interface and start the controller on it:
   ```bash
   ip a
   cd deploy/robots/g1/build
   ./g1_ctrl --network=YOUR_INTERFACE
   ```
   Replace `YOUR_INTERFACE` with the interface name `ip a` shows for the wired connection (the README's example is
   `enp5s0`; yours will differ).
4. Never run two controllers at once. Follow Unitree's documentation for how the on-board controller is handled in
   low-level mode.

## Test protocol *(general practice, my suggestion)*

1. **Feet off the ground**, supported. Check that the joints move sensibly and nothing saturates.
2. **Feet touching, most weight on the gantry.** Check standing and weight shifting.
3. **Gradually reduce the support.** Only then try small velocity commands.
4. Increase speed slowly. Keep the gantry attached until behavior is repeatable.

**Stop immediately** on: violent or high-frequency joint motion, unexpected loud noises, overheating warnings, loss of
communication, or any behavior you do not understand.

## After each test

- Save what happened in `experiments/` (policy, settings, what the robot did, anything surprising).
- Compare with the simulation. Differences point to what to randomize or model better, and then retrain.
