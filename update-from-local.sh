#!/usr/bin/env bash
# Copy this machine's skills into the repo; review the diff and scan before committing.
set -euo pipefail
cd "$(dirname "$0")"
tar -C ~/.claude/skills --exclude=./.trash --exclude=./synced --exclude=.git --exclude=node_modules --exclude=__pycache__ -cf - . | tar -C skills -xf -
git status --short | head -20
docker run --rm -v "$PWD:/repo:ro" ghcr.io/gitleaks/gitleaks:latest detect --no-git --source /repo --no-banner 2>&1 | tail -2
echo "gitleaks flags example curl/JWT text in the bug-bounty skills (known false positives); anything else is real."
