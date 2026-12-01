# Architecture

## Directory layout
```
CLAUDE.md              agent rules + constraints
docs/ARCHITECTURE.md   system picture (<250 words)
docs/TASKS.md          atomic tasks, each with files + verify command
docs/PROGRAM.md        loop an agent runs unattended
.claude/agents/        architect, implementer, reviewer (reviewer read-only)
.claude/skills/        spec-writer, plan-tasks, bugfix-repro
scripts/check.sh       template self-check
scripts/wt-new.sh      create worktree + branch for a task
scripts/wt-done.sh     verify, merge, remove worktree
scripts/wt-drop.sh     discard a failed task worktree
scripts/test-wt.sh     offline tests for the worktree scripts
```

## Core components
- Rules (CLAUDE.md): the directives every agent follows.
- Task list: single source of truth for state; edited only on main.
- Agents: narrow roles; the reviewer cannot edit.
- Skills: repeatable procedures (spec, plan, bugfix).
- Worktree scripts: one task = one worktree = one branch `task/<id>`.

## Data flow
idea -> spec-writer -> plan-tasks (user approves) -> wt-new -> implementer
-> verify command -> reviewer -> wt-done -> main

## Constraints
- Bash and git only; no other dependencies.
- Git 2.5+ (worktrees).
- Task IDs are `T<n>`; branches are `task/T<n>`; worktrees live in `../wt/`.
- Task lines read `- [ ] T<n>: <task> | files: <paths> | verify: `<cmd>` -> <expected>`; `wt-done.sh` finds them by `T<n>:`.
- Git `user.name` and `user.email` must be set (`wt-done.sh` makes a merge commit).
- Tasks whose `files:` lists overlap never run in parallel.
- docs/TASKS.md is edited only on main.
- Implementers never edit verify commands or their tests unless the task says so.
- Project-specific constraints are added per project, never in the template.
