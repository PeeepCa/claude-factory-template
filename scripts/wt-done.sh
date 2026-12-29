#!/usr/bin/env bash
set -euf
id=${1:?usage: wt-done.sh T<n>}
cd "$(git rev-parse --show-toplevel)"
wt="../wt/$id"
line=$(grep -E "^- \[.\] $id:" docs/TASKS.md || true)
cmd=$(printf '%s\n' "$line" | sed -n 's/.*verify: `\([^`]*\)`.*/\1/p')
[ -n "$cmd" ] || { echo "no verify command for $id" >&2; exit 1; }
refuse() { printf '%s\t%s\tfail\n' "$(date +%s)" "$id" >> attempts.tsv; echo "$*" >&2; exit 1; }
[ "$(git symbolic-ref -q HEAD)" = refs/heads/main ] || refuse "not on main"
dirty=$(git -C "$wt" status --porcelain --untracked-files=normal) || refuse "no worktree for $id"
[ -z "$dirty" ] || refuse "uncommitted files in $wt: $dirty"
git -C "$wt" merge -q --no-edit main || { git -C "$wt" merge --abort || true; refuse "cannot merge main into task/$id"; }
tested=$(git -C "$wt" rev-parse HEAD)
# every changed file must match an entry of the task's files: list (set -f: no globbing here)
list=$(printf '%s\n' "$line" | sed -n 's/.*| files: \([^|]*\)|.*/\1/p')
changed=$(git -c core.quotePath=false diff --name-only --no-renames "main...task/$id")
unlisted=
while IFS= read -r f; do
  ok=
  IFS=,
  for p in $list; do
    IFS=' ' read -r p <<< "$p"
    # shellcheck disable=SC2053 # $p is a glob here
    if [[ $f == "$p" || ($p == */ && $f == "$p"*) || $f == $p ]]; then ok=1; fi
  done
  unset IFS
  [ -n "$ok" ] || [ -z "$f" ] || unlisted="$unlisted '$f'"
done <<< "$changed"
[ -z "$unlisted" ] || refuse "not in files: of $id:$unlisted"
limit=$(command -v timeout || command -v gtimeout || true)
run() { (cd "$wt" && ${limit:+"$limit" "${VERIFY_TIMEOUT:-1800}"} bash -u -c "$1"); }
run "$cmd" || refuse "verify failed for $id"
suite=$(git show main:CLAUDE.md 2>/dev/null | sed -n 's/^- Test: `\([^`]*\)`.*/\1/p')
[ -z "$suite" ] || run "$suite" || refuse "Test: command failed for $id"
[ "$(git rev-parse "task/$id")" = "$tested" ] || refuse "task/$id is not the commit that was tested"
git merge --no-ff -m "$id" "task/$id"
git worktree remove --force "$wt"
git branch -d "task/$id"
printf '%s\t%s\tpass\n' "$(date +%s)" "$id" >> attempts.tsv
