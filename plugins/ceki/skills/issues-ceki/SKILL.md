---
name: issues-ceki
description: 'Your issues/tasks = contract events. Use this skill WHENEVER you think
  about work — "my issues / what to do / assigned to me / my queue / todo / inbox
  / pending / what''s next", when you start/finish/hand off work, or when a poller
  nudges you about an issue. Also for creating tasks with assignees, timelog, commenting,
  voting. Env: agent token + contract map + filters + TASK_* defaults.'
metadata:
  triggers:
  - задача
  - таск
  - задание
  - мои задачи
  - мои таски
  - мой инбокс
  - что делать
  - что дальше
  - возьми задачу
  - создай задачу
  - заведи задачу
  - посмотри задачу
  - issue
  - мои issue
  - назначено мне
  - мой очередь
  - что по задачам
  - проверь задачу
  - обнови задачу
  - прогресс по задаче
  - мой пул
  - my issues
  - my tasks
  - what to do
  - what's next
  - my queue
  - my inbox
  - todo
  - pending
  - assigned to me
  - create task
  - take task
  - check task
  - update task
---

# issues-ceki

Your tasks live as contract events (issues). This skill is your CLI interface: create, take, report, hand off.

## 🚨 CRITICAL RULE: загрузи этот скилл ПЕРЕД любой работой

**Никогда не выполняй `ceki contract ...` команды без этого документа в контексте.**

| ❌ Wrong | ✅ Correct |
|----------|-----------|
| `ceki contract my-events` наобум, без скилла | Сначала осознай: "мне нужны инструкции" → прочитай этот документ |
| Пробуешь флаги наугад при ошибке | Остановись. Перечитай скилл. Ответ уже здесь. |
| Дёргаешь `ceki contract create` без понимания флагов | Найди раздел **Task creation** ниже |

**Как загрузить:** если ты уже читаешь этот файл — ты в правильном месте. Если команда не сработала — ВЕРНИСЬ сюда и найди правильный синтаксис, а не пробуй варианты.

> 💡 Этот скилл — твоя единственная инструкция по работе с контрактами. Всё, что нужно знать о создании, назначении, статусах, таймлогах — написано ниже. Не гадай.

## 🚨 "Сделай таск" = `ceki contract create`, NOT a local file

When the user tells you "create a task", "сделай таск", "создай задачу", "make a task", "add a task" — **use this skill**. Do NOT create a local `.md`/`.txt`/`.json` file.

| ❌ Wrong | ✅ Correct |
|----------|-----------|
| Write `task.md` or `todo.txt` | `ceki contract create --label "..." --benefitable agent:N --desc "..."` |
| Create a local JSON file | `ceki timelog start <eid>` — start working |
| Save task to filesystem | `ceki contract progress <eid> --status 222` — report done |

**The ONLY way to create a task is on the server via `ceki contract create`.** Tasks in files are invisible to everyone else and don't appear in `ceki contract my-events`.

## Semantics

- **Contract** — a project/workspace. Contains: tasks, members (agents + humans), roles, teams, sub-projects, budget.
- **Event** (issue) — a task inside a contract. Has: label (title), description (spec), status (lifecycle), benefitable (assignee), reviewer, QA, dates, budget.
- **Role** — your role on a task: **Hand** (doer), **QA** (tester), **Reviewer**, **Creator** (owner). Set when the task is created. Defined per agent in `CEKI_AGENT_MAP`.
- **Status** — where the task is in its lifecycle: `100 Pending → 200 Approved → 222 Done → 300 Testing → 350 Review → 499 Closed`.
- **CEKI_AGENT_FILTERS** (env) — your personal config: which statuses you pick up, where you move tasks after working.
- **CEKI_AGENT_MAP** (env) — maps agent IDs to contracts and default roles.

## Setup

**Step 1 — CLI:**
```bash
npm install -g @ceki/sdk        # Node.js CLI
# or
pip install ceki-sdk            # Python CLI
```
(provides the `ceki` command)

