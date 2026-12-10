---
id: INT-20261210-01
date: 2026-12-10
source: Owner answer to a /gsd-new-milestone question in the Fablebook conversation
captured_by: Claude
context: After v0.16 closed, Claude fanned out three read-only lenses (browser-lane feasibility, Placement and Workbench slice, gates and stops) and recommended Canvas Browser Fidelity over Placement and Static Render, a real-host Doctor core, and debt cleanup.
---

# Select v0.17 Canvas Browser Fidelity

> Which milestone should v0.17 be? → "Canvas Browser Fidelity (Recommended)"

The owner selected v0.17 Canvas Browser Fidelity: a `ci.yml` headroom refactor and runner decision first, then one gated e2e job that proves on `hosts/vanilla` the rows v0.16 left `not-run` (rendered-iframe fidelity, DOM isolation, navigation interception, the canvas hook). Placement and Static Render (CTAIN-05) follows as the next directional milestone.

This entry grants no release, tag, publish, version, deploy or visual-baseline authority, lowers no gate, and does not touch release PR #21 or issue #89.
