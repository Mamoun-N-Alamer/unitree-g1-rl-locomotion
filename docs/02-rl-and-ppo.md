# 02 Reinforcement learning and PPO, explained

You can run the project without reading this page, but knowing what the numbers in the training log mean is what lets you
fix problems. Numbers quoted for the G1 come from mjlab's own G1 velocity configuration in the official documentation.
Your installed version may differ slightly: the exact settings of any run are saved in its `params/agent.yaml`
(see [03](03-training.md#read-a-runs-settings)).

## 1. The core idea

In reinforcement learning (RL) nobody shows the robot how to walk. The robot (the **agent**) tries actions in a simulated
world (the **environment**), gets a number after each step (the **reward**), and slowly changes its behavior so the total
reward goes up. Walking is not programmed. It emerges because falling scores badly and moving as commanded scores well.

```mermaid
flowchart LR
    A["Agent<br/>(the policy: a neural network)"] -- "action: target joint positions" --> E["Environment<br/>(simulated G1, floor, physics)"]
    E -- "observation + reward" --> A
```

One attempt, from reset to a fall or time limit, is an **episode**. Training is millions of them.

## 2. Vocabulary

| Term | Meaning | In the G1 task |
|---|---|---|
| Environment | The world the agent acts in | Simulated G1, floor and physics (MuJoCo Warp) |
| Observation | What the agent can sense at one moment | Joint angles and speeds, body tilt, body rotation rate, the commanded velocity |
| Action | What the agent does | Target joint positions |
| Reward | A score after each step | Higher for following the velocity command, lower for falling or jerky motion |
| Policy | The rule choosing actions from observations, $\pi(a \mid s)$ | A neural network (the *actor*) |
| Episode | One attempt from reset to end | Starts standing; ends on a fall or at a time limit |

## 3. Return, discount, value and advantage

The agent wants a good *total* reward over the attempt, with nearer rewards counting slightly more. That total is the
**return**:

$$G_t = r_t + \gamma\, r_{t+1} + \gamma^2\, r_{t+2} + \gamma^3\, r_{t+3} + \dots$$

The **discount factor** $\gamma$ is **0.99** in mjlab's G1 config. A reward 50 steps ahead then counts about 0.6 as much as
one now, and one 100 steps ahead about 0.37. Values near 1 make the robot far-sighted, which matters for walking: a
stumble now causes a fall a second later.

- **Value** $V(s)$: the return expected from situation $s$ if the agent keeps following its policy ("how good is this
  situation?"). A second network, the **critic**, learns to predict it.
- **Advantage** $A(s,a)$: how much better a specific action was than the policy's average action in that situation.
  Positive means "do this more", negative means "do this less". The whole learning signal is built from advantages.

## 4. How this maps to the G1 (typical setup)

> The exact lists differ between versions. This is the typical pattern for a legged-robot velocity task, **not copied
> from mjlab's code**. See your run's `params/env.yaml` for the real lists.

| Piece | Typical contents |
|---|---|
| Observation (actor) | Body rotation rate (IMU), direction of gravity in the body frame (how tilted the robot is), the velocity command, joint positions relative to the standing pose, joint velocities, the previous action. Only things the real robot can measure |
| Observation (critic) | The same plus simulator-only "privileged" information such as true body velocity. Training only |
| Action | Target joint positions, turned into torques by a simulated PD controller (a spring-damper) |
| Command | A desired forward speed, sideways speed and turning rate, re-chosen at random every few seconds |
| Rewards | Tracking the commanded velocities; small penalties for jerky actions, high joint speeds, energy use, body tilt and joint-limit violations |
| Termination | The episode ends if the robot falls, or at a time limit |

## 5. The policy network

In mjlab's G1 configuration both the actor and the critic are MLPs with hidden layers of **512, 256 and 128** units and
**ELU** activations, and inputs are normalized with running statistics (`obs_normalization=True`). Normalizing matters
because joint angles, velocities and tilts live on very different numeric scales.

- **Actor:** reads an observation and outputs the *mean* of a Gaussian (bell-curve) distribution over actions, plus a
  learned spread. In training the action is *sampled* from it (built-in exploration). When evaluating or deploying, the
  mean action is typically used *(typical behavior; mjlab's play code not inspected)*.
- **Critic:** outputs one number, the value. It is only used to compute advantages in training and is **not** deployed.
  Only the actor goes on the robot.

## 6. Why thousands of environments

- **Speed:** one GPU simulates thousands of robots in parallel, so experience arrives very fast.
- **Signal quality:** a large batch from many robots in many different situations gives smoother, more reliable updates
  than a few correlated trajectories.
- **Trade-off:** more environments cost GPU memory, and once the GPU is saturated each iteration just takes longer
  ([03](03-training.md#how-many-environments)).

## 7. Reward design

The reward is the *only* way to tell the robot what you want, and it will exploit any loophole.

- **Balance goals and penalties.** Too-strong penalties make standing still the safest behavior. Ignoring smoothness gives
  violent, jittery motion that will not survive on hardware.
- **Expect reward hacking.** When the robot does something strange, ask which reward term it is exploiting.
- **Change one weight at a time** and compare curves.

The velocity task's reward functions are in `src/mjlab/tasks/velocity/mdp/rewards.py` inside your mjlab clone.

## 8. Terminations and time-outs

- **Terminated:** the robot failed (fell). The future return really is zero.
- **Truncated / time-out:** the clock ran out while the robot was fine. The future was *not* zero, so the algorithm should
  estimate it with the critic instead of pretending the robot died.

mjlab's RSL-RL wrapper passes the time-out information along so truncated episodes are handled correctly. You do not need
to do anything, but it explains why the code carries two kinds of "done".

## 9. Exploration and robustness

- **Exploration:** early on the action spread is large and the robot flails; as it finds what works the spread shrinks.
  An **entropy bonus** (0.01) discourages the spread from collapsing too early.
- **Observation noise** during training teaches the policy not to rely on perfectly clean sensors.
- **Domain randomization:** physical properties (friction, masses) and random pushes vary between robots, so the policy
  copes with a range of conditions. mjlab has *Events* and *Domain Randomization* documentation pages.
- **Asymmetric actor-critic:** the critic may use simulator-only information; the actor sees only what the real robot can
  measure, so it can be deployed.
- **Evaluation is clean:** the play configuration disables randomization and the time limit, so in the viewer the robot
  only resets when it actually falls.

These tools shrink the **sim-to-real gap** but do not remove it, which is why [05](05-sim-to-sim.md) and
[06](06-sim-to-real.md) exist.

---

# PPO in detail

## 10. Where PPO fits

| Family | Idea | Examples |
|---|---|---|
| Value-based | Learn how good each action is, pick the best (suits few discrete actions) | DQN |
| Policy gradient | Adjust action probabilities directly toward higher reward | REINFORCE |
| Actor-critic | Policy gradient plus a learned value function that reduces noise | **PPO**, A2C, SAC, TD3 |

PPO is an **on-policy actor-critic** method. *On-policy* means it learns only from data produced by the policy as it is
right now; after each update the data is discarded. Off-policy methods (SAC, TD3) reuse old data, which saves samples but is
more delicate to tune. For legged and humanoid robots on GPU simulators PPO is the usual choice, commonly because it is
simple and stable and because massively parallel simulation makes samples cheap *(general practice, not an mjlab-specific
claim)*.

## 11. One iteration

```mermaid
flowchart LR
    R["1. Rollout<br/>run the policy in N envs for T steps"] --> A["2. Advantages<br/>was each action better or worse than expected? (GAE)"]
    A --> U["3. Update<br/>5 epochs x 4 mini-batches, clipped PPO loss"]
    U --> L["4. Log and save<br/>discard data, checkpoint every 50 iterations"]
    L --> R
```

1. **Rollout.** All N environments run the current actor for T steps (`num_steps_per_env` = 24). That gives
   N x T samples, each storing observation, action, action probability, reward, done flag and the critic's value.
2. **Advantages.** From rewards and values, compute how much better or worse each action turned out than expected (next
   section), and the target the critic should have predicted.
3. **Update.** Shuffle the batch, split it into 4 mini-batches, sweep over it for 5 epochs. Each mini-batch is one gradient
   step on actor and critic: 5 x 4 = 20 gradient steps per iteration.
4. **Log and save.** The batch is discarded, metrics are written, and every `save_interval` = 50 iterations a checkpoint
   is saved.

## 12. Advantages and GAE

The one-step surprise, the **TD error**:

$$\delta_t = r_t + \gamma\, V(s_{t+1}) - V(s_t)$$

A single step is a noisy judge, so **Generalized Advantage Estimation (GAE)** blends many future TD errors:

$$A_t = \delta_t + (\gamma\lambda)\,\delta_{t+1} + (\gamma\lambda)^2\,\delta_{t+2} + \dots$$

with $\gamma = 0.99$ and $\lambda = 0.95$ (`lam` in the config). At $\lambda = 0$ the estimate uses only the next step: low
noise but heavy reliance on the critic's possibly wrong values. At $\lambda = 1$ it uses the full observed future:
unbiased but very noisy. 0.95 is a common middle. The critic's target is $A_t + V(s_t)$. Advantages are typically normalized
within each mini-batch *(standard in RSL-RL PPO; mjlab's copy not inspected)*.

## 13. The clipped objective

A plain policy-gradient step can change the policy too much, and one bad big step can wreck hours of progress. PPO measures
how much the new policy changed the probability of each action taken:

$$r_t(\theta) = \frac{\pi_{\text{new}}(a_t \mid s_t)}{\pi_{\text{old}}(a_t \mid s_t)}, \qquad
L_{\text{clip}} = \mathbb{E}\Big[\min\big(r_t A_t,\ \operatorname{clip}(r_t,\,1-\epsilon,\,1+\epsilon)\,A_t\big)\Big]$$

with $\epsilon = 0.2$ (`clip_param`). The ratio is 1 when nothing changed. What clipping does:

| Advantage | Ratio $r$ | Effect |
|---|---|---|
| Positive (good action) | below 1.2 | Gradient active: make this action more likely |
| Positive (good action) | above 1.2 | Gradient is zero: already boosted enough |
| Negative (bad action) | above 0.8 | Gradient active: make this action less likely |
| Negative (bad action) | below 0.8 | Gradient is zero: already suppressed enough |

This is why PPO can safely reuse one batch for 5 epochs: once an action's probability has moved far enough, its gradient
switches off, keeping the new policy close to the old one.

## 14. The full loss

$$\text{Loss} = -L_{\text{clip}} + c_v\, L_{\text{value}} - c_e\, \text{Entropy}, \qquad c_v = 1.0,\ c_e = 0.01$$

- $L_{\text{clip}}$ (negated, since optimizers minimize) trains the actor.
- $L_{\text{value}}$ trains the critic to predict returns. mjlab sets `use_clipped_value_loss=True`, limiting the critic's
  change per update in the same spirit.
- **Entropy** measures randomness; subtracting it rewards some randomness and keeps exploration alive.

Gradients are also clipped to a maximum norm of 1.0 (`max_grad_norm`) so one freak batch cannot throw the weights far off.

## 15. The adaptive learning rate

The learning rate starts at 1e-3 and, because `schedule="adaptive"`, changes during training. After each update the code
measures the **KL divergence**: how far the new policy's behavior moved from the old. The target is `desired_kl` = 0.01.
If the policy moved much more than the target the rate is lowered; much less, raised *(exact factors are in the RSL-RL
source; not verified)*. The learning rate in the log is *supposed* to wander. One that collapses to a tiny value and stays
there suggests the policy keeps jumping too far per update.

## 16. Every setting in the G1 velocity config

| Setting | Value | Controls | If you change it (general guidance) |
|---|---|---|---|
| `num_steps_per_env` | 24 | Steps per environment per rollout (T) | Larger: more data per iteration, slower iterations |
| `num_learning_epochs` | 5 | Passes over each batch | More: squeezes more from a batch, risks over-fitting it |
| `num_mini_batches` | 4 | Mini-batches per epoch | More: smaller, noisier steps |
| `clip_param` | 0.2 | PPO clip window | Smaller: more conservative. Larger: faster, less stable |
| `gamma` | 0.99 | Discount factor | Lower: short-sighted. Higher: far-sighted |
| `lam` | 0.95 | GAE parameter | Lower: less noise, more critic bias |
| `learning_rate` | 1e-3 (adaptive) | Starting step size (the docs' CLI example uses 3e-4) | Lower if training is unstable |
| `desired_kl` | 0.01 | Target KL for the schedule | Lower: smaller, safer policy changes |
| `entropy_coef` | 0.01 | Exploration bonus weight | Higher: more exploration, slower to settle |
| `value_loss_coef` | 1.0 | Critic loss weight | Rarely changed |
| `max_grad_norm` | 1.0 | Gradient clipping | Rarely changed |
| network | (512, 256, 128), ELU | Actor and critic size | Changing it makes old checkpoints unloadable |
| `save_interval` | 50 | Iterations between checkpoints | Lower: more files, less lost progress |
| `max_iterations` | 30,000 in the docs' example | Length of a run | The docs' resume section mentions a default of 300, so **always set it explicitly** |

## 17. What one iteration costs

With 2048 environments and T = 24:

```text
samples per iteration  = 2048 x 24             = 49,152
mini-batch size        = 49,152 / 4            = 12,288
gradient steps / iter  = 5 epochs x 4 batches  = 20
5,000 iterations       = 49,152 x 5,000        = 245,760,000 samples
30,000 iterations      = 49,152 x 30,000       = 1,474,560,000 samples
```

With 4096 environments an iteration has 98,304 samples: smoother learning signal per iteration, slower iterations.

| Term | Exactly what it means |
|---|---|
| Step | One simulator tick in one environment |
| Rollout | T steps from every environment: the data for one update |
| Iteration | One rollout plus one update. The counter in the log |
| Epoch | One sweep over the current batch inside the update |
| Episode | One robot attempt. Not the same as an iteration: episodes cross iteration boundaries and many robots fall within one iteration |
| Checkpoint | A saved snapshot of the networks (`model_N.pt`) |

**Resume** loads the newest checkpoint and keeps training, like a game save: you return to the last save, not to the
instant you quit (up to 50 iterations can be lost).

## 18. Reading the training log

Names vary between versions; look for the closest match. W&B plots the same values.

| Metric | Healthy | Worrying |
|---|---|---|
| Mean reward | Trends upward over many iterations, with noise | Flat for a long time, or a sudden collapse |
| Mean episode length | Grows toward the time limit as the robot stops falling | Stays very short |
| Value (critic) loss | Noisy but bounded | Growing without limit |
| Surrogate (policy) loss | Hovers near zero. **Not** a progress indicator | Treating it as one |
| Action noise std | Gradually decreases | Still high after very long training, or collapsing in the first iterations |
| Learning rate | Wanders as the schedule reacts | Falls to a tiny value and stays |
| Per-term reward breakdown | Tracking terms rise, penalties shrink | A penalty growing while tracking stalls shows the struggle |

Trust the *trend* of mean reward and mean episode length over hundreds of iterations, not single noisy values.
