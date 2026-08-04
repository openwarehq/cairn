#!/bin/bash
# cairn — SessionStart hook.
#
# Pulls the vault, then injects the two index files into the session context, so
# the agent opens already knowing every project and every next action. This is
# the half of cairn that makes the brain *readable*; cairn-sync.sh is the half
# that makes it writable.
#
# Emits JSON on stdout: hookSpecificOutput.additionalContext, which Claude Code
# appends to the session context.
set -u

VAULT="${CAIRN_VAULT:-$HOME/ObsidianVault}"
PROJ="$VAULT/00-index/projects.md"
TASKS="$VAULT/00-index/active-tasks.md"

# Nothing to inject and nothing to say about it — a missing vault must not make
# every session start with an error.
[ -d "$VAULT" ] || exit 0

# Best-effort pull so a second machine's work is current, behind a hard timeout.
# `perl alarm` rather than `timeout`, because coreutils is not on a stock macOS
# and an offline laptop must not hang the start of every session.
if [ -d "$VAULT/.git" ]; then
  perl -e 'alarm shift; exec @ARGV' "${CAIRN_PULL_TIMEOUT:-8}" \
    git -C "$VAULT" pull --rebase --autostash --quiet >/dev/null 2>&1 || true
fi

CTX=""
if [ -f "$PROJ" ]; then
  CTX+=$'\n\n===== SECOND BRAIN — projects (00-index/projects.md) =====\n'
  CTX+="$(cat "$PROJ")"
fi
if [ -f "$TASKS" ]; then
  CTX+=$'\n\n===== SECOND BRAIN — active tasks (00-index/active-tasks.md) =====\n'
  CTX+="$(cat "$TASKS")"
fi

# Injecting nothing is better than injecting a header with no content under it.
[ -n "$CTX" ] || exit 0

CTX+=$'\n\n(Read projects/<name>/<name>.md before acting on that project. When the work is done, append a distilled Sessions/ note and update both index files.)'

# Let Python do the escaping — a note containing a quote or a backslash must not
# be able to produce malformed JSON and take the hook down.
python3 - "$CTX" <<'PY'
import json, sys
print(json.dumps({
    "hookSpecificOutput": {
        "hookEventName": "SessionStart",
        "additionalContext": sys.argv[1] if len(sys.argv) > 1 else "",
    }
}))
PY
exit 0
