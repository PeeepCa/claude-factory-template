# Tasks

Approved: T37 to T40 (2026-12-29, Josef: "We can continue with improvements from the report")
Approved: T41 to T42 (2026-12-29, Josef chose "Row 13: repair the template sync")
Approved: T43 to T46 (2026-12-30, Josef: "Can we implement also those points?", rows 8, 11, 12 and 14 of the report)

- [ ] T45: the reviewer works in a throwaway copy: scripts/wt-review.sh makes a clone of the task branch and main without a remote, wt-done.sh and wt-drop.sh delete it | files: scripts/wt-review.sh, scripts/wt-done.sh, scripts/wt-drop.sh, scripts/test-wt.sh, docs/PROGRAM.md, .claude/agents/reviewer.md, .github/workflows/factory-check.yml, README.md, docs/ARCHITECTURE.md | verify: `bash scripts/test-wt.sh review && grep -q "bash scripts/wt-review.sh T<n>" docs/PROGRAM.md && grep -q "<id>-review" .claude/agents/reviewer.md && grep -q "wt-review" .github/workflows/factory-check.yml && grep -q "wt-review.sh" README.md && bash scripts/check.sh` -> exit 0
- [ ] T46: a scripted fake agent runs the whole loop on a sample project in every template PR, with the commands taken from docs/PROGRAM.md, so that the program and the scripts cannot drift apart; the program says how a new container picks up the work | files: scripts/test-wt.sh, docs/PROGRAM.md, README.md | verify: `bash scripts/test-wt.sh loop && grep -q "product loop" scripts/test-wt.sh && grep -q "fake agent" README.md && bash scripts/check.sh` -> exit 0
