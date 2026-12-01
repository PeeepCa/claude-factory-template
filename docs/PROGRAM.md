# Program

The loop an agent runs unattended. On anything ambiguous, stop and ask.

1. On a clean main, read docs/ARCHITECTURE.md and docs/TASKS.md. Pick the first unticked task whose `files:` overlap no task in flight.
2. State the plan (2-3 bullets, files affected) and your assumptions. Unattended: put them in the commit message.
3. `bash scripts/wt-new.sh T<n>`. As the implementer, work only inside `../wt/T<n>`; commit when the task's verify command passes.
4. As the reviewer, read `git diff main...task/T<n>`. On reject, fix and re-review, at most 3 rounds; then `bash scripts/wt-drop.sh T<n>` and stop the loop.
5. `bash scripts/wt-done.sh T<n>` runs verify, merges and removes the worktree. If verify fails, fix it in the worktree or drop it.
6. On main, tick the task in docs/TASKS.md and commit. Repeat from 1.

Every wt-done and wt-drop appends `epoch<TAB>id<TAB>pass|fail|drop` to `attempts.tsv` (gitignored). Read it before retrying a task.

Stop when no unticked task remains, or after 3 drops in a row, and report `attempts.tsv`.

Never edit verify commands or their tests unless the task says so.
