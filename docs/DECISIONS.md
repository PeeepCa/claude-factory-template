# Decisions

One line per architecture decision, newest last, written by the architect on main:

`- D<n> (<date>): <decision> | why: <reason> | tasks: T<n>, ...`
- D1 (2026-12-11): scripts/new-product.sh may use `gh`, the only exception to "bash and git only"; every other script stays bash and git | why: creating a GitHub repo needs the API, and Claude threads only allow it through `gh api` | tasks: T26, T31
- D2 (2026-12-11): one account skill, start-factory, is the front door: it routes an idea to new-project and an existing repo to existing-project, pauses for plan approval, then runs docs/PROGRAM.md to one PR; the two skills stay as its steps | why: one entry point without duplicating the scaffold rules | tasks: T31
- D3 (2026-12-29): the merge gate lives in scripts/wt-done.sh and in a GitHub check, not in Claude Code hooks | why: cloud threads of a Claude project do not load hooks from a repo's .claude/settings.json | tasks: T33, T35
- D4 (2026-12-29): wt-done.sh runs the `Test:` command of CLAUDE.md on the merged result, besides the task's own verify | why: two tasks with separate files can each pass and still break main together | tasks: T33
- D5 (2026-12-29): worktrees live in `../wt/<repo folder>/T<n>` | why: with a shared `../wt/`, one product's check ran in another product's code and passed | tasks: T37
- D6 (2026-12-29): wt-done.sh ticks the task and moves it to docs/TASKS-DONE.md in a commit on top of the tested one, built outside any worktree, so work and tick reach main in one merge; an id is never reused | why: a merged task without a tick can run twice, and finished tasks were 97% of the list every agent reads | tasks: T38
- D7 (2026-12-29): all open questions go to the human in one message before the spec, and the human approves spec and plan together, once; the approval is written as an `Approved:` line in docs/TASKS.md, and a deploy needs its own go-ahead | why: one idea could hit eight stops, and an agent started by the main thread cannot ask the human | tasks: T39, T40
- D8 (2026-12-29): the text of the account skills is kept in .factory/skills/; the copy saved in the Claude account is the one that runs | why: they had no history and drifted from the template, and start-factory must work before any repo is attached | tasks: T40
- D9 (2026-12-29): the template sync is a three-way merge from the last synced template commit, kept in .factory/base; a file the product deleted stays deleted, a real clash stops the sync | why: copying over the files lost a product's own edits and brought back agents it had deleted | tasks: T41
- D10 (2026-12-29): scripts/sync-pr.sh may use `gh` too, and only runs in GitHub Actions; the workflow file only calls it | why: the weekly job may not change workflow files, so logic in the workflow never reaches existing products, and a script can be tested offline | tasks: T42
