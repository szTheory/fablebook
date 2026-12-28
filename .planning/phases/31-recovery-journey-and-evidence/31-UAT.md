---
phase: 31-recovery-journey-and-evidence
plan: 05
requirement: [EVID-01, EVID-02]
status: recorded
created: "2026-12-22"
exact_head: e3998ec015e17936965058ae1e04052cb3a08eae
merged_as: 000772a60f3b5601a0f0d02e044890a00f2cceab
hosted_e2e: pass
owner_review: delegated
visual_baseline: none
---

# Phase 31 — Owner review and evidence record

**Status:** EVID-01 (the hosted exact-head `e2e` receipt) is green. EVID-02 (the owner's
visual review and the `assumed`/`proposal` confirmation) is **pending** and recorded as
`not-run`, never as `pass`. This file prepares every artifact the owner needs; it cannot
perform the owner's judgment.

## Hosted exact-head receipt (EVID-01)

| Field | Value |
|-------|-------|
| Branch | `gsd/phase-31-recovery-journey-and-evidence` |
| PR | https://github.com/szTheory/fablebook/pull/194 |
| Exact head SHA | `dc1ff8a15a74a700cc22e6bff9cbb9393ba1a0eb` (Journey links, device markers and failed shipment action) |
| `ci` run | https://github.com/szTheory/fablebook/actions/runs/51705482974 |
| `ci` conclusion | `success` |
| `e2e` job | https://github.com/szTheory/fablebook/actions/runs/51705482974/job/159836908729 |
| `e2e` duration | 173 s (2m53s, 01:57:16 to 02:00:09 UTC on December 25) |
| `ci-gate` | `success` at the same head |

### Final receipt, 2026-12-28

| Field | Value |
|-------|-------|
| Exact head SHA | `e3998ec015e17936965058ae1e04052cb3a08eae` (canon confirmed, review status stated once, Tailwind fetch fix) |
| `ci` run | https://github.com/szTheory/fablebook/actions/runs/52385615748 |
| `ci` conclusion | `success`; every job green, `nightly` and `ci-health` skipped as configured |
| `e2e` job | https://github.com/szTheory/fablebook/actions/runs/52385615748/job/162036943308 |
| `e2e` duration | 137 s (2m17s) |
| `ci-gate` | `success` at the same head |
| Merged | squash merge `000772a60f3b5601a0f0d02e044890a00f2cceab` into `main` at 2026-12-28T21:15:03Z, pinned to the reviewed head |

Two earlier runs at `17e1a0a` failed only in `e2e`, on the Tailwind CLI download described below.

The operator `e2e` leg now runs 17 browser tests (it was 7 before this plan) and the vanilla
leg runs 11; both are green in the hosted job.

### Duration comparison

| Run | Head | `e2e` | Note |
|-----|------|-------|------|
| Current PR revision | `dc1ff8a` | 173 s | Journey links, device markers and failed shipment action |
| Earlier PR revision | `8dad5cd` | 169 s | Outcome markers and mobile-only steps |
| Earlier PR revision | `7567ca8` | 152 s | Branching Journey step bullets |
| Earlier PR revision | `b96c5e0` | 152 s | Grouped steps and compact screen headers |
| Earlier PR revision | `82b75f5` | 139 s | Step hierarchy and scroll tracking |
| Earlier PR revision | `a916139` | 153 s | Linked Journey steps with personas |
| Earlier PR revision | `d2de345` | 172 s | Full Journey and simplified breadcrumbs |
| Earlier PR revision | `4468f10` | 163 s | One visible Journey step and borderless phone previews |
| Earlier PR revision | `65dfc23` | 131 s | Journey participants and job flows |
| Earlier PR revision | `6095e56` | 186 s | Persona label position |
| Earlier PR revision | `d4cbd6f` | 183 s | Glossary links and shared Journey labels |
| Earlier PR revision | `00c0e6b` | 178 s | Persona tasks, jobs and role definitions |
| Earlier PR revision | `cdea13a` | 176 s | Vertical persona list |
| Earlier PR revision | `2c9be47` | 192 s | Branded Book, grouped terms and step selection |
| Earlier PR revision | `7b33320` | 175 s | Screen overflow regression |
| Earlier PR revision | `cb745d5` | 165 s | 13 operator tests, 11 vanilla tests |
| Prior main `ci` (warm) | `b6c935d` | 154 s | 7 operator tests |
| Prior main `ci` (cold/contended) | `467d9f5` | 783 s | same workflow, cold container cache |

