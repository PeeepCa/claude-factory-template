# Tasks

Approved: T37 to T40 (2026-12-29, Josef: "We can continue with improvements from the report")
Approved: T41 to T42 (2026-12-29, Josef chose "Row 13: repair the template sync")

- [ ] T42: the weekly job calls the new scripts/sync-pr.sh, which opens a missing PR for a branch that is already pushed, closes older sync PRs when it opens a newer one, and on any failure opens or updates one issue that says what is wrong, and closes it after a good run | files: scripts/sync-pr.sh, .github/workflows/template-sync.yml, .github/workflows/factory-check.yml, scripts/test-wt.sh, README.md, docs/ARCHITECTURE.md | verify: `bash scripts/test-wt.sh syncpr && bash scripts/test-wt.sh sync && grep -q 'bash scripts/sync-pr.sh' .github/workflows/template-sync.yml && grep -q 'issues: write' .github/workflows/template-sync.yml && grep -q 'sync-pr' .github/workflows/factory-check.yml && grep -q 'sync-pr.sh' README.md && bash scripts/check.sh` -> prints PASS twice, exit 0
