---
phase: 31-recovery-journey-and-evidence
plan: 02
subsystem: catalog-surface
tags: [journey, catalog, listing, detail, sidebar, rename, recorded-output, zero-one-many]

requires:
  - phase: 31-recovery-journey-and-evidence
    plan: 01
    provides: catalog.journeys, the fail-closed journey resolver and the five-step operator Journey

provides:
  - the /journeys/:journey_id canon Journey detail with five real steps
  - the canon-driven ?view=journeys listing and overview collection
  - a childless, canon-driven sidebar Journeys group above Screens
  - the Book renamed to Logistify with regenerated recorded output

affects: [31-03, 31-04, 31-05]

actuals:
  tokens: 21086
  tasks: 4
  commits: 4
  plan_head_before: ef4252d117b844491913ef2b7b6ed5a16686fda9
  plan_head_after: 95a1119694ad8422b8050e368c90f558f82d872a

tech-stack:
  added: []
  patterns:
    - canon-driven catalog surface read only from catalog.journeys and catalog.canon.entries
    - childless sidebar collection that hides itself when the collection is empty
    - fragment-id-on-heading with tabindex=-1 so a fragment visit focuses the heading

key-files:
  created:
    - hosts/operator/test/journey_catalog_test.exs
  modified:
    - lib/fablebook/book_live.ex
    - hosts/operator/lib/operator_host.ex
    - assets/css/fablebook.css
    - priv/static/fablebook.css
    - hosts/operator/storybook/operator_book.ex
    - hosts/operator/storybook/driver_app.ex
    - hosts/operator/test/fixtures/manifest/index.json
    - hosts/operator/test/catalog_ui_test.exs
    - hosts/operator/test/operator_host_test.exs
    - hosts/operator/test/controls_security_test.exs
    - hosts/operator/test/controls_url_test.exs
    - hosts/operator/test/catalog_reload_test.exs
    - test/fablebook/book_live_cardinality_test.exs
    - test/fablebook/catalog_test.exs
    - bin/verify_operator_host

key-decisions:
  - "Move the Story-route Journey assertions verbatim into a new host test file as the first, behavior-neutral commit, before any implementation edit."
  - "Render the detail from catalog.journeys and catalog.canon.entries only; resolve job title and persona who with raw-id fallbacks."
  - "Make the sidebar Journeys group childless and canon-driven, hiding it when catalog.journeys is empty; keep the .journey-link class and aria-current cue."
  - "Sort the listing by title with id as the tiebreaker while catalog.journeys stays id-sorted."
  - "Rename the Book to Logistify on its existing line and regenerate the manifest under one Recorded-Output-Change trailer."

patterns-established:
  - "Canon-driven catalog collection: read catalog.journeys, sort at render, and hide the group when empty."
  - "Step heading carries id and tabindex=-1 on the same element; action links move to the next fragment; the terminal step renders copy and no link."

requirements-completed: [RECOVERY-02, RECOVERY-03]

coverage:
  - id: D1
    description: "The canon Journey renders as a first-class detail at /journeys/:journey_id with five real steps, zero gap elements, canon action labels and an honestly terminal fifth step."
    requirement: RECOVERY-02
    verification:
      - kind: integration
        ref: "hosts/operator/test/journey_catalog_test.exs#the canon Journey detail renders five real steps from canon data"
        status: pass
    human_judgment: false
  - id: D2
    description: "The listing, childless sidebar group and overview collection are canon-driven and sorted; zero-one-many proves 0, 1 and 3 canon Journeys."
    requirement: RECOVERY-03
    verification:
      - kind: integration
        ref: "hosts/operator/test/journey_catalog_test.exs#the Journeys listing renders a canon card linking to the detail"
        status: pass
      - kind: integration
        ref: "hosts/operator/test/journey_catalog_test.exs#the sidebar renders a childless canon Journeys group above Screens"
        status: pass
      - kind: unit
        ref: "test/fablebook/book_live_cardinality_test.exs (zero-one-many on the canon collection)"
        status: pass
    human_judgment: false
  - id: D3
    description: "The Book is titled Logistify and its recorded manifest and pinned title assertions are current."
    requirement: RECOVERY-03
    verification:
      - kind: other
        ref: "cd hosts/operator && MIX_ENV=test mix fablebook.manifest --check"
        status: pass
      - kind: other
        ref: "! git grep -n 'Logistify operator console' -- hosts/operator"
        status: pass
    human_judgment: false
  - id: D4
    description: "The Story-route Journey assertions moved verbatim into their own host test file and stay green at HEAD."
    requirement: RECOVERY-02
    verification:
      - kind: integration
        ref: "hosts/operator/test/journey_catalog_test.exs#the Story-route Journey preview keeps five steps and two frames"
        status: pass
    human_judgment: false

