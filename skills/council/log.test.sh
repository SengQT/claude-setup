#!/usr/bin/env bash
set -euo pipefail

script=$(realpath "$(dirname "$0")/log.sh")
repo=$(mktemp -d)
trap 'rm -rf "$repo"' EXIT
cd "$repo"
git init -q
git config user.name t
git config user.email t@example.com

fail() {
  echo "FAIL: $1" >&2
  exit 1
}
same() {
  [ "$1" = "$2" ] || fail "$3: expected '$2', got '$1'"
}

same "$("$script" show)" "No council has been logged here." "fresh repo"

echo one > old.txt
echo secret > ignored.env
echo '*.env' > .gitignore
git add old.txt .gitignore
git commit -qm first
echo uncommitted > reviewed.txt
status=$(git status --porcelain)
first=$("$script" snapshot)
same "$(git status --porcelain)" "$status" "snapshot leaves the index alone"
same "$(git ls-tree -r --name-only "$first" | tr '\n' ' ')" ".gitignore old.txt reviewed.txt " "snapshot content"

if "$script" save "$first" < /dev/null 2> /dev/null; then fail "empty entry accepted"; fi
if echo x | "$script" save nonsense 2> /dev/null; then fail "bad snapshot accepted"; fi
same "$("$script" show)" "No council has been logged here." "rejected saves log nothing"

echo "Declined: keep the check" | "$script" save "$first"
shown=$("$script" show)
grep -q "Declined: keep the check" <<< "$shown" || fail "entry missing"
grep -q "Last reviewed snapshot: $first" <<< "$shown" || fail "snapshot missing"

git add -A
git commit -qm second
same "$("$script" snapshot)" "$first" "committing reviewed code is not a new change"

echo two > new.txt
echo changed > old.txt
mkdir sub
second=$(cd sub && "$script" snapshot)
same "$(git diff --name-only "$first" "$second" | tr '\n' ' ')" "new.txt old.txt " "only new changes in the diff"

echo "Second council" | "$script" save "$second"
same "$("$script" show | grep -c '^## ')" "2" "log is appended"
git gc -q --prune=now
git cat-file -e "$second" || fail "snapshot lost by gc"
same "$(git status --porcelain | tr '\n' ' ')" " M old.txt ?? new.txt " "the log never shows up in git status"
echo "all passed"
