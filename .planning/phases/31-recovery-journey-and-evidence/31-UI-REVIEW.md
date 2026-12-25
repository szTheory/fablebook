# Phase 31 — UI Review

**Audited:** 2026-12-22
**Baseline:** `31-UI-SPEC.md` (approved 2026-12-22), plus `GLOSSARY.md` and `OWNER-UX-FEEDBACK.md`
**Screenshots:** Local review artifacts from the exact-head checkout (`fcb2d9f`, operator host on `127.0.0.1:4021`, captured 2026-12-22 20:17, 15 full-page captures in `/tmp/fb-31-review/`). This audit's CLI capture block found **no Fablebook dev server** on 3000/5173/8080 — the listeners present (3000 SquadUP, 4000 Playstead, 4002 Scrypath) are unrelated apps, so the phase's own exact-head captures were used instead. UI code is identical between `fcb2d9f` and the docs-only head `05d8e20`.
**Interaction captures:** off (`workflow.ui_interaction_capture` is false)

---

## Pillar Scores

| Pillar | Score | Key Finding |
|--------|-------|-------------|
| 1. Copywriting | 3/4 | Copy matches the contract verbatim, but the step index renders duplicated numbering (`1. 1. …`). |
| 2. Visuals | 3/4 | Strong hierarchy; the Journeys listing heading has `aria-current` but no visible active marker, and Story routes lost the sidebar bookmark cue. |
| 3. Color | 4/4 | Exactly the five approved hex values; zero Signal in chrome; no inline styles; contrast passes. |
| 4. Typography | 4/4 | Exactly five sizes (13/14/16/20/24) and two weights (400/600). |
| 5. Spacing | 3/4 | Exact approved scale, but a ~185px dead warm band appears above content on short mobile pages, and `scroll-margin-top` sits on the wrong element. |
| 6. Experience Design | 3/4 | State coverage, fail-closed build and focus management are solid; the responsive dead band and the active-cue gap degrade wayfinding. |

**Overall: 20/24**

---

## Top 3 Priority Fixes

