# claude-factory-template

A starting point for building software with Claude Code in a repeatable loop. Work is cut into small tasks, each task has a command that passes or fails, each task is built in its own git worktree, and a task only reaches `main` when its command passes.

It is plain files and bash. There is no framework and nothing to install beyond git and Claude Code.

## What you get

- **Rules** (`CLAUDE.md`): plan before non-trivial changes, state assumptions, surgical edits, minimum code, failing test before any bug fix.
- **Task list** (`docs/TASKS.md`): atomic tasks, each with the files it touches and a verify command.
- **Worktree scripts** (`scripts/`): one task = one worktree = one branch, merged only if verify passes.
- **Agents** (`.claude/agents/`): researcher, architect, tester, implementer, qa, documenter, reviewer and deployer. The researcher, qa, reviewer and deployer have no edit tools. The reviewer runs code only in a throwaway copy without a link to the real repo; that is a rule in its instructions, not a lock.
- **Skills** (`.claude/skills/`): `triage`, `spec-writer`, `plan-tasks`, `bugfix-repro`.
- **Account skills** (`.factory/skills/`): the text of `start-factory` (the front door), `new-project` and `existing-project`. The copy saved in your Claude account is the one that runs, so after a change here ask Claude to propose the new text for your account.
- **Decisions and terms** (`docs/DECISIONS.md`, `docs/GLOSSARY.md`): the architect logs each decision and project term.
- **Driver** (`docs/PROGRAM.md`): the loop an agent follows to work through the task list unattended.
- **Attempt log** (`attempts.tsv`, gitignored): every pass, fail and drop.

## Requirements

- bash and git 2.5 or newer
- git `user.name` and `user.email` set (`wt-done.sh` makes a merge commit)
- Claude Code
- `gh` (GitHub CLI), only for `scripts/new-product.sh` (`scripts/sync-pr.sh` uses it too, but runs on GitHub)

## How to use

### 1. Start a project

The quickest way: in a Claude thread, describe the product and use the `new-project` skill. It runs `bash scripts/new-product.sh <name>`, which creates the private repo `PeeepCa/<name>` from this template (or an empty repo plus a copy of the template files, if generating is refused), clones it, and can be rerun after the repo is attached to the thread. It refuses a repo that already has commits but no factory files. The skill then writes the three anchor files and deletes `.factory/` and `docs/TASKS-DONE.md`. The marker `.factory/TEMPLATE` means "still the template, not scaffolded yet".

By hand: on GitHub press **Use this template**, then clone your new repo. The template must be marked as a template repository in its settings for that button to appear.

`docs/ARCHITECTURE.md` and `docs/TASKS.md` describe the template itself. Replace them with your project's:

- `docs/ARCHITECTURE.md`: layout, components, data flow, constraints. Keep it under 250 words (`bash scripts/check.sh` enforces this).
- `docs/TASKS.md`: your tasks, in the format below, starting at T1. Remove the template's tasks and `Approved:` lines.
- `docs/TASKS-DONE.md` and `.factory/`: delete them; they hold the template's own finished tasks, its marker and the account skills.
- `CLAUDE.md`: keep the directives. Under **Project Constraints** keep the template's process lines and add yours. The constraints in `CLAUDE.md` and `docs/ARCHITECTURE.md` must stay identical.

For an existing codebase, use the `existing-project` skill. By hand: copy `scripts/`, `.claude/`, `.github/workflows/`, `docs/PROGRAM.md`, `docs/DECISIONS.md` and `docs/GLOSSARY.md` into it, add `attempts.tsv` to its `.gitignore`, and derive the three anchor files from the code.

### 2. Write a spec, then a plan

Ask Claude to use the `spec-writer` skill on your idea. It asks all its open questions in one message, then writes `specs/<slug>.md` with a goal, constraints, acceptance checks (each an exact command) and what is out of scope. For a change of an existing product it updates the spec that is there, so the spec always describes the current product.

`plan-tasks` follows by itself. It appends tasks to `docs/TASKS.md`, one line each:

```
- [ ] T3: <atomic task> | files: <every file it touches> | verify: `<exact command>` -> <expected result>
```

`check.sh` also refuses open tasks that `wt-done.sh` cannot read, or that expect a bare number (`wt-done.sh` reads only the exit code). It also refuses a task id used twice across `docs/TASKS.md` and `docs/TASKS-DONE.md`.