The earlier browser job took 38 s longer than the warm baseline, against a
618 s spread between the two prior runs. The spread is runner/container-cache driven, not
code driven. No safe reduction is identified: the container image is digest-pinned, the
dependency and asset steps are cached, and the only growth is the intended coverage. No
`ci.yml` line, job or workflow changed (240 lines, exactly three workflows).

The earlier run queued for approximately two seconds. Core partition 3 took 315 seconds, including 198 seconds of tests. The preceding run was limited by a floor partition at 344 seconds. The slowest partition changed and that browser job spent 72 seconds running tests. The remaining time included container startup and setup. These timings do not establish a repeatable improvement from changing the workflow.

The previous run queued for two seconds. Floor partition 3 took 289 seconds, including 164 seconds of tests. The previous green run took 335 seconds on that partition. The browser checks ran for 93 seconds of the 192-second job. Setup and host verification still contribute to the slowest partition. The variation in elapsed time gives no repeatable basis for changing coverage or the workflow.

The vertical-list run queued for three seconds. Core partition 3 took 311 seconds including 191 seconds of tests, compared with the prior bottleneck of 289 seconds in a floor partition. The browser job ran its checks for 85 seconds. There is no repeatable improvement established by changing the workflow.

The role and task update queued for two seconds. Floor partition 3 took 288 seconds, including 153 seconds of tests. The previous critical path was core partition 3 at 311 seconds. Both browser jobs ran their checks for 85 seconds. The measurements do not establish a repeatable improvement from changing the workflow.

The glossary-link run queued for about 20 seconds. Floor partition 3 took 337 seconds including 191 seconds of tests, compared with 288 seconds in the last completed green run. Browser checks ran for 87 seconds. The increase is concentrated in the floor partition and queue, with no repeatable improvement established from changing the workflow.

The job-flow run queued for two seconds. Core partition 3 took 273 seconds, including 174 seconds of tests. The browser job ran its checks in 60 seconds, down from 86 seconds on the preceding run. The slowest partition shifted from the floor suite to core. No repeatable gain from a workflow change is established.

The single-step run queued for two seconds. Floor partitions 1 and 3 both took 254 seconds, with 203 and 134 seconds of tests respectively. The prior slowest job was core partition 3 at 273 seconds. Browser checks took 69 seconds of the 163-second job. The partition timings vary across runs and show no repeatable gain from changing coverage.

The full Journey run queued for two seconds. Floor partition 3 took 349 seconds, with 186 seconds in tests, compared with 254 seconds for the previous slowest jobs. The browser checks took 71 seconds of the 172-second job. Setup and test times vary across runs. The results give no repeatable basis for changing the workflow.

The persona step links run queued for two seconds. Floor partition 3 took 346 seconds including 189 seconds of tests, compared with 349 seconds and 186 seconds previously. The browser checks took 64 seconds of the 153-second job. The slowest partition remained the same and the timings show no repeatable improvement from changing the workflow.

The step hierarchy run queued for three seconds. Core partition 3 took 278 seconds including 177 seconds of tests. The preceding floor partition took 346 seconds. Browser checks took 60 seconds of the 139-second job. No workflow change is justified by these timings.

The grouped Journey run queued for two seconds. Floor partition 3 took 300 seconds, with 165 seconds of tests, compared with 278 seconds on core partition 3 in the previous run. Browser checks took 64 seconds of the 152-second job. This variation provides no repeatable basis for changing the workflow.

The branching bullet run queued for three seconds. Floor partition 3 took 303 seconds including 169 seconds of tests, compared with 300 seconds and 165 seconds previously. The browser checks took 62 seconds of the 152-second job. The timing is consistent with the previous run and gives no basis for a workflow change.

The two intermediate runs for the participant row and action highlights passed the browser job. Each newer push canceled the previous run before the remaining jobs finished. The gate rejected canceled jobs, as configured. The outcome marker run passed all required checks. The next run caught a stale operator manifest after the failed shipment copy changed. The regenerated manifest updates the description and two source locations. The bundle tests and manifest check passed locally. The latest run covers permalinks, device placement and the failed shipment decision.

The outcome marker run queued for 26 seconds while the superseded run stopped. Floor partition 3 took 249 seconds including 127 seconds of tests. Browser checks took 71 seconds of the 169-second job. These timings show no repeatable workflow improvement.

The corrected manifest run queued for 24 seconds while the previous run stopped. Floor partition 3 took 298 seconds including 170 seconds of tests, compared with 249 seconds and 127 seconds in the outcome marker run. The browser checks took 73 seconds of the 173-second job. The two partitions that caught the stale manifest passed. No repeatable workflow improvement is established.

## Owner decision (EVID-02), 2026-12-28

