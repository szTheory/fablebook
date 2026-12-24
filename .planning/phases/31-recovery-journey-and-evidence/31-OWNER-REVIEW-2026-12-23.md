# Phase 31 — Owner review record, 2026-12-23

The owner reviewed the running preview throughout the day. This record lists what the review
changed, in commit order, and what it added to the phase's evidence. The verbatim directions are
in `.planning/intent/sources/` as INT-20261223-05 to INT-20261223-11.

## What the review changed

| Commit | Change |
|--------|--------|
| `fa45405` | One curated design language for the catalog chrome: type ladder, hairline separation, one accent rail. |
| `2987556` | Foundations rebuilt as a visual reference; the sidebar ordered by Foundations, Journeys, Screens. |
| `ca4a3ab` | Foundations tightened into one editorial ladder; boxes removed from type specimens and contrast pairs. |
| `1d14dfc` | An explicit Light choice overrides a dark system preference. |
| `4e0e2c1` | The dispatcher detail renders as a real screen: semantic status chip, real action buttons, record-shaped facts, no "Illustrative" scaffolding. |
| `bf4711b` | Driver screens name the stop they act on; the board fills the Canvas with no outer frame. |
| `a12aa93` | One appearance across chrome and Canvas; Stories declare their viewports; Screens and Journeys carry a Mobile/Desktop marker; the Canvas ground follows the theme. |
| final review commit | Platform declared per Story; the library copy rule bans scaffolding words; a host fidelity suite checks status tones, one-entity-one-truth and counts; the record formatters are shared. |

## What the review added to the evidence

- `hosts/operator/test/demo_fidelity_test.exs` — status tone, per-shipment consistency against the
  pinned records, and bulk counts versus rendered rows, with two reasoned waivers where the
  source itself cannot settle the value.
- `test/fablebook/rules_test.exs` — the copy rule now fails `Illustrative`, `Not provided in
  source`, `Sample data`, `Demo data`, `TODO`, `FIXME`, `placeholder` and `dummy` in visible text
  and in `aria-label`/`title`/`alt`/`placeholder`/`value`, and names the matched word.
- `hosts/operator/test/operator_browser_test.exs` — the board fills the Canvas with no clipped
  screen and no outer frame; the appearance picker repaints the Canvas.
- `GLOSSARY.md` — `Platform` and `Supported viewport` added; `Appearance` corrected to state that
  it overrides a scenario's declared color scheme.

## Phase 32 overlap

The viewport control, theme switch and Canvas theme propagation now exist. Phase 32 ("viewing
toolbar: viewport presets, theme switch and stepping") should plan against this implementation
rather than rebuild it; stepping and the remaining toolbar affordances are still open.

## December 24 correction

[Owner feedback](../../intent/sources/2026-12-24-01-device-icons-and-stepping.md) supersedes the platform markers. Sidebar icons use Story viewports, with the union of devices for a Journey. Fill is a Canvas mode. The picker uses labelled icons and both scenario arrows remain visible at the boundaries. The browser verified both directions and Tablet selection on the board and checked the driver at 390 px.
