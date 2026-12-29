# Glossary

One line per project term, so agents and humans use the same words:

`- <term>: <meaning in this project>`
- product: a repo made from this template to build one piece of software; it has no `.factory/TEMPLATE` once scaffolded
- template-owned files: `scripts/`, `.claude/` and `docs/PROGRAM.md`; sync-template.sh overwrites them in products
- start-factory: the account skill that takes an idea or repo through triage, spec, plan, approval and the PROGRAM.md loop to one PR
- account skill: a skill saved in the Claude account, so it works before any repo is attached; its text is kept in `.factory/skills/`
- main thread: the Claude session that follows docs/PROGRAM.md, starts the agents and is the only one that talks to the human (also: orchestrator)