The owner accepted every recommendation of the review round and delegated the remaining cleanup
(INT-20261228-01). The eleven entries are `confirmed`. The status records the owner's delegation,
not a personal read of each entry, and the visual review of the eleven routes stays `not-run`: the
owner's machine crashed before it finished, so it is never recorded as a pass.

| Decision | Outcome |
|----------|---------|
| Eleven `proposal` entries | `confirmed`, `reviewed: "2026-12-28"` |
| Journey step 3 prose | neutralized: "…and chooses Reassign." — no gendered pronoun |
| German and French long-label strings | kept as `lang`-tagged layout evidence; the question is closed |
| A Journey across two jobs | GLOSSARY amended: a Journey may span two personas' apps and starts with the persona who triggers it |
| Persona card heading | "Scenarios" (was "Common tasks", a word GLOSSARY avoids for Job) |
| Review status in the Book | stated once per view; a per-entry chip is reserved for `proposal` |

### What confirmation changed in the Book

| View | Statement now rendered once |
|------|------------------------------|
| Domain language | `12 terms taken from the source · 2 terms confirmed` |
| Personas | `2 personas confirmed` |
| Jobs to be done | `2 jobs confirmed` |
| Design system | none; the view holds tokens and contrast, not canon entries |

No per-entry chip renders for a settled status, so the confirmation adds no chip anywhere. A chip
appears only when an entry is a `proposal`, which is the one status that means "not settled". This
keeps INT-20261223-07's rule and the test that guards it.

### Verification of this change set

| Check | Result |
|-------|--------|
| `bin/pre_push` | pass (167 tests; format, warnings-as-errors compile, Credo strict, xref, canon 19/19) |
| `bin/verify_operator_host` | 141/142 pass; `catalog_reload_test` "duplicate owners" hit its 60 s timeout at load average 139 with unrelated beam processes on the machine, not a code failure; the hosted run is the receipt |
| `mix test test/catalog_ui_test.exs` | pass (31 tests) |
| `mix test test/canon_test.exs` | pass (21 tests) |
| Preview | restarted from `hosts/operator`; the three statements and the "Scenarios" heading verified over HTTP |

### Hosted e2e infrastructure fix

`ci` on `main` (`467d9f5`) has failed its `e2e` job on every scheduled run since 2026-12-25 03:23 UTC
with `{:bad_cert, :max_path_length_reached}` while downloading the pinned Tailwind CLI from GitHub's
release page; the 01:57 UTC run that day passed. The fault is in OTP's TLS validation of GitHub's
certificate chain, not in this code. `bin/verify_e2e` now fetches the pinned binary with curl on
linux-x64, which validates the chain through the system trust store, and leaves every other platform
on the package's own download. The gate and the tests it runs are unchanged.

## Automated evidence (local, earlier revision)

| Check | Result |
|-------|--------|
| `bin/pre_push` | pass (68 tests; format, warnings-as-errors compile, Credo strict, xref, canon 19/19) |
| `mix ci` | pass (1500 tests, 34 properties, 10 excluded) |
| `bin/verify_operator_host` | pass (136 tests; production and boundary checks) |
| `bin/verify_vanilla_host` | pass (55 tests, 11 excluded) |
| `bin/verify_e2e` | pass (vanilla 11, operator 13) |
| `! git grep -n -e 'Process\.sleep' -e 'setTimeout' -e 'async: true' -e 'bypass_csp' -- hosts/operator/test/operator_browser_test.exs` | no match |

No visual baseline was recorded, staged or accepted. No screenshot is committed.

## Owner review routes and viewports (EVID-02)

Review the exact-head checkout at these named routes and viewports. Screenshots were
captured locally from the earlier checkout into a temp directory outside git
(`/tmp/fb-31-review/` on the review machine); they are review artifacts, not a baseline.

| Surface | Route | Viewports |
|---------|-------|-----------|
| Book overview | `/admin/dev/fablebook/book/operator?view=overview` | 1280×720, 768×1024, 390×844 |
| Journeys listing | `/admin/dev/fablebook/book/operator?view=journeys` | 1280×720, 768×1024, 390×844 |
| Journey detail | `/admin/dev/fablebook/book/operator/journeys/dispatcher-recovery` | 1280×720, 768×1024, 390×844, 320×800 |
| Domain language | `/admin/dev/fablebook/book/operator?view=language` | 1280×720 |
| Personas | `/admin/dev/fablebook/book/operator?view=personas` | 1280×720 |
| Jobs to be done | `/admin/dev/fablebook/book/operator?view=jobs` | 1280×720 |
| Design system | `/admin/dev/fablebook/book/operator?view=foundations` | 1280×720 |
| Operator board (happy) | `/admin/dev/fablebook/book/operator/screen/dispatch_board?scenario=dispatch_board` | 1280×720 |
| Operator board (failed shipment) | `/admin/dev/fablebook/book/operator/screen/dispatch_board?scenario=board_failed_shipment` | 1280×720 |
| Driver next stop | `/admin/dev/fablebook/book/operator/screen/driver_app?scenario=driver_next_stop` | 390×844 |
| Driver failed reason | `/admin/dev/fablebook/book/operator/screen/driver_app?scenario=driver_failed_stop` | 390×844 |

