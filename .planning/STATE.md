---
gsd_state_version: "1.0"
milestone: v0.19
milestone_name: Logistify Showcase and Design Canon
current_phase: 31
current_phase_name: Recovery Journey and evidence
status: verifying
stopped_at: Phase 34 complete, ready to verify Phase 31
last_updated: "2026-12-29T23:07:04.024Z"
last_activity: 2026-12-29
last_activity_desc: Phase 34 complete, transitioned to Phase 31
state_head: 6cb184a2e2466b3c0884ef89d56c9f237832aa65
progress:
  total_phases: 9
  completed_phases: 6
  total_plans: 30
  completed_plans: 30
  percent: 78
---

Total Phases: 5

# Project State

## Project Reference

See [PROJECT.md](PROJECT.md) (updated 2026-12-20), [ROADMAP.md](ROADMAP.md), and [REQUIREMENTS.md](REQUIREMENTS.md).

**Core value:** Every real state of a Phoenix LiveView UI, from primitive to full screen, visible, verified and explainable to humans and LLMs, built to a quality bar that is never lowered.
**Current focus:** Phase 34 — Coverage ratchets: screen states and avoided words

## Current Position

Phase: 31 — Recovery Journey and evidence
Plan: 5
Status: Phase complete — ready for verification
Last activity: 2026-12-29 — Phase 34 complete, transitioned to Phase 31

## Performance Metrics

