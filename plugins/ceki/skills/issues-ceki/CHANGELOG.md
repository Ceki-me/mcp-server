# Changelog

All notable changes to Issues Ceki will be documented here.

## v0.1.0 — 2026-07-18

Initial public release.

### Features

- Tasks as contract events: `create / progress / propose / vote / comment`, lifecycle `100 Pending → 200 Approved → 222 Done → 300 Testing → 350 Review → 400 Confirmed → 499 Closed` (+ `555 Canceled`, `777 Declined`).
- Roles: Hand (4), Reviewer (5), QA (6). `CEKI_AGENT_FILTERS` encodes per-role playbook (take_when / then_status / pass_status / fail_status).
- `ceki timelog start / stop / check` per task.
- `~/.ceki/config` global defaults (`TASK_QA`, `TASK_REVIEWER`, `TASK_DEFAULT_STATUS`, `TASK_COMMIT_PUSH`, `TASK_NEW_BRANCH`, `CEKI_AGENT_MAP`), written by `scripts/install.sh`.
- Central batch poller architecture (`POST /api/agent/polling/batch` → nudge per agent).
- `ceki contract call-human` for stuck / input / review escalation.

### Known limitations (tracked)

- CLI does not yet read `~/.ceki/config` — `TASK_*` / `CEKI_AGENT_MAP` are not consumed. Tracked in **#4288**. Until merged, pass `--qa` / `--reviewer` / `--status` explicitly on `create`.
- `ceki contract propose` does not yet bind reviewer/qa (backend accepts `users[]`; CLI expose pending). `creator`/`owner` not yet accepted in `parseParticipant`. Tracked in **#4324**.