## Adversarial pre-presentation pass on the earlier revision

Applied to the earlier routes above against the local screenshot set.

1. **Can a new user tell what Fablebook is, what the current Book is, what is selected, and
   where the actual UI renders?** The Book is named `Logistify` in the sidebar and the
   overview `h1`; the selected sidebar item carries the ink bookmark and `aria-current`; each
   Journey step names its actor and shows a single Canvas. Observation:
   the visible chrome does not print the word "Fablebook" (it is the sidebar's `aria-label`
   and the page title), so "what Fablebook is" relies on the surrounding page; this is the
   existing catalog chrome, unchanged by this phase.
2. **Does the first viewport show useful content without an unnecessary catalog detour?**
   Yes. The overview opens on the Book with its Journeys and Screens collections; the
   Journeys listing shows the card immediately; the detail opens with the five-step index and
   the first Scenario frame, with no one-card Book index in the way.
3. **Do navigation and copy follow the glossary hierarchy (Book → Journey → Scenario), is the
   active item obvious, and does the breadcrumb link correctly?** The detail breadcrumb is
   `Journeys / Dispatcher recovery` with `Journeys` as a link and
   the current Journey as plain text. The Story-route workbench breadcrumb is
   `Journeys / Driver app / The next stop`. Copy uses Journey, Step, Scenario and
   canon as `GLOSSARY.md` defines them; the sidebar separates Journeys from Screens.
4. **Does the neutral catalog chrome stay out of the way of the application Canvas?** Yes.
   White chrome, hairline borders and ink text; the dark Logistify board and driver screens
   use a bordered board frame and a borderless phone preview. The chrome carries no Signal color.
5. **Do keyboard order, focus, responsive layout, long labels, empty/error states and
   citations remain clear?** Links are the only interactive elements; each step heading is a
   fragment focus target (`tabindex="-1"`); the focus ring is a 2px ink outline. At 320 and
   390 the page has no horizontal scroll and the sidebar collapses to Browse. Long step names wrap (the vanilla long-names canon fixture is the regression). The empty
   Journeys listing and the defensive empty Journey copy exist; a missing Scenario fails the
   build. Foundations provenance and the board citation footers remain.

## December 24 review refresh

The earlier preview on port 4055 rendered ten routes across 17 viewport captures. The board and driver screens use the Screen routes. The board shows two selected shipments and the driver stop shows the same shipment ID, weight and delivery window as the failed board row. The current appearance picker controls chrome and Canvas.

The browser found horizontal page scrolling on both board and both driver views. Hidden descriptions extended past the scrolling strip. Positioning each list item locally confined them to the strip. After rebuilding assets and restarting the preview, the document matched the viewport at 1280 and 390 px and horizontal page scrolling stayed at zero. The operator browser suite passed all 16 tests including the new driver regression. The four corrected captures supersede the earlier screen views. The German long-label copy remains a separate content decision.

### Final review refresh

The persona list stacked vertically at 320, 390, 768, 1280 and 1440 px without horizontal page overflow. The current preview rendered eleven routes in 18 captures. The sidebar shows Design system, Personas, Domain language and Jobs to be done. Its selected page has the same marker as a selected Screen. The step marker follows the fragment on initial load, navigation and browser history. The separate catalog stylesheet applies Archivo and the Logistify palette to the Book. Browser checks verified the Canvas does not receive that stylesheet. Mobile and desktop captures show the two persona illustrations, grouped terms and aligned icons. Each persona lists three linked tasks with icons and no app label. Jobs show the associated portraits and names next to the job title. The two visible flow lists include Dispatcher recovery, its five step links, four standalone screens and three unstarted proposals. Chrome verified the six persona task links, both flow lists and the five step links at 320 and 1280 px. The Journey header shows both participants in order and each step identifies its actor using Scenario citations. The glossary labels sit beneath the role names. The grouped glossary includes Driver and Dispatcher as proposed product terms. Each portrait, name and Persona label is a single link. Keyboard activation focused the matching persona card at both 320 and 1280 px. The four recovery steps shared with the task list use the same names in the sidebar and detail. The fifth step confirms the reassignment result. The design reference presents swatches, type examples, spacing, motion and contrast, with source records retained in canon.

