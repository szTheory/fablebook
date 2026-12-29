---
phase: 35-design-system-as-a-brand-book
fixed_at: 2026-12-29T15:30:00Z
review_path: .planning/phases/35-design-system-as-a-brand-book/35-REVIEW.md
iteration: 1
findings_in_scope: 14
fixed: 13
skipped: 1
status: partial
---

# Phase 35: Code Review Fix Report

**Fixed at:** 2026-12-29T15:30:00Z
**Source review:** `35-REVIEW.md`
**Iteration:** 1

**Summary:**
- Findings in scope: 14 (9 warnings, 5 info)
- Fixed: 13 (IN-02 and IN-03 in part)
- Skipped: 1 (WR-09, declined)
- Also fixed: the focus item in `deferred-items.md` (not a review finding)

Work was done in the main checkout on `ui-feedback-and-phase-35-contract`, one commit per item.

## Fixed Issues

### WR-01: The motion demo plays a hard-coded Logistify duration and curve while its caption states the canon's

**Files modified:** `scale.ex`, `assets/css/fablebook.css`, `priv/static/fablebook.css`, `foundations_scale_test.exs`, `35-UI-SPEC.md`
**Commit:** b4512fa
**Applied fix:** The demo plays only when the canon declares the timing the keyframes hold (200ms, the declared curve). Otherwise it rests and the caption gives values without claiming movement.

### WR-02: Color tokens outside the pinned names disappear, and the page can claim none are declared

**Files modified:** `palette.ex`, `foundations_palette_test.exs`
**Commit:** 974c4e0
**Applied fix:** Every color token no named group draws, other than contrast pairs, is shown as a field.

### WR-03: Shares that do not sum to 100 erase every declared percentage and still read as proportions

**Status:** fixed: requires human verification (logic)
**Files modified:** `palette.ex`, `foundations_palette_test.exs`, `35-UI-SPEC.md`
**Commit:** 8134b18
**Applied fix:** Decimal shares parse. With equal segments the intro drops its proportion sentence and each role keeps its whole description.

### WR-04: A type specimen declared in `rem` is clipped

**Files modified:** `foundations.ex`, `foundations_type_test.exs`
**Commit:** de44f9b
**Applied fix:** The specimen box and baseline are computed in rem when the size is in rem.

### WR-05: Keyboard reveal cannot show a focused control when the Canvas frame is taller than the viewport

**Files modified:** `assets/js/fablebook.js`, `priv/static/fablebook.js`, `operator_browser_test.exs`
**Commit:** 2b00044
**Applied fix:** The parent page is corrected by the control's own position, is left alone when the control is already visible, and does not move for pointer focus. Both browser tests failed before the fix.

### WR-06: The motion demo loops forever with no way to pause or stop it

**Files modified:** `assets/css/fablebook.css`, `priv/static/fablebook.css`, `foundations_scale_test.exs`, `35-UI-SPEC.md`
**Commit:** a516eda
**Applied fix:** It plays twice (4s) and rests.

### WR-07: Fixed 96px status chips and 72px spacing columns clip other canons' values

**Files modified:** `palette.ex`, `scale.ex`, `assets/css/fablebook.css`, `priv/static/fablebook.css`, two root tests, `35-UI-SPEC.md`
**Commit:** 3e94fd9
**Applied fix:** 96px and 72px are now minimums; chips grow with the word and columns with the bar. A rendered check at 320px and 1280px showed every word inside its chip, 96px bars at full width and no page overflow.

### WR-08: The library prints "Orange is artwork, never a status." for any signal color

**Files modified:** `catalog.ex`, `foundations.ex`, `palette.ex`, `catalog_artwork.ex`, `README.md`, three root tests, `35-UI-SPEC.md`
**Commit:** 54811e0
**Applied fix:** Two new pre-release Book options, `signal_note:` and `type_samples:`. The operator Book declares the previous copy, so its page is unchanged. These are new public options; the owner may want to confirm the names.

