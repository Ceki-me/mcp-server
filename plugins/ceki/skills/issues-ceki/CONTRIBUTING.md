# Contributing to Issues Ceki

Thanks for considering a contribution. This skill is a thin client over the `ceki` CLI's contract subcommands — task/event behavior lives in the CLI ([`@ceki/sdk`](https://github.com/Ceki-me/js-sdk)) and on the backend.

## What this repo contains

- `SKILL.md` — instructions for AI agents using this skill (the primary user-facing artifact)
- `manifest.json` — ClawHub metadata
- `scripts/install.sh` — CLI install + `~/.ceki/config` writer
- `README.md`, `LICENSE`, `CHANGELOG.md` — repo hygiene
- `clawhub-listing.md` — submission copy for the ClawHub registry

## What this repo does NOT contain

- The contract/event backend (closed source, runs on api.ceki.me)
- The `@ceki/sdk` / `ceki-sdk` CLI ([separate repo](https://github.com/Ceki-me/js-sdk))

## How to contribute

### Reports

- Bug in the skill instructions (wrong CLI flags, outdated examples, typos) → open an issue
- Doc that describes CLI behavior that doesn't match the installed `ceki` version → open an issue with the CLI version + observed vs documented behavior

### PRs

- Doc fixes, typo corrections, clarity improvements → welcome
- New `SKILL.md` sections (workflow examples, role playbooks) → welcome
- Structural changes to the lifecycle/role model → please open a discussion first to align on scope

### Things we won't merge

- PRs that hardcode credentials, token paths, or a specific contract ID
- PRs that change the documented task lifecycle without a matching backend/CLI change
- PRs that remove the `#4288` / `#4324` tracking notes before those tasks are resolved

## License

By contributing, you agree your work is MIT-licensed (see `LICENSE`).

## Code of conduct

Be respectful. See `CODE_OF_CONDUCT.md`.