The refreshed Journey captures show all five screens in order. A direct link to step two, the step index and Back navigation scroll to the matching heading. The sidebar links to Logistify. The Journeys page and detail index show the same five linked tasks grouped by consecutive actor. A rounded branch connects each actor to a blue bullet at each step. The selected step has a ring around its bullet. The duplicate participant row is gone. The Driver has a phone icon and the Dispatcher has tablet and laptop icons below their names. The failure and reassignment outcomes have labeled symbols in the step list and detail headings. Each heading links to its own fragment. The failed shipment offers Reassign alone, as recorded in Known Source Differences #25. The older source example retains its original actions. The Driver handles the first two tasks and the Dispatcher the last three. The portrait sits above the singular role name. Only the selected title is underlined. Each step places the actor to the left of its title and description. The screen follows directly, with no separate Scenario ribbon, Next link or closing label. The four declared actions have a visible outline in their Journey previews. The standalone driver screen and the final screen have no action outline. The sidebar follows manual scrolling. A link from the listing opens the corresponding screen. Titles align at phone, tablet and desktop widths. Review status stays in canon. At 320 and 1280 px the title and summary have an 8 px gap, the phone preview has no outer border and the board retains its 1 px frame. The browser checks visited each of the five steps and verified its Canvas and fonts.

The dispatcher and driver records use the same shipment and delivery window. The carrier entry names the Dispatcher console and the dispatcher who operates it. The German window message remains an open copy decision. The browser verified the current screenshots fit their viewports. The local review page is at `/private/tmp/fablebook-31.YJz9qM/review.html`.

## Canon caught issues

Actual findings only. Empty rows are not invented.

| Issue | Caught by | Disposition |
|-------|-----------|-------------|
| The shipped journey entry had five titles but only two Scenario references and no `provenance` | The fail-closed journey resolver (31-01) | Entry completed with five story-qualified steps and `provenance: ["persona-driver"]` |
| The source flow's step 3 prose "chooses Reassign" is not an accessible name | The action-to-screen check (`journey_action_test.exs`) | Action label normalized to the board's exact `Reassign` |
| The shared `test/fixtures/canon` journey resolved only for one Book | `mix ci` `:broken_citation` after 31-01 | Journey moved to a per-Book tmp canon root in `CanonFixtures.Book` |
| The driver frames declare Archivo only; they do not load Red Hat Mono | This plan's `e2e` fonts check | Mono is asserted on the board frames that declare it; Archivo and `fonts.ready` on every frame |

## Canon confirmation record

The eleven entries were `proposal` until 2026-12-28. Each is now `confirmed` with
`reviewed: "2026-12-28"`, on the owner's delegation recorded in INT-20261228-01.

| Entry | Status |
|-------|--------|
| `product/glossary/dispatcher.md` | confirmed |
| `product/glossary/driver.md` | confirmed |
| `product/sections/operator-console.md` | confirmed |
| `product/sections/driver-app.md` | confirmed |
| `product/personas/persona-dispatcher.md` | confirmed |
| `product/personas/persona-driver.md` | confirmed |
| `product/jobs/job-dispatcher.md` | confirmed |
| `product/jobs/job-driver.md` | confirmed |
| `product/journeys/dispatcher-recovery.md` | confirmed |
| `product/rules/orange-not-status.md` | confirmed |
| `product/rules/known-source-differences.md` | confirmed |

## Not-run ledger

| Check | Status | Reason | Follow-up owner |
|-------|--------|--------|-----------------|
| Owner visual review of the eleven routes and viewports | not-run | The owner's machine crashed after the preview link was given and before the review finished | Owner, at the next check-in |
| Owner confirmation of the eleven canon entries | delegated | The owner delegated the confirmation and the remaining cleanup in INT-20261228-01; the canon status and the intent source carry the delegation | None |
| Visual baseline acceptance | not-run | Phase 31 records no baseline and auto-accepts nothing | Not applicable in this phase |

## `.scenario-link` disposition (from 31-02)

The childless sidebar emits no Scenario link. The `.scenario-link[aria-current=page]`
assertions were retired and the selection cue is asserted instead on the canon detail's
`.journey-link[aria-current="page"]`. The `.scenario-link` stylesheet rules stay untouched
(unused by markup), and the `scenario_controls` / `scenario_empty_controls` Scenarios remain
reachable by URL.

## Visual baseline

No visual baseline was recorded or accepted in this phase. The screenshots above are local
review artifacts outside git and are never auto-accepted.
