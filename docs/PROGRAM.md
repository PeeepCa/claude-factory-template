# Program

The loop an agent runs unattended. On anything ambiguous, stop and ask.

You are the orchestrator: hand each step to its agent in `.claude/agents/`. Only you talk to the human: an agent returns its questions to you.

Before the loop:

- New input goes through the triage skill. Collect every open question. The researcher answers what the code or the web can answer; ask the human the rest in one message, each question with a proposed answer, and wait. With no questions, go on.
- The spec-writer skill writes the spec, or updates the one that covers this part of the product, and the architect (plan-tasks skill) fills docs/TASKS.md, without a stop in between. If the architect returns questions instead of a plan, ask them in one message too.
- Show the spec (an updated one with its diff), the tasks, the decisions and the assumptions together and ask for one approval. Once the human gives it, add the line `Approved: T<n> to T<m> (<date>)` to docs/TASKS.md on main and commit. The loop builds only tasks that such a line covers; if none does, ask first.

The loop:

1. On a clean main, read docs/ARCHITECTURE.md and docs/TASKS.md. Pick the first approved, unticked task whose `files:` overlap no task in flight.
2. State the plan (2-3 bullets, files affected) and your assumptions. Unattended: put them in the commit message.
3. `bash scripts/wt-new.sh T<n>`. The tester commits the failing test, if the task needs one. As the implementer, work only inside `../wt/<repo>/T<n>` (`<repo>` is the name of the checkout's folder); commit when the task's verify command passes. The qa agent then uses the app through CLAUDE.md's `Run:` command; failures go back to the implementer. The documenter then updates the docs in `files:`. A task marked `(small)` skips the tester, qa and the documenter: the implementer writes the failing test, if the task needs one, and updates the docs itself.
4. `bash scripts/wt-review.sh T<n>` prints the path of a throwaway copy. Give the reviewer that path; it reads `git diff main...task/T<n>` there and may run anything in the copy, but nothing outside it. On reject, fix in the worktree, make a new copy and re-review, at most 3 rounds; then `bash scripts/wt-drop.sh T<n>` and stop the loop.
5. `bash scripts/wt-done.sh T<n>` runs verify and the `Test:` command, merges and removes the worktree. It refuses off main, with uncommitted files in the worktree, or with a changed file not in `files:`. If the task truly needs that file, add it to `files:` on main, commit, and run wt-done.sh again. If a command fails, fix it in the worktree or drop it. If it refuses a `(small)` task for its size, or the reviewer says it is not small, remove the mark on main, commit, and go on with qa, the documenter and a new review (step 4). Never add the mark after the approval.
6. wt-done.sh has already ticked the task and moved it to docs/TASKS-DONE.md in the same merge. A task done without a worktree (a deploy) is still ticked by hand on main. Repeat from 1.

Every wt-done and wt-drop appends `epoch<TAB>id<TAB>pass|fail|drop` to `attempts.tsv` (gitignored). Read it before retrying a task.

Proposed task lines from qa or the reviewer, and failures that are not this task's, become new tasks on main through triage. They wait for the next approval: list them in the final report, do not build them in this loop. The one exception is a failed acceptance check, see below.

Models: implementer, tester, documenter and qa run on sonnet (`model:` in their files), but qa on opus in the acceptance run. Architect, researcher, reviewer and deployer are pinned to `model: opus`, because the plan sets the cost of everything after it and a weak review or deploy is the costliest mistake.

A deploy task goes to the deployer, on main, only after a human go-ahead of its own. The approval of the plan is not one. When the earlier tasks are merged and the acceptance run is done, show the human every `fail` and `not run` of its last list (or that there was no spec to check) and the exact command, and ask; then give the deployer that command and the answer, word for word.

Stop when no approved task remains, or after 3 drops in a row, and report `attempts.tsv`.

Never edit verify commands or their tests unless the task says so.

The acceptance run, before the PR: when no approved task is left except a deploy, or the loop stopped on drops, check the whole product against its spec. With no spec in `specs/`, skip it and say so in the report.

1. `git worktree add --detach ../wt/<repo>/accept main` (first remove a leftover one as in step 3). Start the qa agent there with model opus. It runs every acceptance check of every spec in `specs/` on the real app and returns the list: pass, fail or not run, each with its proof.
2. For each `fail`, add one fix task on main, never `(small)`, whose verify command runs the failing check, with the line `Approved: T<n> (<date>, fixes acceptance check "<check>")`: the approval of the spec covers it. Add no fix task and only report the failure if the check looks wrong or outdated, its spec was not part of this approval, it needs a task that is still open, or this is the last run. Any other finding waits for the next approval.
3. `git worktree remove --force ../wt/<repo>/accept`. If there are fix tasks, build them through the loop and start again at 1. The 3rd run, or a run after a drop, is the last.
4. Report the list of the last run, first every `fail` and `not run` with its reason. Never change an acceptance check to make it pass.

## Running in a Claude project thread

- Start each role with the Agent tool, `subagent_type` set to the agent's name. Give it the task id, the worktree path and the task line.
- Agents cannot start agents; you start every one of them.
- Run the loop on a local main. Push only to the thread's branch (`git push -u origin main:<thread branch>`), never to origin main, after every wt-done.sh, because the container can disappear. In a new container, if that branch exists, first bring the work back while on main: `git pull --ff-only origin <thread branch>`; if git refuses, stop and ask. Open one PR for the batch at the end, with the list of the acceptance run in its text. The PR merge is the second human gate.
- Post the plan and wait for the approval before the loop; post the PR link after it.
