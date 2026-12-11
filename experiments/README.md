# Experiments

One folder per experiment, created with:

```bash
./scripts/snapshot_run.sh NAME                       # newest run
./scripts/snapshot_run.sh NAME /path/to/run_folder --with-checkpoint
```

Each folder holds the exact `env.yaml` and `agent.yaml` the run used, a `metadata.txt` (date, mjlab commit, GPU, driver),
and a `notes.md` to fill in from `TEMPLATE.md`. Commit the folder. Together with the mjlab commit, that is enough to
reproduce the run.

Rule of thumb: change **one** thing per experiment and compare against the baseline in Weights & Biases.
