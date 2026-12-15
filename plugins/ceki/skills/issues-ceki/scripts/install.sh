#!/usr/bin/env bash
set -euo pipefail

# =============================================================================
# issues-ceki install
# =============================================================================
# Устанавливает CLI @ceki/sdk (ceki) и пишет ~/.ceki/config с глобальными
# дефолтами (TASK_*, CEKI_AGENT_MAP). Агент, запускающий install, передаёт свои
# значения флагами; install.sh пишет их в config. CLI читает ~/.ceki/config при
# старте (env перебивает файл) — после задачи #4288. До мерджа #4288 значения
# TASK_*/CEKI_AGENT_MAP декоративны (CLI их не читает).
#
# Per-agent vars (CEKI_AGENT_TOKEN, CEKI_AGENT_FILTERS) — НЕ сюда.
# Они задаются в платформе агента (settings.json, openclaw.json и т.д.).
# ~/.ceki/config — per-system-user, шарится всеми агентами под одним юзером.
# Токен туда писать нельзя.
#
# Usage:
#   ./install.sh [options]
#
# Options:
#   --agent-map <json>          — CEKI_AGENT_MAP (JSON; агент генерит из `ceki contract list`)
#   --task-qa <agent:N>         — TASK_QA (пусто = без QA-роли)
#   --task-reviewer <agent:N>   — TASK_REVIEWER (agent:N|user:N; creator|owner — после #4324)
#   --task-default-status <N>   — TASK_DEFAULT_STATUS (по умолч. 100 = backlog)
#   --task-commit <mode>        — TASK_COMMIT_PUSH (allowed|ask, по умолч. allowed)
#   --task-branch <bool>        — TASK_NEW_BRANCH (true|false, по умолч. false)
#   --help                      — показать помощь
# =============================================================================

show_help() {
  sed -ne '/^# =/,$ p' "$0" | head -n -2
  exit 0
}

# --- defaults ---
CEKI_HOME="${HOME}/.ceki"
AGENT_MAP=""
TASK_QA=""
TASK_REVIEWER=""
TASK_DEFAULT_STATUS="100"
TASK_COMMIT_PUSH="allowed"
TASK_NEW_BRANCH="false"

# --- parse ---
[[ $# -eq 0 ]] && show_help
while [[ $# -gt 0 ]]; do
  case "$1" in
    --help) show_help ;;
    --agent-map) AGENT_MAP="$2"; shift 2 ;;
    --task-qa) TASK_QA="$2"; shift 2 ;;
    --task-reviewer) TASK_REVIEWER="$2"; shift 2 ;;
    --task-default-status) TASK_DEFAULT_STATUS="$2"; shift 2 ;;
    --task-commit) TASK_COMMIT_PUSH="$2"; shift 2 ;;
    --task-branch) TASK_NEW_BRANCH="$2"; shift 2 ;;
    *) echo "❌ Unknown option: $1"; show_help ;;
  esac
done

CEKI_CONFIG="$CEKI_HOME/config"

echo "=== issues-ceki install ==="
echo "  config:      $CEKI_CONFIG"
if [[ -n "$AGENT_MAP" ]]; then echo "  agent-map:   ${AGENT_MAP:0:60}..."; fi
echo "  TASK_QA:     ${TASK_QA:-<empty>}"
echo "  TASK_REVIEWER: ${TASK_REVIEWER:-<empty>}"
echo "  TASK_DEFAULT_STATUS: $TASK_DEFAULT_STATUS"
echo "  TASK_COMMIT_PUSH: $TASK_COMMIT_PUSH"
echo "  TASK_BRANCH:   $TASK_NEW_BRANCH"
echo ""

# --- 1. install/update @ceki/sdk ---
echo "→ installing @ceki/sdk..."
npm install -g @ceki/sdk 2>&1 | tail -1
if ! command -v ceki &>/dev/null; then
  echo "❌ ceki CLI not found. npm -g may not be in PATH." >&2
  echo "   Add to ~/.profile: export PATH=\"\$(npm root -g)/../bin:\$PATH\"" >&2
  exit 1
fi
CEKI_VER="$(ceki --version 2>/dev/null || echo "?")"
echo "  ✔ ceki CLI v${CEKI_VER}: $(which ceki)"

# --- 2. create ceki home ---
mkdir -p "$CEKI_HOME" "$CEKI_HOME/log"

# --- 3. write global config (~/.ceki/config) ---
# Per-agent vars (token, filters) go in platform settings, NOT here.
# This file is for global defaults shared by all agents under this OS user.
# CLI reads it at startup (env wins over file) — after task #4288 is merged.
# Until #4288: TASK_*/CEKI_AGENT_MAP here are not yet consumed by the CLI.
cat > "$CEKI_CONFIG" <<ENDCONF
# issues-ceki global config
# Generated $(date -u +%Y-%m-%dT%H:%M:%SZ)
# Per-agent vars (CEKI_AGENT_TOKEN, CEKI_AGENT_FILTERS) — in platform settings.
# This file: global defaults only. CLI reads it after #4288.
$(if [[ -n "$AGENT_MAP" ]]; then echo "CEKI_AGENT_MAP=$AGENT_MAP"; fi)
TASK_QA=$TASK_QA
TASK_REVIEWER=$TASK_REVIEWER
TASK_DEFAULT_STATUS=$TASK_DEFAULT_STATUS
TASK_COMMIT_PUSH=$TASK_COMMIT_PUSH
TASK_NEW_BRANCH=$TASK_NEW_BRANCH
ENDCONF
chmod 600 "$CEKI_CONFIG"
echo "  ✔ global config: $CEKI_CONFIG"

echo ""
echo "=== install done ==="
echo "  CLI:    ceki (v${CEKI_VER})"
echo "  config: $CEKI_CONFIG"
echo ""
echo "  Next: set per-agent env vars in your platform:"
echo "    CEKI_AGENT_TOKEN=ag_xxx"
echo "    CEKI_AGENT_FILTERS=..."
echo ""
echo "  See SKILL.md → Setup for details."
