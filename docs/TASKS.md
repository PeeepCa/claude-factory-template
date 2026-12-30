# Tasks

Approved: T37 to T40 (2026-12-29, Josef: "We can continue with improvements from the report")
Approved: T41 to T42 (2026-12-29, Josef chose "Row 13: repair the template sync")
Approved: T43 to T46 (2026-12-30, Josef: "Can we implement also those points?", rows 8, 11, 12 and 14 of the report)

- [ ] T46: a scripted fake agent runs the whole loop on a sample project in every template PR, with the commands taken from docs/PROGRAM.md, so that the program and the scripts cannot drift apart; the program says how a new container picks up the work | files: scripts/test-wt.sh, docs/PROGRAM.md, README.md | verify: `bash scripts/test-wt.sh loop && grep -q "product loop" scripts/test-wt.sh && grep -q "fake agent" README.md && bash scripts/check.sh` -> exit 0