### IN-01: A passing pair can be marked "Below minimum"

**Status:** fixed: requires human verification (logic)
**Files modified:** `foundations.ex`, `foundations_contrast_test.exs`, `catalog_ui_test.exs`
**Commit:** 16be4f4
**Applied fix:** The mark comes from the computed ratio, as in the canon loader. The host fixture for a failing pair now sets the computed ratio as well as the stated one, with the same assertions.

### IN-02: Look book mistakes are silent or unspecific

**Status:** fixed in part
**Files modified:** `catalog.ex`, `catalog_look_book_test.exs`
**Commit:** bb469b3
**Applied fix:** A malformed `look_book:`, `signal_note:` or `type_samples:` is named in the error.
**Declined:** warnings for unresolved Scenario ids and unloadable component modules. The catalog has no channel for Book declaration warnings; adding one is a design change.

### IN-03: A Book without `look_book:` still shows an empty Look book section

**Status:** fixed in part
**Files modified:** `look_book.ex`, `catalog_ui_test.exs`, `35-UI-SPEC.md`
**Commit:** 3b55ce1
**Applied fix:** The intro sentence is dropped when there are no plates.
**Declined:** omitting the section. The approved UI contract and a host test require the empty sentence.

### IN-04: "Look book" is not in the glossary

**Files modified:** `GLOSSARY.md`
**Commit:** 2d23077
**Applied fix:** Added **Look book** and **Plate**. The wording is new vocabulary for the owner to confirm.

### IN-05: The inside-band label is drawn in ink on any wide segment

**Files modified:** `palette.ex`, `foundations_palette_test.exs`
**Commit:** cd51715
**Applied fix:** A segment is labelled only when ink on it reaches 4.5:1. The operator labels are unchanged.

## Skipped Issues

### WR-09: Impossible-state guard — contrast states the canon loader rules out

**File:** `lib/fablebook/catalog_components/foundations.ex`
**Reason:** declined. It is a necessity finding, and the approved UI contract asks for these states. The reason for keeping them is recorded as note 13 in `35-UI-SPEC.md` (commit fc983ef), which the reviewer offered as the alternative.
**Original issue:** `Canon.load/1` rejects missing pairs, missing ratios and failing ratios, so those page states cannot occur from a loaded canon.

## Deferred item: a Tab stop with no visible focus (WCAG 2.4.7)

**Files modified:** `assets/js/fablebook.js`, `assets/css/fablebook.css`, both `priv/static` copies, `operator_browser_test.exs`, `deferred-items.md`, `35-UI-SPEC.md`
**Commit:** 19dc859
**Applied fix:** A chrome-only rule is not possible: no selector in the parent page matches a frame whose document has focus. The Canvas hook marks its frame with `data-fablebook-focus` and the chrome stylesheet draws the ring from it, including on the Book view Canvas. No host code changed. The two ring tests failed before the fix.

## Verification

All in the main checkout except where noted, on commit `fc983ef`, natively on macOS with Elixir 1.20.4 and OTP 29. No hosted CI ran; nothing was pushed.

| Command | Result |
|---------|--------|
| `bin/pre_push` | pass |
| `mix test --warnings-as-errors` | pass: 1528 passed (34 properties, 1494 tests), 16 excluded |
| `bin/verify_e2e` | pass: vanilla 11, operator 28 |
| `bin/verify_operator_host`, from the temporary worktree `fablebook-35-reload`; removed afterwards | pass: 69 and 150 passed, production verification passed |
| `bin/verify_vanilla_host` | pass: 55 passed, 11 excluded |
| `mix dialyzer` | pass: 0 errors |

No file under `test/contract` or `test/planning` changed (ADR 0021). No visual baseline was accepted.

The review preview on port 4060 still serves the code from before these fixes and needs a restart before the visual review. It and the preview on port 4055 were left running.

---

_Fixed: 2026-12-29T15:30:00Z_
_Fixer: Claude (gsd-code-fixer)_
_Iteration: 1_
