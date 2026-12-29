# Decisions

One line per architecture decision, newest last, written by the architect on main:

`- D<n> (<date>): <decision> | why: <reason> | tasks: T<n>, ...`
- D1 (2026-12-11): scripts/new-product.sh may use `gh`, the only exception to "bash and git only"; every other script stays bash and git | why: creating a GitHub repo needs the API, and Claude threads only allow it through `gh api` | tasks: T26, T31
- D2 (2026-12-11): one account skill, start-factory, is the front door: it routes an idea to new-project and an existing repo to existing-project, pauses for plan approval, then runs docs/PROGRAM.md to one PR; the two skills stay as its steps | why: one entry point without duplicating the scaffold rules | tasks: T31
