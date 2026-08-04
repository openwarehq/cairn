#!/bin/bash
# cairn — Stop hook.
#
# The agent writes the notes during the session, per CLAUDE.md. This does only the
# mechanical part: scrub any credential that made it into a note, commit, push.
#
# It never blocks and never fails a session. Every path exits 0, all git output is
# suppressed. A brain that can break your terminal is not worth having.
set -u

VAULT="${CAIRN_VAULT:-$HOME/ObsidianVault}"

cd "$VAULT" 2>/dev/null || exit 0
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || exit 0

git add -A >/dev/null 2>&1
git diff --cached --quiet >/dev/null 2>&1 && exit 0   # nothing changed

# ── Secret scrub ─────────────────────────────────────────────────────────────
# A session note is written from a conversation, and conversations contain pasted
# tokens. This redacts staged markdown in place before the commit exists, because
# a secret that reaches a commit is in the history whether you notice or not.
#
# It is a backstop, not permission. Rotate anything it catches — redacting the
# note does not un-paste the key into a terminal, a log, or a model provider.
python3 - <<'PY' >/dev/null 2>&1 || true
import subprocess, re, os

PATTERNS = [
    r'gh[pousr]_[A-Za-z0-9]{36,}',              # GitHub PAT / OAuth / refresh
    r'github_pat_[A-Za-z0-9_]{22,}',            # fine-grained PAT
    r'AKIA[0-9A-Z]{16}',                        # AWS access key id
    r'sk-(?:ant-|or-v1-|proj-)?[A-Za-z0-9_\-]{20,}',  # OpenAI / Anthropic / OpenRouter
    r'sk_[A-Za-z0-9]{32,}',                     # ElevenLabs, Stripe-style
    r'xox[baprs]-[A-Za-z0-9-]{10,}',            # Slack
    r'AIza[0-9A-Za-z_\-]{35}',                  # Google API key
    r'-----BEGIN (?:RSA |EC |OPENSSH |DSA )?PRIVATE KEY-----',
]
rx = re.compile('|'.join(PATTERNS))

staged = subprocess.run(['git', 'diff', '--cached', '--name-only', '-z'],
                        capture_output=True, text=True).stdout.split('\0')
for f in staged:
    if not f or not f.endswith('.md') or not os.path.exists(f):
        continue
    original = open(f, encoding='utf-8', errors='replace').read()
    scrubbed = rx.sub('[REDACTED-SECRET]', original)
    if scrubbed != original:
        open(f, 'w', encoding='utf-8').write(scrubbed)
        subprocess.run(['git', 'add', f])
PY

HOST="$(hostname -s 2>/dev/null || echo machine)"
STAMP="$(date '+%Y-%m-%d %H:%M' 2>/dev/null)"
git commit -q -m "brain: session sync from ${HOST} (${STAMP})" >/dev/null 2>&1

# The other machine may have pushed while this session ran. Rebase, then push.
# Both best-effort: an unreachable remote is a sync problem, not a session problem,
# and the commit is already safe locally either way.
if git remote get-url origin >/dev/null 2>&1; then
  git pull --rebase --autostash -q >/dev/null 2>&1
  git push -q >/dev/null 2>&1
fi

exit 0
