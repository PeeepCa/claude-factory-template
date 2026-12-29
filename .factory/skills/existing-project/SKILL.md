---
name: "existing-project"
description: "Onboard an existing codebase by deriving docs/ARCHITECTURE.md, docs/TASKS.md, and a root CLAUDE.md with surgical-edit rules from the code itself, without asking for the goal or constraints. Use when the user says to onboard, document, or set up agent rules for an existing repo or project, or asks for the new-project files on code that already exists. Do not use for new projects built from scratch, and never modifies source files."
---

# Existing Project Onboarding

Produce three anchor files for a codebase that already exists. They give later sessions a fixed picture of what the system is, a verifiable list of open work, and edit rules. Everything is derived from the repo, because the user already has the code and should not have to re-describe it. Inferred facts can be wrong, so the output is a draft for approval, not a finished truth.

## Rules for this skill

- Create or overwrite only docs/ARCHITECTURE.md, docs/TASKS.md and CLAUDE.md, plus the factory files in Step 4. Do not modify any source, config or test file. If one of the three files already exists, read it first and keep its still-correct content instead of replacing it silently.
- State only what the repo shows. Mark anything inferred rather than observed with `(inferred)`, so the reviewer knows what to check.
- Do not ask for the goal or constraints. Ask only if the repo is empty or unreadable.

## Step 0: Survey (read-only)

Read, in this order, and stop when you have enough:
1. README, build files (Makefile, CMakeLists, platformio.ini, package.json, pyproject.toml, Cargo.toml) and CI config.
2. The directory tree to two levels, then the entry points (main, startup, top-level modules).
3. Existing tests and how they are run.
4. Constraint evidence: linker scripts and memory maps, dependency manifests, compiler flags, target hardware or runtime versions.
5. Open work: TODO/FIXME/HACK comments, failing or skipped tests, open issue notes in the docs.

## Step 1: docs/ARCHITECTURE.md (under 250 words)

Compact enough to re-read at the start of every session.

```
# Architecture

## Directory layout
<tree, one line per dir or key file with its purpose>

## Core components
- <component>: <single responsibility>

## Data flow
<input> -> <component> -> <component> -> <output>

## Constraints
- <constraint evidenced by the repo, e.g. no external deps (only stdlib in manifest), STM32F4 128 KB RAM (linker script)>
```

## Step 2: docs/TASKS.md

List only open work found in the survey: bugs, TODOs, missing tests, missing build or test harness. Each task is atomic and carries a deterministic verification condition that actually runs in this repo. Check that each verify command exists (the script, target or test file is real) before writing it. If the repo has no way to run tests, make the first task creating that harness.

```
# Tasks

- [ ] T1: <atomic task> | files: <every file it touches> | verify: `<exact command>` -> <expected result>
```

Order so each task depends only on completed ones. Tasks whose `files:` lists overlap run in sequence.

## Step 3: CLAUDE.md (repo root)

Copy Constraints from docs/ARCHITECTURE.md verbatim, and fill in the real build and test commands from the survey.

```
# Agent Directives

- Read docs/ARCHITECTURE.md and docs/TASKS.md before any change. Work on one task at a time, in order.
- For any non-trivial change, state the plan in 2-3 bullets with files affected. Wait for approval if anything is ambiguous.
- State assumptions and tradeoffs before coding. Do not hide confusion.
- Surgical edits only. Never rewrite working code, adjacent lines, or existing comments.
- Implement the absolute minimum code to satisfy the current task.
- No speculative abstractions or defensive helper functions.
- Always create or run a failing test before applying a bug fix. Never guess fixes.
- A task is done only when its verify command passes and `wt-done.sh` has merged it; the script ticks it.
- To work through the task list, follow docs/PROGRAM.md. It starts the agents in .claude/agents/; this file asks you to use them.

## Commands
- Build: `<command>`
- Test: `<command>`
- Run: `<one command that starts the whole app, used by the qa agent; if none exists, add a task to create it>`

## Project Constraints
<copied from docs/ARCHITECTURE.md>
```

Under Project Constraints, keep the factory template's process constraints (task IDs, worktrees, task-line format, git identity, TASKS.md only on main, verify commands protected) above the repo's own, in both files.

## Step 4: Factory files

Copy `scripts/`, `.claude/agents/`, `.claude/skills/`, `.github/workflows/`, `docs/PROGRAM.md`, `docs/DECISIONS.md` and `docs/GLOSSARY.md` from PeeepCa/claude-factory-template, and add `attempts.tsv` to `.gitignore`. Skip any file the repo already has and list it. Run `bash scripts/check.sh`.

## Finish

List the three files with one line each, plus the items marked `(inferred)` that the user should confirm. Then stop and wait for approval, unless the start-factory skill is running this one: it asks about the inferred facts and gets the one approval.
