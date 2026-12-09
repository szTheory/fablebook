---
id: INT-20261209-02
date: 2026-12-09
source: Direct owner message in the Fablebook /gsd-autonomous v0.15 conversation
captured_by: Claude
context: Sent while PR #148 (LiveView 1.2.16 lock bump) was in hosted CI, after a stale dependency-boundary gate had blocked every lock change.
---

# Take low-hanging CI speed-ups and blocker removals

> "btw if u see low hanging fruit to optimize CI like removing blockers make it faster etc... go for it plz"

Standing direction: take low-hanging CI speed-ups and blocker removals when seen, with measured before and after timings recorded in `.planning/CI-PERFORMANCE.md` and no gate lowered or coverage dropped. `.github/**` changes stay out of any PR that edits `test/contract/**` (ADR 0021). This does not authorize a release, tag, publish or deployment.
