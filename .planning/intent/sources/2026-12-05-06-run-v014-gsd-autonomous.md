---
id: INT-20261205-06
date: 2026-12-05
source: Direct owner message in the Fablebook new-milestone conversation
captured_by: Claude
context: After the v0.14 milestone start was approved and PR #137 was opened, the owner asked to be told when it merged and then to run the milestone autonomously. PR #137 merged on green exact-head CI as 18ed5d8.
---

# Run v0.14 GSD autonomous

> "OK, yeah, let me know when that happens and then we can do as much of that possible autonomously."

The owner authorizes `/gsd-autonomous --from 15 --to 17` for v0.14 CI Critical Path (global Phases 15 to 17) only: discuss, plan, execute, verify, review, delivery through merged green PRs, audit and closeout, as far as the gates allow. It does not authorize a release, tag push, Hex publish, version bump, deployment, merging release PR #21, clearing issue #89, or any other milestone. Existing gates, ADR 0021, the inherited stops, the no-lowered-gate rule and the standing rule that green required CI on the exact reviewed head is enough to squash-merge remain in force. A real scope change, an owner gate or a measurement that contradicts the recorded hypothesis stops the run for the owner.
