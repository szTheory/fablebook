---
phase: 12-controls-and-url-state
reviewed: 2026-12-04T21:28:47Z
depth: standard
files_reviewed: 17
files_reviewed_list:
  - .github/workflows/ci.yml
  - docs/adr/README.md
  - docs/adr/0029-security-property-and-mutation-test-dependencies.md
  - hosts/operator/priv/static/assets/app.css
  - hosts/operator/test/fixtures/manifest/index.json
  - hosts/operator/test/operator_host_test.exs
  - hosts/operator/test/controls_security_test.exs
  - lib/fablebook/controls/cast.ex
  - lib/fablebook/controls/draft_scenario.ex
  - lib/fablebook/url_state.ex
  - mix.exs
  - mix.floor.lock
  - mix.lock
  - test/contract/controls_security_test.exs
  - test/fablebook/controls/security_boundary_test.exs
  - test/mutation_floor.exs
  - test/support/sweep_evidence.ex
findings:
  critical: 0
  warning: 0
  info: 0
  total: 0
  necessity: 0
status: clean
---

# Phase 12: Code Review Report

**Reviewed:** 2026-12-04T21:28:47Z
**Depth:** standard
**Files Reviewed:** 17
**Status:** clean

## Summary

The control, URL parsing, test-only dependency, and mutation-runner changes are scoped and preserve the existing security boundaries. Follow-up review confirmed the weekly schedule starts the nightly job and runs the Muex floor, while the daily schedule skips that step. The phase's recorded Canvas media decision and wider delivery stops remain intact.

## Narrative Findings (AI reviewer)

No open findings remain.

### CR-01 (BLOCKER, resolved): Weekly mutation floor never ran

**File:** `.github/workflows/ci.yml:161-163,189`
**Resolution:** The `nightly` condition now includes `23 5 * * 1`. The weekly run enters the job and runs the Muex mutation floor; the daily `17 3 * * *` run enters the job but skips that step. Manual dispatch and release-please behavior remain available, and ordinary pull requests remain excluded.
**Verification:** Confirmed the workflow cron declarations match the job and step conditions. The focused CI shape test passed (71 assertions), the parent reports the focused security/evidence/CI-shape suite passed (82 assertions), and local actionlint passed with the repository's existing `queue` compatibility ignore.

---

_Reviewed: 2026-12-04T21:28:47Z_
_Reviewer: the agent (gsd-code-reviewer)_
_Depth: standard_
