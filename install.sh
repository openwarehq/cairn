#!/usr/bin/env bash
# cairn — installer.
#
# Three things, all of them reversible:
#   1. lays the vault skeleton down (never overwriting a file that exists)
#   2. copies two hooks into ~/.claude/hooks/
#   3. merges those hooks into ~/.claude/settings.json, keeping everything already there
#
# Safe to run against an existing vault and an existing Claude Code setup. Safe to
# run twice. `./uninstall.sh` puts it back.
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VAULT="${CAIRN_VAULT:-${1:-$HOME/ObsidianVault}}"
CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
HOOKS_DIR="$CLAUDE_DIR/hooks"
SETTINGS="$CLAUDE_DIR/settings.json"

bold() { printf '\033[1m%s\033[0m\n' "$1"; }
ok()   { printf '  \033[32m✓\033[0m %s\n' "$1"; }
skip() { printf '  \033[90m·\033[0m %s\n' "$1"; }
warn() { printf '  \033[33m!\033[0m %s\n' "$1"; }

command -v python3 >/dev/null 2>&1 || { echo "cairn needs python3 (it ships with macOS)."; exit 1; }

echo
bold "cairn → $VAULT"
echo

# ── 1. the vault ──────────────────────────────────────────────────────────────
# Copy file by file rather than `cp -R`, so an existing vault keeps every note and
# every customisation. Nothing here is destructive.
TODAY="$(date +%Y-%m-%d)"
mkdir -p "$VAULT"

copied=0; kept=0
while IFS= read -r rel; do
  src="$SRC/vault/$rel"
  dst="$VAULT/$rel"
  if [ -e "$dst" ]; then kept=$((kept+1)); continue; fi
  mkdir -p "$(dirname "$dst")"
  # {{VAULT}} and {{TODAY}} are the only placeholders; sed is enough and keeps
  # the installer dependency-free.
  if [[ "$rel" == *.md ]]; then
    sed -e "s|{{VAULT}}|$VAULT|g" -e "s|{{TODAY}}|$TODAY|g" "$src" > "$dst"
  else
    cp "$src" "$dst"
  fi
  copied=$((copied+1))
done < <(cd "$SRC/vault" && find . -type f -not -name '.DS_Store' | sed 's|^\./||')

mkdir -p "$VAULT/Sessions" "$VAULT/projects"
[ -f "$VAULT/Sessions/.gitkeep" ] || touch "$VAULT/Sessions/.gitkeep"

ok "vault skeleton — $copied file(s) written"
[ "$kept" -gt 0 ] && skip "$kept file(s) already existed and were left alone"

# ── 2. git ────────────────────────────────────────────────────────────────────
if [ -d "$VAULT/.git" ]; then
  skip "already a git repo"
else
  git -C "$VAULT" init -q 2>/dev/null && ok "git initialised (add a private remote to sync across machines)" \
    || warn "could not init git — the vault works fine locally without it"
fi

# ── 3. hooks ──────────────────────────────────────────────────────────────────
mkdir -p "$HOOKS_DIR"
for h in cairn-session-start.sh cairn-sync.sh; do
  cp "$SRC/hooks/$h" "$HOOKS_DIR/$h"
  chmod +x "$HOOKS_DIR/$h"
done
ok "hooks → $HOOKS_DIR"

# ── 4. settings.json ──────────────────────────────────────────────────────────
# The delicate one. Most people running Claude Code already have hooks — this
# appends to the matcher arrays and touches nothing else. A timestamped backup is
# written first, and re-running does not add a second copy.
CAIRN_VAULT_ENV="$VAULT" python3 - "$SETTINGS" "$HOOKS_DIR" <<'PY'
import json, os, shutil, sys, time

settings_path, hooks_dir = sys.argv[1], sys.argv[2]
vault = os.environ["CAIRN_VAULT_ENV"]

data = {}
if os.path.exists(settings_path):
    shutil.copy2(settings_path, f"{settings_path}.cairn-backup-{time.strftime('%Y%m%d-%H%M%S')}")
    try:
        with open(settings_path) as f:
            data = json.load(f)
    except json.JSONDecodeError:
        print("  \033[33m!\033[0m settings.json is not valid JSON — not touching it.")
        print("    Add the two hooks by hand; see the README.")
        raise SystemExit(0)
else:
    os.makedirs(os.path.dirname(settings_path), exist_ok=True)

# The vault path travels to the hooks as an env var so the scripts stay generic.
env = data.setdefault("env", {})
if env.get("CAIRN_VAULT") != vault:
    env["CAIRN_VAULT"] = vault

WANT = {
    "SessionStart": f'bash "{hooks_dir}/cairn-session-start.sh"',
    "Stop":         f'bash "{hooks_dir}/cairn-sync.sh"',
}

hooks = data.setdefault("hooks", {})
added, present = [], []

for event, command in WANT.items():
    matchers = hooks.setdefault(event, [])
    # Idempotency is keyed on the script name, not the full string, so a moved
    # hooks directory upgrades in place instead of installing twice.
    already = any(
        "cairn-session-start.sh" in h.get("command", "") if event == "SessionStart"
        else "cairn-sync.sh" in h.get("command", "")
        for m in matchers for h in m.get("hooks", [])
    )
    if already:
        present.append(event)
        continue
    matchers.append({"hooks": [{"type": "command", "command": command}]})
    added.append(event)

with open(settings_path, "w") as f:
    json.dump(data, f, indent=2)
    f.write("\n")

for e in added:
    print(f"  \033[32m✓\033[0m {e} hook registered")
for e in present:
    print(f"  \033[90m·\033[0m {e} hook already registered")
PY

echo
bold "Done."
cat <<EOF

  Open the vault in Obsidian:  $VAULT
  Then, once:
    Settings → Appearance → CSS snippets → enable "cairn"

  Start a Claude Code session anywhere. It will already know your projects.

  Two files run the whole thing:
    00-index/projects.md       what you are building
    00-index/active-tasks.md   what is next

  To sync across machines, give the vault a **private** remote:
    git -C "$VAULT" remote add origin git@github.com:you/second-brain.git
    git -C "$VAULT" push -u origin main

EOF