Phase 25 delivered 5/5 plans across 4 waves in three PRs (#177 test-only, #178 implementation, #179 review fixes), each with a green hosted exact-head CI run. Per-plan durations below; prior milestone velocity remains in [MILESTONES.md](MILESTONES.md).
**Per-Plan Metrics:**

| Plan | Duration | Tasks | Files |
|------|----------|-------|-------|
| Phase 25 P01 | 3 | 2 tasks | 3 files |
| Phase 25 P02 | 3min | 2 tasks | 2 files |
| Phase 25 P03 | 3min | 2 tasks | 5 files |
| Phase 25 P04 | 15 | 3 tasks | 10 files |
| Phase 25 P05 | 8min | 2 tasks | 3 files |
| Phase 26 P01 | 19min | 3 tasks | 14 files |
| Phase 26 P02 | 13min | 3 tasks | 8 files |
| Phase 26 P03 | 9min | 3 tasks | 5 files |
| Phase 26 P04 | 12min | 3 tasks | 7 files |
| Phase 27 P02 | 15min | 3 tasks | 11 files |
| Phase 27 P03 | 32min | 4 tasks | 61 files |
| Phase 27 P04 | 55min | 3 tasks | 12 files |
| Phase 27 P05 | 35min | 3 tasks | 5 files |
| Phase 28 P01 | 21min | 3 tasks | 5 files |
| Phase 28 P02 | 16min | 3 tasks | 12 files |
| Phase 28 P03 | 8min | 3 tasks | 14 files |
| Phase 28 P04 | 16 | 3 tasks | 6 files |
| Phase 28 P05 | 40min | 3 tasks | 5 files |
| Phase 29 P01 | 6h58m | 4 tasks | 22 files |
| Phase 29 P02 | 28m | 3 tasks | 3 files |
| Phase 29 P03 | 16m | 3 tasks | 3 files |
| Phase 29 P04 | 15min | 3 tasks | 12 files |
| Phase 30 P01 | 4min | 3 tasks | 7 files |
| Phase 30 P02 | 5min | 3 tasks | 6 files |
| Phase 30 P03 | 12min | 3 tasks | 8 files |
| Phase 31 P01 | 26min | 3 tasks | 12 files |
| Phase 31 P02 | 28 | 4 tasks | 16 files |
| Phase 31 P03 | 4min | 2 tasks | 9 files |
| Phase 31 P04 | 17min | 2 tasks | 11 files |
| Phase 31 P05 | 28min | 3 tasks | 2 files |
| Phase 35 P01 | 13 min | 3 tasks | 7 files |
| Phase 35 P02 | 25min | 3 tasks | 11 files |
| Phase 35 P03 | 21min | 4 tasks | 11 files |
| Phase 35 P04 | 18min | 3 tasks | 7 files |
| Phase 35 P05 | 26min | 3 tasks | 5 files |
| Phase 34 P01 | 36min | 3 tasks | 4 files |
| Phase 34 P02 | 17min | 2 tasks | 7 files |
| Phase 34 P03 | 135min | 3 tasks | 8 files |

## Accumulated Context

### Roadmap Evolution

- Phase 32 added: Viewing toolbar: viewport presets, theme switch and stepping (INT-20261223-02).
- Phase 33 added: Docs surface: domain language and jobs-to-be-done (INT-20261223-01, INT-20261223-04).
- Phase 34 added: Coverage ratchets: screen states and avoided words (INT-20261222-02).

### Decisions

- v0.19 is fixed by owner direction (INT-20261219-05) as the Logistify Showcase and Design Canon, in four phases (27 to 30) with at most five plans each; new reviewable UI is the milestone's exit test, so no phase is canon-only.
- One Logistify Book with two Sections (Operator console, Driver app) and one product canon; canon is Logistify-only; the Shell is text and tokens only, with no logo or photo copies, and the name-not-cleared notice is kept.
- Every source-declared situation per surface becomes a Scenario, with reasoned Waivers for the classes the source does not cover (denied, stale, intl, huge); minimal Foundations plus cheap checks, not the full CANON-05/06/07 lints, Themes, Directions or `mix fablebook.tokens`.
- No new runtime dependency: the strict-frontmatter parser and the DTCG token reader are Fablebook's own code (ADR 0018); the pinned `logistify-brand` v1.0 source at commit `6189eb2` is read, never written.
- Citation enforcement (persona/job existence) is scoped so existing screen fixtures keep passing: either enforcement is opt-in for a canon-backed Book, or the fixtures are migrated in a separate test-only PR. `test/contract/**` and `test/planning/**` are never edited in the same PR as the implementation they guard (ADR 0021).
- Pure canon tests go in the root `mix ci` lane, rendered screens in the operator host suite (`bin/verify_operator_host`), and the browser proof in the existing `e2e` lane; no new CI job, `ci.yml` stays within its 250-line cap and exactly three workflows.
- ADR 0012 is stale on DTCG (resolver file naming and object color `$value`) and is amended by the phase that reads tokens; the amendment corrects the record and lowers no rule.
- v0.18 is complete and archived; the operator host and `hosts/vanilla` consume the shipped digest-addressed chrome assets, and Phase 26's four UI-contract backstops are automated.
- [Phase 27]: Canon.load/1 is the only runtime reader; a source scan forbids cache references and every write call in lib/fablebook/canon.
- [Phase 27]: Product overrides require a Markdown waiver for entries and a product/waivers.json reason for token paths.
- [Phase 27]: The dispatch board is the opening Canvas; the opening pins moved to dispatch_board/dispatch_board while the legacy fixed-Scenario pins stayed on @scenario.
- [Phase 27]: Board color roles alias duplicate literals so each raw color appears once per scheme block; the board test resolves aliases for the contrast check.
- [Phase 27]: ADR 0012 and ADR 0020 carry the Phase 27 amendments; bin/verify_canon is the only source-cache reader and never prints pass for an unrun check; the canon-source guard lands in its own commit.
- [Phase 28]: Story section and state_classes validate at compile time, reach the catalog, and drive Story-first section grouping with a declaration fallback; Scenario waivers are exactly %{reason: nonempty}.
- [Phase 28]: Citation enforcement skips canon-less Books (:not_run) so legacy fixtures keep building; coverage findings are sorted for order independence while build enforcement scans traversal order.
- [Phase 28]: Section titles are unique within each layer and after the brand/product merge; the driver persona and job are declared before their Scenarios so coverage reports them as orphan and uncovered without failing the build.
- [Phase 28]: The happy board bulk bar stays literal; every other state renders its bulk or result bar from the bulk attr.
- [Phase 28]: Message and note rows are single-track lx-row variants with one aria-colspan=7 gridcell, avoiding a nested grid or a second template.
- [Phase 28]: The :one state class is a reasoned Story-scoped waiver; no one-row screen is invented.
- [Phase 28]: The canon provenance-entry check is containment plus existence, not set equality: Layers.merge/2 dedupes the product orange-not-status rule over the brand one, so the merged canon has 28 files against 29 provenance listings.
- [Phase 28]: bin/verify_canon --check-canon runs in the existing lint job and bin/pre_push; the wiring guard lands in its own test-only PR (#187) under ADR 0021.
- [Phase 29]: Foundations is a book-level ?view=foundations view that reads only catalog.canon; token swatches, specimens and contrast samples use SVG presentation attributes and canon prose is escaped paragraphs.
- [Phase 29]: A canon-less Book hides the Foundations link; a direct foundations URL renders the overview and normalizes to ?view=overview through a pending-patch assign cleared before push_patch(replace: true).
- [Phase 29]: Status badges use the chrome xs token 4px 8px (not the UI-SPEC 2px 8px), and provenance renders 30 entries against 29 merged canon entries after the known-source-differences rule is added.
- [Phase 29]: The rendered-board conformance check is scoped to the DispatchBoard story's ten board Scenarios; the two DispatcherRecovery Scenarios are out of the Logistify conformance scope.
- [Phase 29]: The conformance exception list is literal for the 22px wordmark size, the 14/18/20/22px line heights, the 6px/10px control padding and the -1px visually-hidden margin; heights, widths, borders, radii, font-stretch and grid tracks are not collected.
- [Phase 29]: The source lint lives in test/fablebook/ and scans only hosts/operator/storybook/*.ex; CSS stays out of scope as the declaration layer.
- [Phase 29]: Retired wording is derived from term avoid minus avoid_exceptions plus the voice Not this: phrases; no second matching rule is invented.
- [Phase 29]: The shipment load exception is proven load-bearing against board_error's Could not load shipments.; whole-word matching already permits board_loading's Loading.
- [Phase 29]: Copy checks scan only Operator console Scenarios over text nodes and the five accessible names, never Foundations, the chrome or canon prose.
- [Phase 29]: The operator host keeps server: false in test; bin/verify_e2e starts a separate MIX_ENV=dev server and targets it through FABLEBOOK_OPERATOR_E2E_URL (ADR 0027 unchanged).
- [Phase 29]: Playwright stays in hosts/vanilla/assets; the operator host declares it test-only and adds no Node toolchain.
- [Phase 29]: The hosted e2e receipt is not-run in this plan; the local 29.11 s run is recorded and no hosted improvement is claimed.
- [Phase 30]: Component id driver_app suppresses the duplicate Driver app Section heading.
- [Phase 30]: Driver citations use the real stop indices /stops/2, /stops/5 and /stops/8.
- [Phase 30]: Driver CSS section sits before .lx-board so the board extraction stays Signal-free.
- [Phase 30]: Delegate screen: :hand_over and :failed from StopScreen.stop/1 and return the delegated root unchanged, so each fragment has exactly one .lx-driver root.
- [Phase 30]: Record the sixteen known source differences in the DriverApp module doc rather than appending rows to the known-source-differences canon entry.
- [Phase 30]: Assert the declared_component_input finding directly instead of the whole verdict, because the driver persona/job citations report :gap without authoritative records.
- [Phase 30]: Regenerate recorded outputs (manifest, bundle golden) from their producers and pin the tools' own reported values; never hand-edit.
- [Phase 30]: Keep the Foundations change narrow: the two driver cards cite ten Scenarios each (forty-four links total) with every pinned count unchanged.
- [Phase 31]: Resolve journeys in Catalog.build_raw/2 beside build_coverage/2, reusing :canon_invalid and :broken_citation.
- [Phase 31]: Carry key_lines on Canon.Entry so journey errors cite a real line instead of line 1.
- [Phase 31]: Move the fixture journey to a tmp canon root owned by CanonFixtures.Book so the shared canon stays valid for every consumer.
- [Phase 31]: Match step actions by exact accessible name after whitespace collapse, with a negative control.
- [Phase 31]: Move the Story-route Journey assertions into their own host test file as a behavior-neutral first commit before any implementation edit.
- [Phase 31]: Render the canon Journey detail, listing and overview from catalog.journeys and catalog.canon.entries only, with raw-id fallbacks for a missing job or persona title.
- [Phase 31]: Make the sidebar Journeys group childless and canon-driven, hiding it when catalog.journeys is empty, and keep the .journey-link aria-current cue.
- [Phase 31]: Rename the Book to Logistify on its existing line and regenerate the manifest under one Recorded-Output-Change trailer.
- [Phase 31]: Copy the operator scheme and token file into the fixture so every declared role and all eight contrast pairs resolve without inventing new values.
- [Phase 31]: Write each step's scenario reference from the compiled __fablebook_story__/0 id, not a name-derived guess.
- [Phase 31]: Mirror the main router's Book routes in a test-only live_session that carries no preview data.
- [Phase 31]: Delete journey_steps/1 with the preview map and keep the shipped FablebookJourneySteps hook asset and its content contract.
- [Phase 31]: Rename the host session providers to OperatorHost.Book.Session and VanillaWeb.Book.Session, carrying only the Book, asset base and nonce keys.
- [Phase 31]: Prove long-title wrapping and native fragment focus on the long-names canon Journey detail, and the independent sidebar scroll on the long-name catalog.
- [Phase 31]: The e2e fonts check asserts Archivo and fonts.ready in every Journey frame and Red Hat Mono only on the board frames, because the driver screens declare Archivo only.
- [Phase 31]: The eleven Logistify product canon entries are confirmed on the owner's delegation (INT-20261228-01); the visual review of the eleven routes stays not-run because the owner's machine crashed before it finished.
- [Phase 31]: A settled review status is stated once per Book view with its kind's own noun; a per-entry chip is reserved for proposal, the one status that means not settled.
- [Phase 31]: The persona card heading reads Scenarios, and GLOSSARY's Journey entry allows a Journey to span two personas' apps, starting with the persona who triggers it.
- [Phase 35]: 35-01: operator host lane run from a temporary worktree needs a copy of .cache/brand_sources; CI restores it with bin/fetch_brand_sources.
- [Phase 35]: Look book plate frames use the plain Canvas path with no fbt token, so a late-scrolled frame cannot hold an expired URL.
- [Phase 35]: A plate is phone-framed when its Story supports only the phone viewport; the look_book entry stays four fields.
- [Phase 35]: Plate heights stay at the UI-SPEC values; the content they cut off is OPEN-QUESTIONS Q51 for the 35-05 review.
- [Phase 35]: A color's role in the palette is its own description; inherited group or file descriptions are never printed as a role
- [Phase 35]: Look book plate frames are 408px and 520px; Q51 resolved by precedence of INT-20261223-11, not by a new owner answer
- [Phase 35]: Bar widths and corner radii are written as the canon's own values with units, so a rem value is not read as pixels.
- [Phase 35]: Scale tokens are selected by path and declared type, so a token of another type under the same path is left out.
- [Phase 35]: When the motion demo's two tokens are not both declared, the declared one joins the quiet line.
- [Phase 35]: A contrast row states its minimum once, and its ratio and mark per scheme.
- [Phase 35]: The Canvas hook scrolls its frame into view only for keyboard focus, so a mouse click never moves the page.
- [Phase 35]: Plate frames with no tabbable control keep their unseen Tab stop until the owner chooses how to show it (deferred-items.md).
- [Phase 34]: Both coverage ratchets run inside generate_tests; 34-01 adds the waivable avoided_word rule and known_findings:, with words from the Book canon per term.
- [Phase 34]: A word only Proposal terms list warns; a blank or non-text avoid item and oversize markup are gaps, never a pass.
- [Phase 34]: phone_waiver is accepted only on a :screen Story (34-02)
- [Phase 34]: Every Screen Story gets the generated state test, including one with no Scenarios, and policy: :draft does not soften it (34-02)
- [Phase 34]: verify_operator_host excludes the ratchet tag from its first run and then runs only that tag, so an unregistered module fails CI without running the cases twice
- [Phase 34]: The empty controls fixture declares one attr so its Scenario renders and is scanned; the library rule is unchanged
- [Phase 34]: The operator host passes no known_findings: no Scenario has a hit

### Pending Todos

None yet.

### Blockers and concerns

- There is no `design/` directory, canon parser, token reader, Foundations, coverage or review queue today; citation *shape* is checked at compile time but citation *existence* is not.
- Journeys are hardcoded per story from a host-session `journey_previews` map with two rendered steps and three gaps; `hosts/operator/test/operator_host_test.exs` asserts five steps and two frames, and `catalog_ui_test.exs` pins journey hrefs, so Phase 30 must update those expectations deliberately rather than drift them.
- The operator Book has one Story with two Scenarios citing persona `ops-lead` and jobs `JOB-01`/`JOB-02`, which do not match the pinned records (`persona-dispatcher`, `job-dispatcher`); golden bundles pin the old citations and the placeholder markup.
- `test/contract/tarball_test.exs` already denies `design/` and `storybook/`, and `style_attr_test` forbids inline styles; both constrain how the canon and screens are delivered.
- The only screen subject today is the library's generic `Fablebook.Render.operator_content/1` facts list, so the showcase components must be host-owned and presentational (ADR 0002, ADR 0007).

## Deferred Items

Items acknowledged at earlier closes and carried forward; full records are in the milestone archives.

| Category | Item | Status | Deferred At | Milestone |
|----------|------|--------|-------------|-----------|
| verification_gaps | Phase 04 / 04-VERIFICATION-GAPS-FOUND.md | stale historical report; verdict preserved | 2026-11-19 | v0.4 |
| deferred_items | floor lock advisories (`phoenix_live_view` 1.2.9; `plug` 1.20.3) | open; acknowledged | 2026-12-01 | v0.8 |
| deferred_items | local `act` concurrency limitation | deferred; no-retry stop | 2026-11-13 | v0.3 |
| seeds | SEED-261125-rga | dormant; acknowledged | 2026-11-26 | v0.7 |

## Session Continuity

Last session: 2026-12-29T21:54:34.273Z
Stopped at: Phase 34 complete, ready to verify Phase 31
Resume file: None

## Operator Next Steps

The primary checkout on `gsd/phase-31-recovery-journey-and-evidence` holds Phase 31 in PR #194. Phases 29 and 30 merged in #189 and #191; the dependency fix in #192. The owner delegated the canon confirmation and the remaining cleanup in INT-20261228-01: the eleven product entries are confirmed, the Journey step prose is neutralized, GLOSSARY allows a Journey across two personas' apps, the persona card heading reads Scenarios, and the Book states a settled review status once per view instead of chipping every entry. The owner's visual review of the eleven routes stays not-run and is never recorded as a pass. #194 merged to `main` as `000772a` from the green exact head `e3998ec` (run 52385615748). The e2e lane now fetches the pinned Tailwind CLI with curl because OTP rejects GitHub's release chain; that also cleared the four-day red `e2e` on `main`. Run `/gsd-verify-work 31` to record EVID-02. Preserve the visual baseline stop, serialized test suites and preview restart after asset builds.

## Deferred Verification

| Phase | State | Resume |
|-------|-------|--------|
| 31 | verification_deferred_human (owner visual review not-run) | /gsd-verify-work 31 |
