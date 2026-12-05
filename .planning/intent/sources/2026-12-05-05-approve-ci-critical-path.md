---
id: INT-20261205-05
date: 2026-12-05
source: Direct owner selection in the Fablebook new-milestone conversation
captured_by: Claude
context: Selects the bounded milestone after v0.13 closeout, from the recommendation presented at milestone start. The offered options were CI Critical Path, CI Critical Path without a timeout change, and Canvas containment (blocked on Q8 and Q23).
---

# Owner selection of CI Critical Path

> "CI Critical Path (Recommended)"

The owner selects the recommended bounded **CI Critical Path** milestone, v0.14, as global Phases 15 to 17, following INT-20261205-04 ("after we close out the milestone, then I want to do a proper new milestone. And then I'll do that new milestone as autonomous"). The option offered described it as: "Phases 15-17: memoize tier-sweep, split the test module, add the partition matrix and fix floor-timeout headroom. No gate lowered, no release, no new dependency."

This activates the recommendation in the [CI efficiency fan-out](../../research/2026-12-05-ci-efficiency-fanout.md). It does not select Canvas containment, which stays blocked on Q8 and Q23. It grants no release, tag push, Hex publish, version bump or deployment authority, and lowers no gate. `/gsd-autonomous` for this milestone is a separate owner request and is not granted here.
