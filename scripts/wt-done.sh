#!/usr/bin/env bash
set -eu
id=${1:?usage: wt-done.sh T<n>}
cd "$(git rev-parse --show-toplevel)"
wt="../wt/$id"
cmd=$(grep -E "^- \[.\] $id:" docs/TASKS.md | sed -n 's/.*verify: `\([^`]*\)`.*/\1/p')
[ -n "$cmd" ] || { echo "no verify command for $id" >&2; exit 1; }
(cd "$wt" && bash -c "$cmd") || { echo "verify failed for $id" >&2; exit 1; }
git merge --no-ff -m "$id" "task/$id"
git worktree remove "$wt"
git branch -d "task/$id"
