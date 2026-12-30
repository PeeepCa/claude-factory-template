# Glossary

One line per project term, so agents and humans use the same words:

`- <term>: <meaning in this project>`
- product: a repo made from this template to build one piece of software; it has no `.factory/TEMPLATE` once scaffolded
- template-owned files: `scripts/`, `.claude/` and `docs/PROGRAM.md`; sync-template.sh merges template changes into them
- start-factory: the account skill that takes an idea or repo through triage, spec, plan, approval and the PROGRAM.md loop to one PR
- account skill: a skill saved in the Claude account, so it works before any repo is attached; its text is kept in `.factory/skills/`
- main thread: the Claude session that follows docs/PROGRAM.md, starts the agents and is the only one that talks to the human (also: orchestrator)
- base: the template commit a product was last synced from, in `.factory/base`; the next sync brings only what changed after it
- small task: a task marked `(small)` in the plan because it is one simple, low-risk change; it skips the tester, qa and the documenter
- acceptance run: qa runs every acceptance check of the specs on the real app, on a clean checkout of main, after the last task and before the PR
