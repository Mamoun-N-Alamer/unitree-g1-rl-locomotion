# Glossary

| Term | Meaning |
|---|---|
| Action | What the policy outputs each step; here, target joint positions |
| Actor | The policy network that chooses actions. The only part deployed on the robot |
| Advantage | How much better an action was than average for that situation |
| Checkpoint | A saved snapshot of the networks (`model_N.pt`) |
| Critic | The network that estimates the value of a situation. Used only in training |
| Discount factor ($\gamma$) | How much future rewards count compared with immediate ones (0.99) |
| Domain randomization | Varying physical properties between simulated robots so the policy copes with a range of conditions |
| DDS | The middleware Unitree robots use for communication (topics such as `rt/lowcmd` and `rt/lowstate`) |
| Entropy | A measure of how random the policy is; a small bonus keeps exploration alive |
| Environment | The simulated world: robot, floor and physics |
| Episode | One attempt from reset until a fall or time-out |
| Epoch | One sweep over the current batch during an update |
| GAE | Generalized Advantage Estimation: how advantages are computed from rewards and values |
| Iteration | One rollout plus one update: one pass around the PPO loop |
| KL divergence | How far the new policy's behavior moved from the old one; steers the adaptive learning rate |
| Mini-batch | A slice of the batch used for one gradient step |
| ONNX | A portable file format for neural networks; what the deploy controller loads |
| Observation | What the agent senses at one step |
| On-policy | Learning only from data produced by the current policy |
| Policy | The rule mapping observations to actions |
| PPO | Proximal Policy Optimization: an on-policy actor-critic algorithm that limits each update by clipping |
| Return | The discounted sum of future rewards |
| Reward | The score returned after each step |
| Rollout | The batch of steps collected from all environments before an update |
| Sim-to-real gap | The difference between simulation and the real robot |
| Sim-to-sim | Testing a policy in a second simulator before hardware |
| Step | One simulator tick in one environment |
| Termination / truncation | An episode ending in failure vs ending only because time ran out |
| Value | The return the agent expects from a situation |