1. **Step index duplicates its numbers** — `lib/fablebook/book_live.ex:732` renders `<ol class="journey-step-index">` with link text `{step.number}. {step.title}` while the `<ol>` already emits a decimal marker, so users see `1. 1. Report a problem at the stop`. It reads as broken on a primary navigation element at every width. — Drop `{step.number}. ` from the index link text and keep the `<ol>` marker (matches the UI-SPEC's `padding-left: 24px` intent), or add `list-style: none` to `.journey-step-index` and keep the explicit number. Not both.

2. **Dead warm band above content on short mobile pages** — On the Journeys listing and Book overview at ≤767px, a ~185px `#F6F4EF` band sits between the collapsed sidebar and the content. `assets/css/fablebook.css:39-56` sets `.ui-catalog { min-height: 100vh }` with `.catalog-sidebar { align-self: start }`; the mobile block (`:1567-1578`) sets the sidebar to `height: auto` but leaves `align-self: start`, so the grid's stretched first row shows the host body background (`hosts/operator/priv/static/assets/app.css:43`). It does not appear on tall pages (Journey detail). — In the `@media (max-width: 767px)` block, size the rows explicitly, e.g. `.ui-catalog { grid-template-rows: auto 1fr; }`, so the sidebar row is content-height and the main row absorbs the remainder.

3. **Visible active cue is missing on the Journeys listing and Story routes** — On `?view=journeys`, the sidebar `Journeys` heading carries `aria-current="page"` (`book_live.ex:548-555`) but no marker/border, because the `aria-current` style block (`fablebook.css:341-365`) does not include `.catalog-collection-heading a`. On Story/Scenario workbench routes (`/journey/:story_id`), no sidebar item is marked at all: `current_component={@selected_screen && @selected_screen.id}` (`book_live.ex:574`) is `nil` on the Story route, and the childless Journeys group removed the old Scenario child cue. The owner feedback ledger explicitly asks to keep the active sidebar bookmark visible. — Add `.catalog-collection-heading a[aria-current="page"]` to the marker/border rule set, and pass the selected Story as `current_component` on Story routes so the Screens link carries the cue.

---

## Detailed Findings

### Pillar 1: Copywriting (3/4)

Contract copy is matched exactly:
- Listing h1 `Journeys`, description `A job shown end to end as an ordered set of Scenarios.`, proposal note, empty copy `No Journeys are listed for this Book.` (`book_live.ex:603-625`).
- Detail breadcrumb `Logistify / Journeys / Dispatcher recovery`, h1, body, meta `Job: Run the dispatch day · Started by: Drivers`, status badge, `Steps`, `End of journey.` (`book_live.ex:694-773`).
- Step copy matches the canon entry and the UI-SPEC step table verbatim (`hosts/operator/design/product/journeys/dispatcher-recovery.md`), including the canon action strings `Report a problem`, `Nobody was there`, `Reassign`, `Reassign`.
- Defensive empty Journey `This Journey declares no steps.` (`book_live.ex:727-729`); missing job/persona fall back to raw ids (`book_live.ex:1607-1625`); count pluralizes `1 step` / `{n} steps` (`:1602-1605`).

**WARNING — duplicated step numbering.** `book_live.ex:732` puts `{step.number}. {step.title}` inside a default-marked `<ol>` (`.journey-step-index` has no `list-style: none`, `fablebook.css:558-568`), producing `1. 1. Report a problem at the stop`, `2. 2. Tell dispatch the stop failed`, … at 1280, 390 and 320. Confirmed in the rendered captures. This is the only copy defect; everything else matches the contract.

### Pillar 2: Visuals (3/4)

- Clear focal point: the detail h1 and the listing card; the five-step index and first frame sit within the 1280×720 first viewport; the overview opens on the Book with its Journeys and Screens collections.
- Hierarchy is carried by size/weight (24/20/16/14/13; 400/600), not color noise. No icon-only controls; the Browse disclosure is a text control.
- Board and driver Scenarios render faithfully inside the Canvas frames (dark failed board in both the Journey frame and the standalone workbench; light happy board in both), so the frames are not a visual inconsistency.

**WARNING — no visible active marker on the Journeys listing.** The `Journeys` sidebar heading link is `aria-current="page"` on the listing but styled only like a link (underline) and a collection heading (weight), so no current marker/border appears anywhere in the sidebar. The Book overview and the Journey detail both show the bookmark + border; the listing does not. (`book_live.ex:548-555`; `fablebook.css:133-139`, `341-365`.)

**WARNING — Story/Scenario routes lost the sidebar bookmark.** On `/journey/dispatch_board?scenario=…` no sidebar row is current (the selected Scenario tab in `.scenario-navigation` and the breadcrumb are the only cues). This follows from the childless Journeys group plus `current_component` being `nil` on Story routes (`book_live.ex:574`, Story route at `:1438`). The task remains completable, but it regresses the owner feedback lesson "Keep the active sidebar bookmark marker visible."

### Pillar 3: Color (4/4)

- Chrome CSS uses exactly the five approved values, counted from `assets/css/fablebook.css`: `#17181c` (48), `#d9d6ce` (27), `#37393f` (22), `#fff` (17), `#f6f4ef` (12). No `#B42318` use (no destructive action), no rogue hex, no `rgb()`.
- Zero Signal (`#F0501E`) in the chrome stylesheet and in the Journey markup; Signal appears only inside the embedded Canvas frames, as contracted.
- No `style=` attribute and no `<style>` block in `book_live.ex` (the `style_attr_test` contract holds).
- Contrast: ink `#17181c` on white 17.74:1; muted ink `#37393f` on white 11.54:1; muted ink on `#f6f4ef` 10.50:1. The status badge is always visible text with the border as a secondary cue. Accent is reserved for current markers, focus, primary text and the action-link border.
- Note: the mobile dead band is an unintended large secondary surface, but it is a grid-layout defect (scored under Spacing), not a token choice.

### Pillar 4: Typography (4/4)

- Exactly five sizes (`13/14/16/20/24`) and two weights (`400/600`) across the whole chrome; no arbitrary sizes/weights.
- The five-size scale is the documented owner-approved exception inherited from Phases 10/25/26; Phase 31 adds none.
- Roles match the contract: metadata/step count/meta/badge 13px; body/description/links 14px; listing description 16px; card title/step heading 16px/600; `Steps` 20px/600; page titles 24px/600.
- System monospace only for id fallbacks; no chrome text below 13px.

### Pillar 5: Spacing (3/4)

- Spacing values are exactly the approved scale plus the 12px exception: `4, 8, 12, 16, 24, 32, 48` (and one 1px border). No arbitrary `[...]` values.
- Component geometry matches: card 16px padding/1px hairline/4px radius; status badge `4px 8px`; action link `8px 16px`, 44px min height, 1px ink border; frames 680px min height; `.journey-view` cap 1280px; `.journey-steps` cap 960px; mobile breakpoint 767px.

**WARNING — dead band on short mobile pages.** See Top Fix #2. Visible on the listing and overview at 390px; absent on the tall detail. Root cause is the stretched grid row plus `align-self: start` on the collapsed sidebar exposing the host `#f6f4ef` body background.

**WARNING — `scroll-margin-top` is on the wrong element.** `fablebook.css:582` puts `scroll-margin-top: 16px` on `.journey-step-list > li`, but the fragment target is the `<h3 id="journey-step-{n}" tabindex="-1">` (`book_live.ex:737`). Fragment/action-link navigation therefore scrolls the heading flush to the viewport top, not the contracted 16px offset. Move the property to `.journey-step-list h3`.

### Pillar 6: Experience Design (3/4)

- State coverage is strong: empty listing, empty overview collection, defensive empty Journey, fail-closed build on a missing Scenario, raw-id fallbacks, terminal step with no action. No skeleton/spinner is correct per contract (server-rendered); frames keep the shipped Canvas loading/error behavior.
- Interaction/accessibility: no `phx-*`/hook/form on the Journey page; links are the only interactive elements; 2px ink focus ring at 4px offset; step headings are fragment focus targets (`tabindex="-1"`); status is visible text; no motion beyond the inherited hover; reduced-motion satisfied.
- Responsive: 320px detail has no horizontal scroll; headings, index and action labels wrap; long-name regression is covered by the vanilla fixture and the e2e leg.

**WARNING — wayfinding and responsive defects degrade the experience.** The missing active cue on the listing and Story routes (Top Fix #3) makes "where am I" rely on the breadcrumb alone, and the mobile dead band pushes the first useful content below an empty block on the two short surfaces. Neither breaks the read-only walkthrough, but both are visible quality regressions the owner review should catch.

---

## Minor Recommendations (beyond Top 3)

4. **Move `scroll-margin-top` to the h3** (see Pillar 5) — one-line CSS move; restores the contracted fragment offset for the step index and action links.
5. **Reconcile the listing grid wording.** The UI-SPEC says "768–1279px: the listing grid is 2–3 columns", but with the 256px sidebar the main is ~448px at 768px, so `minmax(280px,1fr)` yields one column until ~896px. The rendered behavior is correct; the contract wording (or the breakpoint) should be tightened so the 768px review expectation is accurate.
6. **Review-capture note.** Full-page captures of tall pages (board/driver at 1280) show the sticky sidebar's warm area below 100vh; this is a screenshot artifact of `position: sticky; height: 100vh`, not a user-visible defect. Do not treat it as a finding in future review sets.

---

## Registry Safety

Not applicable — no `components.json` (Elixir/Phoenix project) and the UI-SPEC lists no third-party registry. Skipped per the registry-audit gate.

---

## Files Audited

- `.planning/phases/31-recovery-journey-and-evidence/31-UI-SPEC.md` (baseline)
- `.planning/phases/31-recovery-journey-and-evidence/31-01-SUMMARY.md` … `31-05-SUMMARY.md`
- `.planning/phases/31-recovery-journey-and-evidence/31-CONTEXT.md`, `31-UAT.md`
- `.planning/references/OWNER-UX-FEEDBACK.md`, `GLOSSARY.md`
- `lib/fablebook/book_live.ex` (sidebar, listing, detail, step rendering, helpers)
- `lib/fablebook/catalog_components.ex` (component current-cue)
- `assets/css/fablebook.css` (verified byte-identical to `priv/static/fablebook.css`)
- `hosts/operator/design/product/journeys/dispatcher-recovery.md`
- `hosts/operator/design/product/personas/persona-driver.md`, `hosts/operator/design/product/jobs/job-dispatcher.md`
- `hosts/operator/lib/operator_host.ex`, `hosts/operator/priv/static/assets/app.css`
- `hosts/operator/test/journey_catalog_test.exs`
- Screenshots: `/tmp/fb-31-review/` — overview (1280/768/390), journeys (1280/768/390), journey-detail (1280/768/390/320), foundations (1280), board happy/failed (1280), driver next-stop/failed-reason (390)
