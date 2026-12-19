---
id: INT-20261219-02
date: 2026-12-19
source: Owner message in the Fablebook v0.17 session (verification boilerplate, then "follow ur recs")
captured_by: claude
context: Owner restated the automation-first verification boilerplate and asked that it be recorded as the default so the workflow does not loop back to this decision. The goal is zero human verification/UAT wherever possible. Automate integration, e2e, smoke and seam checks; use throwaway local verification for one-off questions; add CI only for recurring value; run cheap consistency checks before long suites; hand off only irreducible judgment or owner authority; review CI speed after measured runs without weakening quality; use act when the environment matches; name Docker resources fablebook-<task>-<purpose> and clean up only those. This reaffirms INT-20261118-01, INT-20261120-13 and INT-20261204-06.
---

# Owner direction: automated verification is the default; human UAT is the recorded exception

> "automate verification shift left ... integration/e2e/smoke/seam test... automate the world devops mindset shift left (onto CI even ... iff recurring value there tho..) goal is 0 human verificaiton/uat required. and remember this in our GSD .planning so that u do this by default going forward always whenever possible so that only the absolutely necessary is handed off to me. that will make our GSD workflow more automated which i like. and make sure that after we do this it's recorded so we never loop back to this i dont want to waste our time churning here. reduce toil, automate"

> "if applicable in designs consider adding/running cheap consistency checks before the long test/process/suite..."

> "whenever a CI run is happening or done evaluate low hanging fruit to make it more efficient in terms of speed/iteration time/github actions dont mess up its quality"

> "if u havent already make sure that if/when u use docker that u always clean up after urself when u are done with old images/volumes... and that they all have names that make them easily identifiable with the project work instead of generic names that i wouldnt be able to tell belongs to the project..."

> "can you remember all of this so that whenever we do a verification step in the future, you kind of just automatically, as soon as possible, start automating everything as possible? ... I'm going to need to do some human verification, but if you could just take it as far as you can without me, but only if it's going to give you useful feedback. Don't put yourself into a corner. Only do what's useful. And it's okay if you do throwaway verification. Everything doesn't have to be in the CI. Only CI if those requirements. Current value."

Default: map every acceptance criterion to the cheapest executable evidence and run it before handing anything to the owner. Human UAT is an exception recorded in the verifier's `human_verification` shape with a class (`judgment`, `authority` or `product-decision`), the automation attempted, and a phase bound. A recurring open human item must be automated or resolved once by an owner-signed INT/ADR, not re-listed. A check that did not run is `not-run`, never `pass`. Cheap consistency checks precede long suites; throwaway local checks cover one-off questions; CI is added only for recurring value. CI speed is reviewed after measured runs without lowering quality. Docker resources are named `fablebook-<task>-<purpose>` and only task-owned resources are removed.

This entry is the owner-signed citation for `.planning/VERIFICATION.md`'s human-hand-off section and reaffirms INT-20261118-01, INT-20261120-13 and INT-20261204-06. It does not authorize weakening a quality gate, skipping a required lane, publishing a release or tag, deploying, or auto-accepting a visual baseline.
