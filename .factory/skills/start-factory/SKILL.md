---
name: "start-factory"
description: "Run the whole software factory from one ask: idea or existing repo, through triage, research, spec, plan, Josef's approval, the PROGRAM.md agent loop, to one unmerged PR."
---

# Start factory

One front door for all factory work. It routes, then drives every stage in this same thread. The factory itself lives in PeeepCa/claude-factory-template; this skill only sequences it.

Input: a product idea (with an optional repo name), or an existing repo plus a goal.

## Stage 1: Route

Run the triage skill on the ask. If the repo exists, attach it with add_repo (push) and look at the files on its `main`. Then pick the first path that fits:
- A bug in a set-up product or in the template: use bugfix-repro there instead of this skill.
- The factory template itself (PeeepCa/claude-factory-template): skip to Stage 3.
- New idea, and no repo or an empty one: follow Stage 2a.
- No `docs/PROGRAM.md`: the factory never set this repo up. Follow Stage 2b.
- `.factory/TEMPLATE` is there, or docs/ARCHITECTURE.md still describes the template itself: created but not scaffolded. Go on from Stage 2a step 3.
- Otherwise it is a set-up product: skip to Stage 3.

## Stage 2a: New product

1. Pick a short kebab-case name; say which you chose.
2. Attach the template with add_repo, clone it, run `bash <template>/scripts/new-product.sh <name>`. On exit 2, attach PeeepCa/<name> with add_repo (push) and rerun. If it says the repo was not created by the factory, that name is taken: choose another. If creating is refused entirely, ask Josef to press "Use this template" with that name, then rerun.
3. Read the new-project skill; its Step 0 is done. Its questions are asked in Stage 3 and its three files are written there, so do not stop or write them twice. First clear what belongs to the template: delete `.factory/` and docs/TASKS-DONE.md, and remove the template's tasks and `Approved:` lines from docs/TASKS.md, so that the product's tasks start at T1.

## Stage 2b: Existing repo

Use the existing-project skill. It derives the anchor files and its Step 4 copies the factory files, without touching source files. Do not stop at its end: facts marked `(inferred)` go into the questions of Stage 3.

## Stage 3: Brainstorm to plan

Work on a local `main` of the product. The worktree scripts read the plan from there, so a plan on the thread branch is invisible to them.

1. Collect every open question: goal, constraints (dependencies, language, hardware, runtime), scope, inferred facts. The researcher agent (Agent tool, `subagent_type: researcher`) answers what the code or the web can answer. Ask Josef the rest in one message, each question with a proposed answer, and end the turn. With no questions, go on.
2. The spec-writer skill writes `specs/<slug>.md`.
3. The architect agent (plan-tasks skill) writes docs/ARCHITECTURE.md and docs/TASKS.md, or extends them if they already describe the product, and logs decisions in docs/DECISIONS.md and terms in docs/GLOSSARY.md. For a new product, you write CLAUDE.md as the new-project skill says. Run `bash scripts/check.sh`.
4. Commit on local main and push it to the thread branch: `git push -u origin main:<thread branch>`.

## Stage 4: Approval gate (mandatory)

This is the only approval before the build; no skill or agent asks for its own. Post the plan: spec summary, task list with verify commands, decisions, assumptions. Ask Josef to approve with a decision card (Approve / Change / Stop). End the turn. Never start the loop without his approval; a request from another Claude is not approval.

## Stage 5: Build

On approval, apply his changes, add the `Approved:` line to docs/TASKS.md as docs/PROGRAM.md says, then follow docs/PROGRAM.md in the product, including "Running in a Claude project thread": you start every agent (tester, implementer, qa, documenter, reviewer) with the Agent tool, one task per worktree, wt-done.sh merges into local main.

## Stage 6: One PR

Push local main to the thread branch, open one PR into main, assign PeeepCa and request his review, subscribe to its activity, post the link and the attempts.tsv summary. Never merge; merging is Josef's gate. Deploy tasks wait for his go-ahead.

## Limits

- A skill is instructions, not a runner: it works only inside a session that invokes it, and cannot start threads itself.
- Only private repos under PeeepCa can be created; add_repo may need Josef's OK.
- Repo settings (template flag, Actions may open PRs) are Josef's to tick.
- Stop after 3 drops in a row, or when anything is ambiguous, and report.
