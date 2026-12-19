#!/usr/bin/env bash
# Copy these skills into ~/.claude/skills and mods into ~/.claude/mods (laptop or homelab). Safe to re-run; never deletes yours.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
mkdir -p ~/.claude/skills ~/.claude/mods
cp -a "$here"/skills/. ~/.claude/skills/
cp -a "$here"/mods/. ~/.claude/mods/
# Load each mod in every session: add it to CLAUDE_CODE_PLUGIN_DIRS unless a folder of that name is listed already.
python3 - "$here"/mods/* <<'PY'
import json, os, sys
path = os.path.expanduser("~/.claude/settings.json")
s = json.load(open(path)) if os.path.exists(path) else {}
env = s.setdefault("env", {})
dirs = [d for d in env.get("CLAUDE_CODE_PLUGIN_DIRS", "").split(":") if d]
for mod in sys.argv[1:]:
    name = os.path.basename(mod)
    if not any(os.path.basename(d.rstrip("/")) == name for d in dirs):
        dirs.append(f"~/.claude/mods/{name}")
env["CLAUDE_CODE_PLUGIN_DIRS"] = ":".join(dirs)
json.dump(s, open(path, "w"), indent=2)
PY
echo "done: restart claude to load"
