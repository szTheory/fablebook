---
id: INT-20261204-06
date: 2026-12-04
source: Direct owner message in this Codex session
captured_by: Codex
context: Reaffirms automation-first verification, one-off local checks, recurring-value CI, measured CI/CD efficiency, early consistency checks, and scoped resource cleanup; asks that this remain the default so the owner is only handed irreducible checks.
---

# Owner direction: automate useful verification by default

> “goal is 0 human verificaiton/uat required.”
>
> “as soon as possible, start automating everything as possible so that only the absolutely necessary is handed off to me.”
>
> “Only CI if those requirements. Current value.”
>
> “always whenever a CI run is happening or done evaluate low hanging fruit to make it more efficient in terms of speed/iteration time/github actions dont mess up its quality”
>
> “if applicable in designs consider adding/running cheap consistency checks before the long test/process/suite”
>
> “if/when u use docker that u always clean up after urself when ur done with old images/volumes... and that they all have names that make them easily identifiable with the project work”
>
> “Everything doesn't have to be in the CI. Only CI if those requirements. Current value.”

For every GSD verification, automate each objective criterion with the cheapest useful evidence available, including a bounded search for compatible local browser runners before asking for a rendered UI check. Use throwaway local verification for one-off questions; add recurring CI only when its expected protection justifies its maintenance and runtime. Run cheap consistency checks before expensive work. Hand off only irreducible visual judgment, inaccessible authority, or a real owner decision, and record the exact remaining limitation. Do not repeat a failed runner unchanged; try a materially different available route when it can provide new evidence, then preserve the failure result and stop.

After each CI or release/CD run, review measured critical-path time and record a safe improvement or why none is justified. Use local `act` only when the environment can reproduce the affected workflow, preserving existing no-retry stops. Name and track task-owned Docker resources and remove only those resources after use.

This reaffirms and clarifies [INT-20261120-13](2026-11-20-13-automated-verification-and-resource-hygiene.md), [INT-20261125-08](2026-11-25-08-ci-cd-efficiency-and-resource-hygiene.md), `.planning/VERIFICATION.md`, and `.planning/CI-PERFORMANCE.md`. It does not authorize weakening quality gates, adding CI without recurring value, retrying a blocked `act` attempt without a changed cause, publishing a release, or deploying.
