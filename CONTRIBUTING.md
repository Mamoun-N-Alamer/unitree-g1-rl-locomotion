# Contributing

This is a learning and research project, and improvements are welcome: fixes, clearer explanations, new experiments.

- **Scripts:** keep them small. Run `bash tests/test_scripts.sh` (no GPU needed) and
  `shellcheck -x -P SCRIPTDIR scripts/*.sh tests/test_scripts.sh` before opening a pull request.
- **Docs:** mark anything you could not check as **(unverified)**, and anything that is your own rule of thumb as
  **(my suggestion)**. mjlab changes quickly, so link to the official docs instead of copying them.
- **Experiments:** change one thing per run, record it with `./scripts/snapshot_run.sh NAME`, and fill in `notes.md`.
- **Never commit** API keys (W&B, etc.), `logs/`, or large files.
