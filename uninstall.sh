#!/usr/bin/env bash
# cairn — uninstaller.
#
# Removes the two hooks and their settings.json entries. Never touches the vault:
# your notes are the point, and an uninstaller that deletes your notes is a bug
# with a confirmation prompt in front of it.
set -euo pipefail

CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
SETTINGS="$CLAUDE_DIR/settings.json"

echo
printf '\033[1mcairn — uninstall\033[0m\n\n'

rm -f "$CLAUDE_DIR/hooks/cairn-session-start.sh" "$CLAUDE_DIR/hooks/cairn-sync.sh"
printf '  \033[32m✓\033[0m hooks removed\n'

if [ -f "$SETTINGS" ]; then
  python3 - "$SETTINGS" <<'PY'
import json, shutil, sys, time

path = sys.argv[1]
shutil.copy2(path, f"{path}.cairn-backup-{time.strftime('%Y%m%d-%H%M%S')}")
try:
    data = json.load(open(path))
except json.JSONDecodeError:
    print("  \033[33m!\033[0m settings.json is not valid JSON — left alone.")
    raise SystemExit(0)

removed = 0
for event, matchers in list(data.get("hooks", {}).items()):
    for m in list(matchers):
        before = len(m.get("hooks", []))
        m["hooks"] = [h for h in m.get("hooks", []) if "cairn-" not in h.get("command", "")]
        removed += before - len(m["hooks"])
        if not m["hooks"]:
            matchers.remove(m)
    if not matchers:
        del data["hooks"][event]

data.get("env", {}).pop("CAIRN_VAULT", None)
if data.get("env") == {}:
    del data["env"]

json.dump(data, open(path, "w"), indent=2)
open(path, "a").write("\n")
print(f"  \033[32m✓\033[0m {removed} settings.json entr{'y' if removed == 1 else 'ies'} removed")
PY
fi

cat <<'EOF'

  Your vault is untouched. Delete it yourself if you actually want it gone.

EOF
