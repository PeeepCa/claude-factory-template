---
name: "new-project"
description: "Scaffold a new project before any production code: docs/ARCHITECTURE.md, docs/TASKS.md, and a root CLAUDE.md with surgical-edit rules. Use when the user starts a new multi-file project or asks to build a system from scratch. Do not use for quick scripts, single-file edits, or changes to an existing codebase."
---

# New Project Protocol

Scaffold three files before any production code exists. They give every later session a fixed anchor (what the system is), a verifiable roadmap (what is done and how to prove it), and a rule file (how edits are made). Without them, agents drift into speculative abstractions and unverifiable "done" claims.

## Step 0: Start from the factory template

Every project starts from PeeepCa/claude-factory-template, which holds the agents, skills, worktree scripts and docs/PROGRAM.md loop.

- If PeeepCa/<name> already exists with `docs/PROGRAM.md`, without `.factory/TEMPLATE`, and its docs describe the product, it is already scaffolded: read its CLAUDE.md and docs/, skip this skill and follow docs/PROGRAM.md. If it has commits but no `docs/PROGRAM.md`, it is not a factory repo: use the existing-project skill.
- Otherwise attach the template with add_repo (read) and clone it, then run `bash <template clone>/scripts/new-product.sh <name>` from the folder the product should sit next to. It creates private PeeepCa/<name> from the template (or an empty repo plus a copy of the template files), clones it and prints its path. It is safe to rerun.
- In a Claude project thread, attach PeeepCa/<name> with add_repo (push) before reading or writing it. If new-product.sh exits 2 (created but not clonable yet), attach it and rerun the script.
- If creating the repo is refused altogether, ask the user to press "Use this template" on GitHub with that name, then rerun the script.
- The template's docs/ARCHITECTURE.md, docs/TASKS.md and README describe the template itself; replace them in the steps below. In docs/TASKS.md that means every task and `Approved:` line: the product's tasks start at T1. docs/TASKS-DONE.md holds the template's finished tasks: delete it now, or `check.sh` refuses the new T1.
- For a rough idea, run the spec-writer skill first. The user approves the spec together with the three files.

## Before starting

Confirm you have the project goal and the hard constraints: allowed dependencies, memory limits, target hardware or runtime, language. If any are missing, ask for them in one short message and wait. Do not guess constraints; they drive every later decision.

Do not write production code until all three files exist and the user has approved them.

If the start-factory skill is running this one, it asks the questions and gets the approval: do not stop for either here.

## Step 1: docs/ARCHITECTURE.md

Keep it under 250 words. Compactness is the point: it must be cheap enough to re-read at the start of every session.

Use this template:

```
# Architecture

## Directory layout
<tree, one line per file or dir with a short purpose>

## Core components
- <component>: <single responsibility>

## Data flow
<input> -> <component> -> <component> -> <output>

## Constraints
- <explicit technical constraint, e.g. zero external dependencies, <64 KB RAM, Python 3.11 only>
```

## Step 2: docs/TASKS.md

Break the implementation into atomic, sequential milestones. Each task must be small enough to finish in one focused change, and must declare a deterministic verification condition: an exact test command, an assertion, or a linter check with an expected result. A task without a command that can pass or fail is not a task yet; rewrite it.

Use this template:

```
# Tasks

- [ ] T1: <atomic task> | files: <every file it touches> | verify: `<exact command>` -> <expected result>
- [ ] T2: <atomic task> | files: <every file it touches> | verify: `<exact command>` -> <expected result>
```

Order tasks so each builds only on completed ones. Put the project skeleton and the test harness first, so every later task can be verified. Tasks whose `files:` lists overlap run in sequence. Use the plan-tasks skill for this step, then run `bash scripts/check.sh`.

## Step 3: CLAUDE.md (repo root)

Generate this file from the template below. Copy the Constraints section from docs/ARCHITECTURE.md verbatim so the rules and the architecture cannot disagree.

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
- Run: `<one command that starts the whole app, used by the qa agent>`
- Test: `<command>`

## Project Constraints
<copied from docs/ARCHITECTURE.md>
```

If the project has no run command yet, make creating one an early task in docs/TASKS.md.

Keep the template's process constraints (task IDs, worktrees, task-line format, git identity, TASKS.md only on main, verify commands protected) and add the project's own below them, in both files.

## Finish

Delete `.factory/` in the same commit as the three files, on local main. Without `.factory/TEMPLATE` the repo counts as scaffolded.

List the three created files with one line each, then stop and wait for the user's approval. The user is the architect and this is their gate. Once they approve, with or without changes, apply the changes, add the `Approved:` line to docs/TASKS.md as docs/PROGRAM.md says, and start docs/PROGRAM.md in the same thread without waiting for a separate trigger, unless they say to hold. The PR at the end of the loop is the next human gate.
