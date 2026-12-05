---
id: INT-20261205-04
date: 2026-12-05
source: Direct owner messages in the Fablebook Phase 14 execution conversation
captured_by: Claude
context: During v0.13 Phase 14 execution a CI efficiency fan-out found the test suite, mainly one 20,202-line tier-sweep module, dominates the 10 to 14.5 minute critical path. The owner then said how to sequence the follow-on work and asked for lessons learned.
---

# Finish v0.13, then a proper new milestone run autonomously

> "All right, just let me know when to run that. And also, if we can do GSD autonomous, I'd like to do that as well."

> "Yeah, basically, I just want to follow the opengsd workflow. And after we close out the milestone, then I want to do a proper new milestone. And then I'll do that new milestone as autonomous. But we just need to finish out this existing one. And then also, obviously, the lessons learned. It seems like we kind of got stuck on some stuff here."

The owner wants v0.13 Fresh-Host Consumer Proof finished and closed out through the OpenGSD workflow first (audit, complete, cleanup, learnings). After that, a proper new milestone is started with `/gsd-new-milestone`, and that milestone is run with `/gsd-autonomous`. The CI critical-path candidate from the 2026-12-05 CI efficiency fan-out (tier-sweep memoization, then a module split and a partition matrix as separate ADR 0021 PRs) is a recommendation for that new milestone, not an activated scope, and nothing in it starts before the new-milestone step. Lessons learned are extracted at closeout. This entry grants no release, tag push, Hex publish, version bump or deployment authority, and lowers no gate.