Rules for tasks: a task without a pass/fail command is not a task; the skeleton and test harness come first; tasks whose `files:` lists overlap run in sequence, disjoint ones may run in parallel.

A small, low-risk task is marked `(small)` after its id. It skips the tester, qa and the documenter, but not the reviewer, and `wt-done.sh` refuses it if it changes more than 50 lines.

You approve the spec and the plan together, once. Claude then adds a line `Approved: T3 to T9 (<date>)` to `docs/TASKS.md`, and the loop builds only those tasks. A deploy always needs a separate go-ahead.

### 3. Run the loop

Tell Claude: **"Follow docs/PROGRAM.md."** It picks the next approved task, plans, builds it in a worktree, has the reviewer check the diff, merges through verify (which ticks the task) and repeats. It stops when no approved task is left or after 3 drops in a row, and reports `attempts.tsv`.

Then comes the acceptance run: qa runs every acceptance check of the specs on the real app, on a clean checkout of `main`. A check that fails twice becomes a fix task, built in the same loop, unless the check itself looks wrong or its spec was not part of your approval. There are at most 3 runs. The PR lists every check as pass, fail or not run, so you see what is left to try by hand.

### 4. Or run the steps yourself

Run these from the main checkout, on `main`, with a clean working tree:

```
bash scripts/wt-new.sh T3     # creates ../wt/<repo>/T3 on branch task/T3
# ...work inside ../wt/<repo>/T3 and commit when the task's verify command passes...
bash scripts/wt-review.sh T3  # prints the path of a throwaway copy for the reviewer, who may run anything there
bash scripts/wt-done.sh T3    # checks, runs verify and tests, merges and ticks only on pass, removes the worktree
bash scripts/wt-drop.sh T3    # or: throw the attempt away (worktree and branch, unmerged)
```

`<repo>` is the name of the checkout's folder, so products side by side do not share worktrees.

`wt-done.sh` works like this:

- It takes only an open task (`- [ ]`).
- It refuses when you are not on `main`, when `main` or the worktree has uncommitted files, or when the worktree is not on the task's branch.
- It first merges `main` into the task branch.
- It refuses when a changed file is not in the task's `files:` list. Entries are exact paths, folders ending in `/`, or globs (`*` also matches `/`).
- It refuses a task marked `(small)` that changes more than 50 lines (added plus removed) or a binary file.
- It runs the task's verify command, then the `Test:` command from `CLAUDE.md`, if there is one.
- Each command has a limit of 30 minutes. Set `VERIFY_TIMEOUT` (seconds) to change it. There is no limit where neither `timeout` nor `gtimeout` is installed (a stock Mac).
- An unset variable in a command is an error.
- It refuses when `main` moved or a tracked file changed while the commands ran.
- After the checks it ticks the task and moves every ticked line from `docs/TASKS.md` to `docs/TASKS-DONE.md`, so work and tick reach `main` in one merge.
- The merge commit message records `Earlier-Attempts: <n>`, the failed and dropped runs of this task in `attempts.tsv`.
- A command can still pass thanks to a file that git ignores. The GitHub check runs on a clean checkout, so it does not see such files.

After `wt-done.sh` or `wt-drop.sh` the worktree directory is gone. If your shell was inside it, `cd` back to the main checkout before the next command.

Agents never edit `docs/TASKS.md` or `docs/TASKS-DONE.md` in a worktree, so parallel branches never conflict on them.

Fixing a bug: use the `bugfix-repro` skill. It requires a failing test first, then the smallest fix.

### 5. Keep products up to date with the template

A repo made from a template has no link back to it. `bash scripts/sync-template.sh` (on a clean `main` of a product) merges what changed in the template's `scripts/`, `.claude/` and `docs/PROGRAM.md` since the last sync into a branch `template-sync/<sha>`, or prints `up to date`.

- Your own edits to those files stay, and a file you deleted stays deleted. A file deleted or renamed in the template is deleted or renamed here too.
- If both sides changed the same lines, it stops with the clashing files on the sync branch and says how to go on.
- The template commit of the last sync is in `.factory/base`. If that file is missing, the script finds the commit from the product's history. If it cannot, it asks you to write the commit's full id there.
- It never changes workflow files or `CLAUDE.md`. The commit message says which workflow files differ from the template's and shows what the template changed in its own `CLAUDE.md`.

