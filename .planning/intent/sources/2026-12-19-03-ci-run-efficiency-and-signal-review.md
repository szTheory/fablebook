---
id: INT-20261219-03
date: 2026-12-19
source: Owner message in the Fablebook v0.17 session (CI feedback)
captured_by: claude
context: Owner added a standing CI-feedback duty. Whenever CI/CD is running, inspect it for bottlenecks, low-hanging efficiency wins, tests that are no longer needed or low value, and ways to surface errors earlier in the run. Record the takeaways durably, either by fixing them immediately or by planting them as GSD seeds/todos for later. Also scan other actively developed projects under ~/projects for what worked and did not work in their CI, and crib anything applicable. This extends the CI-efficiency duty in INT-20261219-02 and .planning/CI-PERFORMANCE.md; it does not authorize removing a required gate or weakening coverage.
---

# Owner direction: treat every CI run as an efficiency and signal review

> "Okay, so just whenever CI CD is running, just identify if there's anything like. I want you to remember this, by the way. Whenever CI is running, check for like if there's any bottlenecks, low hanging fruit to make it more efficient, tests that are sort of like not needed anymore or low value that you can remove, ways we can get signal back faster from if there's errors, we should surface them earlier on in the run, et cetera."

> "btw I hope you're remembering all of these takeaways, lessons learned durably as well, either fixing them immediately or remembering them in adopt planning as gsd seeds planted, GSD to dos to follow up on later naturally."

> "you can also scan with subagents other emulators in ~/projects that have a lot of recent development and releases and figure out what has worked and didnt work for them and crib whatever takeaways might help here too if applicable"

Default: on every CI or release run, review (1) queue and critical-path time, (2) duplicated or avoidable setup work, (3) tests that no longer protect recurring behavior or have gone low-value, (4) whether failures surface as early as they can, and (5) whether the lane ordering gives the fastest useful red. Fix what is safe immediately; record the rest as a GSD seed or todo with its evidence and a named follow-up. Preserve every required gate, coverage floor and security check. Cross-project CI lessons from `~/projects` are advisory input, never a reason to copy another project's gate or toolchain.

This entry extends INT-20261219-02's CI-speed review and `.planning/CI-PERFORMANCE.md`. It does not authorize deleting a required check, lowering coverage, skipping a lane, or publishing anything.
