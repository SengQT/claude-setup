#!/usr/bin/env bash
# Copy this machine's skills and mods into the repo; review the diff and scan before committing.
set -euo pipefail
cd "$(dirname "$0")"
tar -C ~/.claude/skills --exclude=./.trash --exclude=./synced --exclude=.git --exclude=node_modules --exclude=__pycache__ -cf - . | tar -C skills -xf -
# Mods: every folder CLAUDE_CODE_PLUGIN_DIRS lists in ~/.claude/settings.json, minus the engine's generated types.
mkdir -p mods
python3 -c 'import json,os; print("\n".join(os.path.expanduser(p) for p in json.load(open(os.path.expanduser("~/.claude/settings.json"))).get("env",{}).get("CLAUDE_CODE_PLUGIN_DIRS","").split(":") if p))' |
  while read -r dir; do
    mkdir -p "mods/$(basename "$dir")"
    tar -C "$dir" --exclude=./.claude-plugin/types --exclude=node_modules -cf - . | tar -C "mods/$(basename "$dir")" -xf -
  done
git status --short | head -20
docker run --rm -v "$PWD:/repo:ro" ghcr.io/gitleaks/gitleaks:latest detect --no-git --source /repo --no-banner 2>&1 | tail -2
echo "gitleaks flags example curl/JWT text in the bug-bounty skills (known false positives); anything else is real."
