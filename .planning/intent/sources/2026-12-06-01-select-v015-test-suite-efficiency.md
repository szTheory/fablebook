---
id: INT-20261206-01
date: 2026-12-06
source: Owner answers to two /gsd-new-milestone questions in the Fablebook conversation
captured_by: Claude
context: At v0.15 start Claude recommended three scopes and asked what to do with two untracked, unowned phase directories left from earlier guard-evidence work.
---

# Select v0.15 test-suite efficiency and archive untracked phases 03 and 04

> Which bounded scope should v0.15 take? → "Test-suite efficiency (Recommended)"

> What should happen to the untracked .planning/phases/03-* and 04-* directories? → "Archive, keep out of git (Recommended)"

The owner selected the test-suite efficiency scope for v0.15: replace the two wall-clock assertions with deterministic proxies (ADR 0015), memoize `verify_receipt_lines!`, add a fast lint job, and trim low-value tests using mutation and property evidence (judgment latitude per INT-20261205-07). Canvas containment stays deferred behind Q8 and Q23.

The untracked phase 03 and 04 directories were moved, not deleted, to `~/fablebook-recovery/2026-12-06-untracked-phases/` outside the repository.

This entry grants no release, tag, publish, version or deploy authority.
