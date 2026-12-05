---
id: INT-20261205-03
date: 2026-12-05
source: Direct owner message in the Fablebook new-milestone conversation
captured_by: Claude
context: After the v0.13 milestone start merged (PR #131), the owner asked whether the milestone was fanned out and game planned properly, and said they want to run it GSD autonomous.
---

# Run v0.13 GSD autonomous

> "Because I want to make sure that we've fanned out and game planned our milestone properly here. And then I want to run it GSD autonomous."

The owner authorizes `/gsd-autonomous` for v0.13 Fresh-Host Consumer Proof (global Phase 14) only: discuss, plan, execute, verify, review, delivery through merged green PRs, audit and closeout. It does not authorize a release, tag push, Hex publish, version bump, deployment, merging release PR #21, or any other milestone. Existing gates, ADR 0021, the inherited stops and the standing rule that green required CI on the exact reviewed head is enough to squash-merge remain in force.
