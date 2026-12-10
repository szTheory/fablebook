---
id: INT-20261209-04
date: 2026-12-09
source: Owner answer to a /gsd-new-milestone question in the Fablebook conversation
captured_by: Claude
context: After v0.15 closed, Claude fanned out four read-only lenses (Canvas readiness, CI and release state, adopter DX, adversarial security and verification) and recommended Canvas containment as a no-browser core slice, adopting the recommended answers to Q8 and Q23.
---

# Select v0.16 Canvas containment and adopt the Q8 and Q23 recommended answers

> Which scope should v0.16 take, and do you adopt the recommended Q8 (per-tile lazy iframes) and Q23 (drop the sandbox claim) answers? → "Canvas containment + Q8/Q23 (Recommended)"

The owner selected v0.16 Canvas Containment as the no-browser core slice (about three to five plans, global Phase 22) and adopted both recommended answers: Q8, per-tile native-lazy iframes by default (stacking one document only for Primitive and Pattern after a passing spike, ADR 0003 reversal trigger kept), and Q23, `sandbox` is no longer listed as a security control.

This entry grants no release, tag, publish, version, deploy or browser-lane authority, and it does not touch release PR #21 or issue #89.
