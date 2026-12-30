#!/usr/bin/env bash
# print the path of a throwaway copy for the reviewer: main and the task branch, no way back to this repo
set -eu
id=${1:?usage: wt-review.sh T<n>}
cd "$(git rev-parse --show-toplevel)"
wt="../wt/$(basename "$PWD")/$id"
dirty=$(git -C "$wt" status --porcelain)
[ -z "$dirty" ] || { echo "uncommitted files in $wt: $dirty" >&2; exit 1; }
rm -rf "${wt:?}-review"
git clone -q --no-hardlinks -b "task/$id" . "$wt-review"
git -C "$wt-review" branch -q main origin/main
git -C "$wt-review" remote remove origin
echo "$wt-review"
