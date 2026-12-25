#!/usr/bin/env bash
set -euo pipefail

ref=refs/worktree/council
usage="usage: log.sh show | snapshot | save <reviewed-snapshot> < entry"

root=$(git rev-parse --show-toplevel)
cd "$root"
log=$(git rev-parse --path-format=absolute --git-path council.md)

case "${1:-}" in
  show)
    if [ ! -e "$log" ]; then
      echo "No council has been logged here."
      exit
    fi
    cat "$log"
    echo "Last reviewed snapshot: $(git rev-parse --verify "$ref")"
    ;;
  snapshot)
    index=$(git rev-parse --path-format=absolute --git-path index)
    temp=$(mktemp -d)
    trap 'rm -rf "$temp"' EXIT
    if [ -e "$index" ]; then
      cp "$index" "$temp/index"
      touch -d "@$(stat -c %Y "$index")" "$temp/index"
    fi
    export GIT_INDEX_FILE="$temp/index"
    git add -A
    git write-tree
    ;;
  save)
    tree=$(git rev-parse --verify "${2:?$usage}^{tree}")
    entry=$(cat)
    if [ -z "${entry//[[:space:]]/}" ]; then
      echo "The log entry is empty, nothing was saved." >&2
      exit 1
    fi
    printf '## %s, snapshot %s\n\n%s\n\n' "$(date '+%F %H:%M')" "$tree" "$entry" >> "$log"
    git update-ref "$ref" "$tree"
    ;;
  *)
    echo "$usage" >&2
    exit 2
    ;;
esac