Finish or drop open tasks before merging a sync that changes the `wt-*.sh` scripts, because they look for worktrees where the new version puts them.

`.github/workflows/template-sync.yml` runs `scripts/sync-pr.sh` every Monday, which does this and opens a PR. A newer sync PR replaces an open older one. It skips the template repo and products that still have `.factory/TEMPLATE`.

- If anything fails, the job opens an issue **The template sync needs you** with the error and what to do. The issue closes by itself after the next good run.
- Enable **Settings → Actions → General → Allow GitHub Actions to create and approve pull requests** in each product repo, or the job cannot open the PR.
- A product made before `sync-pr.sh` existed keeps its old workflow file. After its next sync is merged, copy `.github/workflows/template-sync.yml` from the template once.

### 6. Check every pull request

`.github/workflows/factory-check.yml` runs shellcheck, `check.sh`, `test-check.sh` and `test-wt.sh all` on every pull request. In the template, `test-wt.sh all` also lets a scripted fake agent run the whole loop on a small sample product. It takes the `bash` and `git` commands from `docs/PROGRAM.md` and fails if one of them is missing, new or broken, so when you change a command there, change mode `loop` in `scripts/test-wt.sh` too. It costs no model calls and does not show how a real agent reads the text. New products get the file. The weekly sync does not copy `.github/`, so in an existing product merge the template sync first (it brings the scripts the check runs), then copy the file once by hand. On a sync PR, GitHub starts the check only after you press **Approve workflows to run**.

A failing check does not block a merge by itself. To make it binding, protect `main` in the repo's GitHub settings (**Settings → Branches** or **Rules**) and require the check named `check`. In a private repo this needs a paid GitHub plan.

## Layout

```
CLAUDE.md              agent rules + constraints
docs/ARCHITECTURE.md   system picture (<250 words)
docs/TASKS.md          atomic tasks, each with files + verify command
docs/TASKS-DONE.md     finished tasks, moved there by wt-done.sh
docs/PROGRAM.md        loop an agent runs unattended
docs/DECISIONS.md      architecture decision log
docs/GLOSSARY.md       project terms
.claude/agents/        researcher, architect, tester, implementer, qa, documenter, reviewer, deployer
.claude/skills/        triage, spec-writer, plan-tasks, bugfix-repro
scripts/check.sh       check the architecture and task files
scripts/wt-new.sh      create worktree + branch for a task
scripts/wt-review.sh   throwaway copy of a task for the reviewer
scripts/wt-done.sh     check, verify, merge, remove worktree
scripts/wt-drop.sh     discard a failed task worktree
scripts/test-wt.sh     offline tests for the scripts
scripts/test-check.sh  offline tests for check.sh
scripts/new-product.sh create a product repo from the template
scripts/sync-template.sh  merge template updates into a product
scripts/sync-pr.sh     weekly job: sync, then a PR or an issue
.factory/TEMPLATE      marker: still the template; new-project deletes .factory/
.factory/skills/       text of the account skills
.factory/base          products only: template commit of the last sync
.github/workflows/     factory-check: checks on each PR; template-sync: weekly sync PR
```

## Checking the template itself

```
bash scripts/check.sh                       # architecture under 250 words, task lines well formed
bash scripts/test-check.sh                  # tests for check.sh
bash scripts/test-wt.sh all                 # scripts, in throwaway repos
```

## Limits

- Verify commands must run where the agent runs. Hardware-in-the-loop checks (a board on a bench, a drone) need their own gate, such as a simulator or a manual task marked as such.
- `wt-done.sh` finds an open task by the line starting `- [ ] T<n>:` in `docs/TASKS.md`. Other task formats need that line added.
- No time budget per task yet; only the commands `wt-done.sh` runs have a limit.
- The attempt log is local to each checkout; it is not committed.

## Background

The rules and the loop borrow from Andrej Karpathy's coding-agent guidelines ([andrej-karpathy-skills](https://github.com/multica-ai/andrej-karpathy-skills)) and from the program.md and keep-only-what-passes loop in [autoresearch](https://github.com/karpathy/autoresearch).