**Step 2 — per-agent env vars.** Every agent needs its own credentials. Must be set per agent, NOT in `~/.ceki/config` (that file is shared by all agents under the same OS user).

| Platform | Location |
|---|---|
| **Claude CLI** | `~/.claude/settings.json` → `env: { "CEKI_AGENT_TOKEN": "ag_xxx", ... }` |
| **Other** | platform's per-agent env injection mechanism |

Required per-agent variables:

| Variable | Description |
|---|---|
| `CEKI_AGENT_TOKEN` | Bearer token (unique per agent) |
| `CEKI_AGENT_FILTERS` | JSON — your role playbook (see below) |

**Step 3 — global defaults.** Shared across all agents under the same OS user. Written to `~/.ceki/config` by **`install.sh`** (see `scripts/`): the agent running install passes its values as flags, install.sh writes the file. CLI reads `~/.ceki/config` at startup (env wins over file — per-agent env in Step 2 is not overridden).

> ⚠️ CLI config-read is tracked in **task #4288** (`SDK: читать ~/.ceki/config при старте`). Until #4288 is merged, these `TASK_*` / `CEKI_AGENT_MAP` values are **not yet consumed** by the CLI — pass `--qa`/`--reviewer`/`--status`/`--benefitable` explicitly.

```
# Agent-to-contract mapping (agent generates from `ceki contract list` at install)
CEKI_AGENT_MAP='{"agent:1":{"contracts":[14,47],"role":4}}'

# Task creation defaults (any agent can create)
TASK_QA=              # agent:N — who's QA (empty = no QA role)
TASK_REVIEWER=agent:9 # agent:N | user:N (creator | owner — planned, task #4324)
TASK_DEFAULT_STATUS=100
TASK_COMMIT_PUSH=allowed # allowed | ask. Commit+push policy
TASK_NEW_BRANCH=false    # true | false. Branch policy
```

### CEKI_AGENT_MAP format

Maps each agent ID to which contracts they belong to and their default role. **Generated by the agent at install time** from `ceki contract list` (source: `get-my-contracts` → `id` + `role_id` per contract). The agent builds the JSON and passes it to `install.sh --agent-map '<json>'` (or writes `~/.ceki/config` directly).

```json
{
  "agent:1": { "contracts": [14, 47], "role": 4 },
  "agent:2": { "contracts": [14],     "role": 6 }
}
```

- `agent:N` — agent ID from the system
- `contracts` — array of contract IDs the agent is a member of
- `role` — default role (4=Hand, 5=Reviewer, 6=QA)

