---
id: INT-20261205-01
date: 2026-12-05
source: Direct owner message in the Fablebook v0.12 closeout conversation
captured_by: Claude
context: Owner answer to the two open owner decisions listed at the v0.12 closeout (default bundle destination layout, Q39, and whether to widen the generic markup allowlist) and to Q38, whose recommendation was already applied.
---

# Follow the recommendations on the open bundle questions

> "Well, for those open questions, let's just follow your recommendations."

The recommendations in force when this was said, from the v0.12 closeout and `OPEN-QUESTIONS.md`:

- **Q39:** include the Book, Story and Scenario ids in the default bundle destination (`_build/fablebook/bundles/<book>/<story>/<scenario>`) so two Stories that share a Scenario id no longer collide.
- **Q38:** accept the Phase 13 plan departures from the discuss decisions (already applied).
- **Allowlist:** widen the generic markup allowlist for `form`, `textarea`, `details`, `summary` and `time`, keeping the existing dropping of unsafe attributes (hidden `_csrf_token` input values stay redacted), and name the rejected tag in the task's error message so a refused Scenario says why.

This authorizes those changes only. It does not widen scope beyond them, lift any gate, or authorize a release, tag push or deployment.
