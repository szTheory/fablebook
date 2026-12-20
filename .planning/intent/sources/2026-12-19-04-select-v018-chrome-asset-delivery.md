---
id: INT-20261219-04
date: 2026-12-19
source: Owner answer to a /gsd-new-milestone question in the Fablebook conversation
captured_by: Claude
context: After v0.17 closed, four read-only lenses (implementation reality, product sequencing, verification/CI, adversarial) were fanned out per MILESTONE-START-RESEARCH.md. They found that Fablebook ships no browser assets at all: the workbench chrome CSS lives only in hosts/operator, hosts/vanilla defines none of it, and the three hooks exist only as hand copies, while ADR 0005, ADR 0013 and CLAUDE.md already decide committed priv/static chrome assets. The recommendation reordered the recorded directional next step (Placement and Static Render) in favour of building that delivery layer first.
---

# Select v0.18 Chrome Asset Delivery

> Which milestone should v0.18 be? → "Chrome Asset Delivery (Recommended)"

The owner selected v0.18 Chrome Asset Delivery: ship the UI catalog's chrome CSS and the three canvas hooks from the package as committed `priv/static` assets, serve them digest-addressed with a drift check, wire `csp_nonce_assign_key`, and prove on `hosts/vanilla` in the existing e2e lane that a fresh host renders a styled UI catalog with all hooks mounted and no console errors. Placement and Static Render (CTAIN-05) stays the next directional milestone after the delivery channel exists.

This entry grants no release, tag, publish, version, deploy or visual-baseline authority, lowers no gate, and does not touch release PR #21 or issue #89. It records a resequencing of the directional outlook, not a reinterpretation of any verbatim instruction.