duration: 28min
completed: 2026-12-23
status: complete
---

# Phase 31 Plan 02: Recovery Journey catalog surface Summary

**The canon Journey is a first-class catalog surface: a five-step detail route, a sorted listing, a childless canon-driven sidebar group, and the Book renamed to Logistify with regenerated recorded output**

## Performance

- **Duration:** 28 min
- **Started:** 2026-12-23T00:04:00Z
- **Completed:** 2026-12-23T00:32:10Z
- **Tasks:** 4
- **Files modified:** 16

## Accomplishments

- Moved the Story-route Journey assertions verbatim into `hosts/operator/test/journey_catalog_test.exs` as the first, behavior-neutral commit and dispatched it from `bin/verify_operator_host`.
- Added `journey_detail_path/2`, the `:journey_detail` action and its canonical query gate, and a `.journey-view` detail that renders the canon title, body, `Job: … · Started by: …` meta, status badge, five step headings with fragment ids and `tabindex="-1"`, Scenario links, Canvas frames and forward action links, with step 5 terminal.
- Replaced the Story-driven sidebar Journeys group with a childless, canon-driven group above Screens that hides when the Book has no canon journey.
- Rendered `?view=journeys` as a sorted `.journey-entry-list` and the overview collection from the same canon cards, with `1 step` / `{n} steps` and raw-id fallbacks.
- Renamed the Book to `Logistify`, corrected the stale `driver_app.ex` comment, regenerated the manifest with `mix fablebook.manifest` and updated every pinned title assertion under one `Recorded-Output-Change:` trailer.

## Task Commits

Each task was committed atomically:

1. **Task 1: Move the Story-route Journey assertions verbatim** - `e1b6f5e` (test)
2. **Task 2: Render the canon Journey detail end to end** - `4bdf28c` (feat)
3. **Task 3: Add the listing, childless sidebar group and overview collection** - `cb2d5ce` (feat)
4. **Task 4: Rename the Book to Logistify and regenerate its recorded output** - `95a1119` (chore)

**Plan metadata:** see the final docs commit.

## Files Created/Modified

- `hosts/operator/test/journey_catalog_test.exs` - moved Story-route test plus detail, listing, sidebar and current-cue tests
- `lib/fablebook/book_live.ex` - detail action/view, canon listing, childless sidebar group, overview cards, `journey_detail_path/2`, job/persona helpers
- `hosts/operator/lib/operator_host.ex` - the `/journeys/:journey_id` route before the catch-all
- `assets/css/fablebook.css` and `priv/static/fablebook.css` - the `journey-entry-*`, `journey-step-*` and `journey-status` chrome
- `hosts/operator/storybook/operator_book.ex` - the `Logistify` title
- `hosts/operator/storybook/driver_app.ex` - corrected known-source-difference comment
- `hosts/operator/test/fixtures/manifest/index.json` - regenerated with the new title
- `bin/verify_operator_host` - dispatch `journey_catalog_test`
- `hosts/operator/test/{catalog_ui,operator_host,controls_security,controls_url,catalog_reload}_test.exs` and `test/fablebook/{book_live_cardinality,catalog}_test.exs` - updated pinned expectations

## Decisions Made

- The detail reads `catalog.journeys` and `catalog.canon.entries` only, never a second read of the design directory or the host session.
- The sidebar group is childless and hides when `catalog.journeys == []`; the `.journey-link` class and `aria-current="page"` cue are preserved.
- The listing sorts by title with id as the tiebreaker while `catalog.journeys` stays id-sorted.
- The rename changed only the title line, keeping the manifest `source: {file, line}` pins and the `operator_book.ex:41` reload position stable.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Re-based the nested Story-ID assertion off the removed sidebar link**
- **Found during:** Task 3, after the childless sidebar switch
- **Issue:** `test/fablebook/catalog_test.exs` asserted the nested Story's encoded route through a sidebar `.journey-link`; the childless canon-driven sidebar no longer emits Story links, so the assertion failed even though the encoded route is still correct.
- **Fix:** Re-based the assertion onto the journey-view's `.journey-scenario-card` href (`/journey/journeys%2Ffirst?scenario=default`), which still proves one encoded route segment.
- **Files modified:** `test/fablebook/catalog_test.exs`
- **Verification:** `mix test test/fablebook/catalog_test.exs` green in the full `mix ci` run.
- **Committed in:** `cb2d5ce`

