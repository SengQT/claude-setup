#!/usr/bin/env bash
# Copy these skills into ~/.claude/skills (laptop or homelab). Safe to re-run; never deletes yours.
set -euo pipefail
mkdir -p ~/.claude/skills
cp -a "$(cd "$(dirname "$0")" && pwd)"/skills/. ~/.claude/skills/
echo "done: restart claude to load"