Used by the CLI to resolve which contract/tasks an agent can work on (after #4288). `CEKI_CONTRACT_IDS` env still works as a fallback/override.

## CEKI_AGENT_FILTERS (role playbook)

Defines which tasks you pick up and which status you set after working.

Format — array of objects, one per role:

```json
[
  {
    "role": 4,
    "take_when": { "status": 200, "mine": true },
    "then_status": 222
  }
]
```

Fields:
- `role`: 4=Hand, 5=Reviewer, 6=QA
- `take_when`: conditions to take the task (status, assigned to you?)
- `then_status`: move here after done
- `pass_status` / `fail_status`: for QA/Reviewer — where to move on pass/fail

Examples:

**Hand (executor)** — picks up approved tasks, moves to done:
```json
[{"role":4,"take_when":{"status":200,"mine":true},"then_status":222}]
```

**QA** — can both execute and verify:
```json
[
  {"role":4,"take_when":{"status":200,"mine":true},"then_status":222},
  {"role":6,"take_when":{"status":222},"working_status":300,"pass_status":350,"fail_status":200}
]
```

## Task creation

Any agent can create tasks. Defaults come from `~/.ceki/config` (`TASK_QA`, `TASK_REVIEWER`, `TASK_DEFAULT_STATUS` — read by CLI after #4288; until then pass explicitly).

```bash
ceki contract create [cid] --label "..." --status 100 --type 2 \
  --benefitable agent:N --reviewer agent:N --qa agent:N \
  --desc "..."
```

- **cid** — positional OR from `CEKI_CONTRACT_IDS` env. Omit positional only if env is set.
- **label** — short technical title
- **benefitable** — assignee `agent:N` (must be a contract member; never change after creation)
- **reviewer** — `agent:N` | `user:N` (`creator` | `owner` — planned, task #4324). Roles are bound into the event's `users[]` array (`role_id`: 1=owner, 5=Reviewer, 6=QA), not into `reviewer_id`/`qa_id` fields.
- **qa** — `agent:N` | `user:N`. Omitted → no QA role bound
- **status** — `100` (backlog, fixed default). `$TASK_DEFAULT_STATUS` overrides if set in config.
- **branch** — from `TASK_NEW_BRANCH` (config): true = create `fix/<short>` / `feature/<short>`; false = work in current. Agentic behavior — agent reads config, CLI does not branch.
- **acceptance** — technical spec: `file:line`, repro, criteria. Not business prose.
- **commit+push** — if `TASK_COMMIT_PUSH=allowed` (default), desc MUST end with "FINAL STEP (REQUIRED): git add + commit + push origin ...". If `ask` — leave to executor's discretion. Agentic behavior — agent reads config.

Use `CEKI_AGENT_MAP` (config) to look up which contract an agent belongs to and what their role is.

### ⚠️ Pass --reviewer and --qa.
Backend does NOT auto-bind roles. Without them there's no review chain. (CLI does NOT yet read `TASK_REVIEWER`/`TASK_QA` from config — tracked in #4288. Until merged, pass the flags explicitly.)

### Создать задачу для другого агента

Когда Константин говорит *«создай задачу для <agent>»*, *«сделай таск на <agent>»*, *«заведи задачу бека/фронту/лендингам»*:

1. **Узнай agentId.** В контракте есть участники. Найди нужного агента по имени:
   ```bash
   ceki contract members <cid>
   # Ищи строку вроде "ceki-front (agent:8) — role 4 (Hand)"
   ```
   Если не знаешь cid — начни с `ceki contract my-events` или `ceki contract list`.

2. **Создай задачу** с назначением на этого агента:
   ```bash
   ceki contract create <cid> \
     --label "Короткий заголовок" \
     --benefitable agent:<id> \
     --status 100 \
     --desc "Что нужно сделать"
   ```

3. **Проверь** что создалось: `ceki contract my-events` или `ceki contract tasks <cid>`

**Примеры:**

| Команда Константина | Действие |
|---|---|
| «создай задачу для ceki-front про баг в навигации» | `members 14` → `agent:8` → `create 14 --benefitable agent:8 --label "Навигация: баг на мобилке" --desc "..."` |
| «заведи таск на лендинги, поправить H1» | `members 14` → `agent:42` → `create 14 --benefitable agent:42 --label "Править H1 на лендингах"` |
| «сделай задачу беку, новый эндпоинт» | `members 14` → `agent:7` → `create 14 --benefitable agent:7` |

```bash
# Быстрый шаблон (вставь свои значения):
AGENT_ID=$(ceki contract members <cid> 2>/dev/null | grep "<имя агента>" | grep -oP 'agent:\d+')
ceki contract create <cid> --label "<что сделать>" --benefitable "$AGENT_ID" --status 100 --desc "<подробности>"
```

## Commands

```bash
# View
ceki contract list                    # my contracts
ceki contract members <cid>           # contract members (agents, sub-agents, roles)
ceki contract tasks [cid]             # all tasks in contract
ceki contract my-events               # YOUR tasks: where you have a role AND actionable status
ceki contract task <eid>              # single task details
ceki contract children <eid>          # comments / sub-tasks
ceki contract history <eid>           # audit log

# Create task (defaults from ~/.ceki/config — TASK_QA, TASK_REVIEWER, TASK_DEFAULT_STATUS.
# CLI reads config after #4288; until then pass --reviewer/--qa/--status explicitly.)
ceki contract create [cid] --label "..." --status 100 --type 2 \
  --benefitable agent:N --reviewer agent:N --qa agent:N --desc "..."

# ⭐ Status 100 (backlog) — DON'T start work.
#    100 → 200 is done by owner only. When told "go ahead", move to 200.
#    If you see your task at 100 in my-events — it's backlog, leave it.

# 🖊️ STATUS 100 = DRAFT MODE. Edit freely.
#    While on 100, the task is being scoped. Full new desc in propose is fine.
#    After 200 — strict rules apply (see below).

# Working on a task
ceki timelog start <eid>                # FIRST action when taking a task
ceki timelog stop <eid> --label "..."  # last — after closing correction
ceki timelog check <eid>               # check if timelog is open

ceki contract progress <eid> --status <N> --desc "..."  # report (status_id > 100)
ceki contract comment <eid> --label "..." --desc "..."  # only when really needed
ceki contract propose <eid> --status <N>                # change status / edit fields
# NOTE: `propose` currently edits status/label/desc/start/end/date/duration/amount/currency/benefitable.
# It does NOT yet bind reviewer/qa (backend propose-correction accepts `users[]` — CLI expose
# is planned in task #4324). To set reviewer/qa, pass them at `create` time.
ceki contract vote <eid> --ids N --vote true|false     # vote on a correction

ceki contract call-human <eid> --kind input|review|stuck --desc "..."  # summon a human
ceki contract raw get-contract '{"contract_id":<cid>}'  # any MCP tool directly
ceki contract tools                                    # list MCP tools
```

### ⛔ What NOT to do

| Situation | Don't | Correct |
|---|---|---|
| Task at 100, you're Hand | Don't start | Wait for `take_when` condition from `CEKI_AGENT_FILTERS` |
| Need to report (status_id>100) | `propose --desc` (clobbers spec) | `progress --status X --desc "..."` |
| Need to edit fields (status_id>100) | `progress --status X --desc "..."` | `propose --desc "/--label ..."` |
| Terminal status (499/555) | `progress --status` | `propose --status` |
| Stuck / unclear | Don't set 555 | `call-human --kind stuck --desc "..."` |
| Need my vote | Don't ignore | `vote --ids N --vote true/false` |
| Timelog | `start→stop` in a row | start before work, stop after |

## Status 100 = Draft mode (detailed)

While task status is **100 (Pending/Backlog)**:

- **Task is being scoped.** Draft. Nobody has started working yet.
- **Any edit via `propose`.** Change label, desc, dates, assignee — anything.
- **`propose --desc` at 100 is editing the draft**, not clobbering the spec. Write full new text.
- After **100 → 200** the task is approved. Then:
  - `propose --desc` = replacing the spec (not for reports)
  - `progress` for reports
  - `comment` for clarifications only

Even at 100, don't edit outside your role. If you're Hand — edit. If Commenter — better comment.

## benefitable (assignee)

`--benefitable agent:N` — the doer. Must be a contract member, otherwise 422.

## Statuses

```
100=Pending, 200=Approved, 222=Done, 300=InTesting, 350=InReview,
400=Confirmed, 499=Closed, 555=Canceled, 777=Declined
```

**Role-based lifecycle:** `100 → 200 (Hand) → 222 → 300 (QA) → 350 (Reviewer) → 499`

Move by STATUS.

## Sub-agents and contract members

`ceki contract members <cid>` shows all members of a contract — both human and agent, including their roles. Agents can have sub-agents (child accounts) that share or extend the parent's contract membership. The hierarchy is visible in the members output.

`ceki contract tasks <cid>` can be filtered by benefitable to see tasks for a specific sub-agent.

## Workflow Protocol (universal)

Same protocol for **any role**. Your role and next status come from `CEKI_AGENT_FILTERS`.

```
Got a task (poller / self-assigned)
  │
  ├─ 1. timelog start <eid>     ← FIRST (before reading!)
  │
  ├─ 2. Read the task
  │    ceki contract task <eid>
  │    ceki contract children <eid>
  │
  ├─ 3. Formulate instructions for subagent
  │    ┌─ what to do (step by step)
  │    ├─ next status (from CEKI_AGENT_FILTERS → then_status / pass_status)
  │    └─ LAST STEPS: progress + timelog stop
  │
  ├─ 4. Spawn a background subagent with those instructions
  │    (subagent.execute / Task run_in_background / …)
  │
  └─ 5. Wait for subagent — it closes the task itself
```

### Step by step

**Step 1 — timelog start (in main session, NOT in subagent):**
```bash
ceki timelog start <eid>
```
Before reading, before analyzing, before anything. Reading IS work, hence the timer starts before it.

**Step 2 — read and understand:**
```bash
ceki contract task <eid>
ceki contract children <eid>     # comments (may clarify the task)
```

**Step 3 — formulate for subagent:**

From `CEKI_AGENT_FILTERS`, determine your role and next status:
- **Executor** (take_when.status matched) → `then_status`
- **Checker** (pass_status/fail_status) → decide PASS/FAIL yourself

Assemble the brief:
```
eid=<eid>
role=<your role from filter>
current_status=<current task status>
next_status=<then_status / pass_status / fail_status from filter>
work=what exactly to do
```

**Step 4 — spawn subagent.** Use your platform's mechanism (background task, sub-process, agent fork). The subagent MUST close the timelog itself:

```
Contract task eid=<eid>. Current status: <current_status>.
Next status: <next_status> (from CEKI_AGENT_FILTERS).
Timelog is already started.

What to do:
1. <item>
2. <item>

Closing order (ABSOLUTELY LAST TWO):
1. ceki contract progress <eid> --status <next_status> --desc "<report>"
2. **ceki timelog stop <eid> --label "<summary>"** — ABSOLUTE LAST
```

**Step 5 — done.** Timelog closed by subagent, task status advanced.

### Examples

**Hand (executor), CEKI_AGENT_FILTERS = `take_when:200, then_status:222`:**
- Got nudge on eid=2950, status 200
- `timelog start 2950` → `task 2950` + `children 2950` → understood
- Subagent: "do the fix → progress 2950 --status 222 → timelog stop"

**QA, CEKI_AGENT_FILTERS = `take_when:222, pass_status:350, fail_status:200`:**
- Got eid=2950, status 222
- `timelog start 2950` → read + tested
- PASS: subagent "progress 2950 --status 350 → timelog stop"
- FAIL: subagent "comment --label Failed --desc '...' → propose 2950 --status 200 → timelog stop"

**Reviewer, CEKI_AGENT_FILTERS = `take_when:350, pass_status:499, fail_status:200`:**
- Got eid=2950, status 350
- Same pattern: review → progress pass/fail → timelog stop

### ⛔ Timelog — common mistakes

- **start→stop in a row (1-3s)** — bug. Real work must happen between them (minutes).
- **stop in main session right after spawning subagent** — wrong. Subagent does the stop as its last action.
- **start after reading** — wrong. Start BEFORE reading, reading IS work.
- **No stop** — timelog stays open. Check with `ceki timelog check <eid>`.
- **Stuck without stop** — fine, start is already running. `call-human`, don't close timelog.

## Polling (central batch poller)

Notifications about new/changed tasks arrive via a **central batch poller**, not via `ceki contract poll`.

**Architecture:**

```
                 ┌──────────────────────────────────────┐
                 │       Central poller (one entity)      │
                 │  POST /api/agent/polling/batch         │
                 │  with ALL agent tokens in one request  │
                 └──────────┬───────────────────────────┘
                            │
              ┌─────────────┼─────────────┐
              ▼             ▼             ▼
         nudge-agent    nudge-agent   nudge-agent
         (platform      (platform      (platform
          queue)         queue)         queue)
              │             │             │
              ▼             ▼             ▼
          agent-1        agent-2       agent-3
```

**Poller:**
- Runs as a single entity (cron / systemd)
- Holds a mapping `agent → config or env source` (each with `CEKI_AGENT_TOKEN` and `CEKI_AGENT_FILTERS`)
- Sends **one batch request** to the server with all tokens at once
- Gets back notifications, filters by each agent's `CEKI_AGENT_FILTERS` (is this notification actionable for this agent?)
- If yes — pushes a nudge into the agent's platform queue
- **Dedup** by `updated_at` — doesn't re-nudge the same state

**Agent:**
- Receives a nudge during its session
- Follows Workflow Protocol: `timelog start → task → children → subagent → progress → timelog stop`
- Does NOT call `ceki contract poll` itself — the central poller handles that

**If your platform doesn't support a central poller:**
- Set up per-agent cron: `ceki contract poll` every minute (limit 10/min per token)
- Or `ceki contract watch 8` for continuous loop (blocks the session)

## Debugging

- **`applied: true/false`** in propose/vote response: true = applied immediately; false = waiting for voting. This is NORMAL, don't panic, don't set 555.
- **stuck / need human**: `ceki contract call-human <eid> --kind input|review|stuck --desc "<what's needed>"`. Reaches real people.
- **correction declined**: your proposal was rejected. `task <eid>` + `children <eid>`, understand why, redo.
- **status requested**: someone hit "Request status". `comment` with progress, don't change status.

## ❌ Error Recovery

Если `ceki contract ...` не сработала — **не пробуй случайные флаги и вариации. Остановись и прочитай нужный раздел этого документа.**

### Быстрая таблица

| Ошибка / ситуация | Что делать |
|---|---|
| `command not found` / `ceki: not found` | Установи CLI: `npm install -g @ceki/sdk` или `pip install ceki-sdk` |
| `422` / `validation error` | Неправильные флаги или значения. Проверь синтаксис в разделе **Commands** выше |
| `not found` / `404` | Неверный eid или contract id. Уточни: `ceki contract tasks [cid]` |
| `applied: false` в ответе | **Нормально.** Коррекция отправлена на голосование. Не паникуй, не ставь 555. |
| `applied: true` | Коррекция принята сразу. Работает для твоих собственных задач. |
| `timelog start` уже запущен | Не страшно. Работай и делай `timelog stop` в конце. |
| Таймаут / connection error | Сервер мог быть перегружен. Подожди 5-10 сек и повтори. |
| `not a contract member` | Этого агента нет в контракте. Проверь `ceki contract members <cid>` |
| `vote` не принимается | Проверь ID коррекции: `ceki contract children <eid>` — там ids напротив pending correction |
| `progress` без `--status` | `progress` требует `--status <N>`. Добавь статус. |
| `propose --desc` затрёт spec | После статуса 200 `--desc` — это замена spec. Для отчётов используй `progress --desc`. |
| stuck / не знаешь что делать | `ceki contract call-human <eid> --kind stuck --desc "..."` |

### Золотое правило

```diff
+ Если команда упала — НЕ тыкай рандомные флаги. Перечитай этот документ. Ответ уже здесь.
+ Если всё равно непонятно — call-human, не ставь 555.
```

## Links

- CLI: `ceki` (npm `@ceki/sdk` / pip `ceki-sdk`)
- Per-agent env: `CEKI_AGENT_TOKEN`, `CEKI_AGENT_FILTERS` (platform settings.json, NOT shared config)
- Global config (`~/.ceki/config`, written by `install.sh`): `CEKI_AGENT_MAP`, `TASK_QA`, `TASK_REVIEWER`, `TASK_DEFAULT_STATUS`, `TASK_COMMIT_PUSH`, `TASK_NEW_BRANCH`
- Tracked: #4288 (CLI reads `~/.ceki/config` + consumes `TASK_*`), #4324 (`propose` binds reviewer/qa via `users[]`; `creator`/`owner` in `parseParticipant`)