**2. [Rule 1 - Bug] Re-based the reload discovery assertion onto catalog membership**
- **Found during:** Task 3, full `bin/verify_operator_host`
- **Issue:** `catalog_reload_test.exs` proved a freshly compiled Story was discovered by asserting it appeared in the sidebar; the childless sidebar no longer lists Stories.
- **Fix:** Asserted the new Story module is a `Catalog.membership/1` key; the later patch-to-`@story_link` assertions still prove it renders.
- **Files modified:** `hosts/operator/test/catalog_reload_test.exs`
- **Verification:** `bin/verify_operator_host` green (136 passed).
- **Committed in:** `cb2d5ce`

**3. [Rule 1 - Bug] Inline ManyJourneysBook needed a Story inside its own namespace**
- **Found during:** Task 3, cardinality test
- **Issue:** `Catalog.build` rejects a declared Story whose module is not under the Book's namespace (`:story_not_found`), so the shared `CanonFixtures.Book.JourneyFixture` could not be listed by an inline `ManyJourneysBook`.
- **Fix:** Defined `Fablebook.BookLiveCardinalityTest.ManyJourneysBook.JourneyFixture` (story id `journey_fixture`) and aliased `ManyJourneysBook` so the unqualified reference resolves to the nested module.
- **Files modified:** `test/fablebook/book_live_cardinality_test.exs`
- **Verification:** `mix test test/fablebook/book_live_cardinality_test.exs` green.
- **Committed in:** `cb2d5ce`

---

**Total deviations:** 3 auto-fixed (3 bugs)
**Impact on plan:** All three preserve the plan's intent; each re-bases an assertion invalidated by the intended childless-sidebar reachability change onto a canon or membership equivalent, so no coverage is lost.

## `.scenario-link` disposition (recorded)

- The childless sidebar emits no Scenario link. `controls_security_test.exs` and `controls_url_test.exs` lost their `.scenario-link[aria-current=page]` assertions; the selection cue is asserted instead on the canon detail's `.journey-link[aria-current="page"]` in `journey_catalog_test.exs` and `book_live_cardinality_test.exs`.
- `operator_host_test.exs`'s `multi_journey_fixture` Scenario-link count and both Scenario hrefs were retired because the `selected_entry` assertions already cover the selected Story.
- The `.scenario-link` stylesheet rules and the stylesheet-reading contrast assertion stay untouched (unused by markup).
- `scenario_controls` and `scenario_empty_controls` remain reachable by URL after losing their sidebar link.

## Red Window (recorded honestly)

- The browser `e2e` leg goes red at Task 3 because the vanilla browser tests still assert `.scenario-link`; it stays red through 31-03 until 31-04 repoints those assertions. `bin/verify_e2e` was **not run** locally (Node/Playwright browser lane); it is recorded as expected red, never as a pass, and the phase PR must not merge while it is red. The local non-browser lanes (`bin/verify_operator_host`, `mix ci`) are green.

## Known Stubs

None. The `journey_previews` map remains in `lib` intentionally until 31-04 and is not a stub.

## Verification

- `mix ci` green (1500 tests, 10 excluded; format, compile, Credo strict, xref cycles, docs, root suite).
- `bin/verify_operator_host` green (136 passed; production boundary and compiled-ID checks pass).
- `cd hosts/operator && MIX_ENV=test mix fablebook.manifest --check` green.
- `mix test test/fablebook/book_live_cardinality_test.exs --warnings-as-errors` green.
- `mix test test/contract/asset_drift_test.exs test/contract/style_attr_test.exs --warnings-as-errors` green.
- No Signal hex in `assets/css/fablebook.css`; `journey_previews` still present in `lib`; no `test/contract/**` or `test/planning/**` path touched.

## Self-Check: PASSED

- Verified `hosts/operator/test/journey_catalog_test.exs` exists.
- Verified commits `e1b6f5e`, `4bdf28c`, `cb2d5ce` and `95a1119` are ancestors of HEAD.
