---
phase: 30-driver-app-screens
reviewed: 2026-12-22T19:50:42Z
depth: standard
files_reviewed: 17
files_reviewed_list:
  - bin/verify_operator_host
  - bin/verify_operator_host_prod
  - hosts/operator/lib/operator_host/components/failed_reason.ex
  - hosts/operator/lib/operator_host/components/hand_over.ex
  - hosts/operator/lib/operator_host/components/stop_screen.ex
  - hosts/operator/priv/static/assets/app.css
  - hosts/operator/storybook/driver_app.ex
  - hosts/operator/storybook/operator_book.ex
  - hosts/operator/test/canon_copy_test.exs
  - hosts/operator/test/canon_test.exs
  - hosts/operator/test/catalog_reload_test.exs
  - hosts/operator/test/catalog_ui_test.exs
  - hosts/operator/test/dispatch_board_test.exs
  - hosts/operator/test/driver_app_test.exs
  - hosts/operator/test/fixtures/bundles/bulk_reassignment.json
  - hosts/operator/test/fixtures/manifest/components.json
  - hosts/operator/test/fixtures/manifest/index.json
findings:
  critical: 1
  warning: 2
  info: 6
  total: 9
status: issues_found
---

# Phase 30: Code Review Report

**Reviewed:** 2026-12-22T19:50:42Z
**Depth:** standard
**Files Reviewed:** 17
**Status:** issues_found

## Summary

The driver components, Story, CSS, tests and verification scripts are mostly sound. Escaping is correct (the hostile-address and hostile-label tests pass), there is no `raw/1`, no inline `style=`, no `phx-*` and no `JS.*`; the driver root is `.lx-driver-screen` and the board's `.lx-driver` cell class is intact; the driver CSS sits before `.lx-board {` and uses canon role values; the driver and board tests, canon tests, canon-copy tests, catalog UI tests and generic bundle tests all pass locally.

One ship-blocking defect: the committed manifest fixture is stale. `hosts/operator/test/fixtures/manifest/index.json` records the `driver_app` Story and all ten driver Scenarios three lines earlier than the compiled source, because the 3-line moduledoc addition in commit `c81c3c9` landed after the manifest regeneration in `7f082b2`. `MIX_ENV=test mix fablebook.manifest --check` exits 1, `hosts/operator/test/bundle_test.exs:493` fails, and `bin/verify_operator_host` runs that test in its first batch, so the phase's own verification gate is red on the final head. The `30-VALIDATION.md` line 52 and `30-SECURITY.md` T-30-09 claims that `--check` is green are false.

Beyond that, the stop component has two robustness gaps (the `skeletons` count is ignored, and `message` + `address` can produce two `<h1>`s), plus a handful of low-severity quality and contract-clarity items. No security vulnerabilities were found in the reviewed code.

## Critical Issues

### CR-01: Committed manifest fixture is stale for every `driver_app` row

**File:** `hosts/operator/test/fixtures/manifest/index.json:1`
**Issue:** The fixture records the `driver_app` Story `source.line` as 49 and the ten Scenario lines as 84/118/146/170/191/221/253/280/309/339. The compiled catalog reports 52 and 87/121/149/173/194/224/256/283/312/342 — all exactly three lines later. The 3-line moduledoc addition in `c81c3c9` ("docs(30): record the UI audit and its corrections") landed after the manifest regeneration in `7f082b2`, and the fixture was not regenerated. Proof:

- `MIX_ENV=test mix fablebook.manifest --check` prints `** (Mix) Manifest check failed: Committed Manifest output is missing or stale` and exits 1.
- `MIX_ENV=test mix test test/bundle_test.exs:493` fails on `assert :ok == Testing.assert_manifest_current(...)` with `files: %{"index.json" => "stale"}`.
- `bin/verify_operator_host` runs `bundle_test.exs` in its first batch, so the phase gate is red.

`components.json` is already identical to the regenerated output; only `index.json` drifts.
**Fix:**
```bash
cd hosts/operator && MIX_ENV=dev mix fablebook.manifest
cd hosts/operator && MIX_ENV=test mix fablebook.manifest --check
cd /Users/jon/projects/fablebook && bin/verify_operator_host
```
Commit the regenerated `index.json` (do not hand-edit it) and correct the `30-VALIDATION.md` / `30-SECURITY.md` claims to match the rerun.

## Warnings

### WR-01: `skeletons` is declared as a count but used as a boolean; the template always renders five squares

**File:** `hosts/operator/lib/operator_host/components/stop_screen.ex:19` and `:69-76`
**Issue:** `attr(:skeletons, :integer, default: 0)` implies a count, but the template gates with `:if={@skeletons > 0}` and hardcodes `:for={_ <- 1..5}`. `driver_loading` passes `skeletons: 1` and gets five squares; a caller passing `skeletons: 3` also gets five. Separately, `aria-busy="true"` is keyed only to `@state == :loading`, so a caller can render the skeleton group in a non-loading state without the busy signal. The current loading screen matches the UI-SPEC (five squares, `aria-busy`), but the contract and the behavior disagree.
**Fix:** Either honor the count and pass the real number:
```heex
<span :for={_ <- 1..@skeletons//1} class="lx-driver-stop" data-stop="skeleton"></span>
```
with `skeletons: 5` in `driver_loading`, or change the attr to a boolean/atom and derive `aria-busy` from the same condition. Add a test that `skeletons: 3` renders three squares (or that non-integers are rejected) so the contract is guarded.

### WR-02: The stop shell can render two `<h1>` elements when both `message` and `address` are set

**File:** `hosts/operator/lib/operator_host/components/stop_screen.ex:47-52`
**Issue:** `message` and `address` are independent optional attrs, and each renders `<h1 class="lx-driver-title">`. Every current Scenario uses one or the other, so the one-heading regression tests pass, but the component contract permits both. A future Scenario that adds an address to an error/empty state would silently emit two h1s, violating the UI-SPEC's "One `h1` per screen" rule.
**Fix:** Make the two mutually exclusive, for example:
```heex
<h1 :if={@address && !@message} class="lx-driver-title">{@address}</h1>
```
and document the rule; add a regression test that `message` + `address` still produces exactly one heading.

## Info

### IN-01: Primary button text uses Panel, while the UI-SPEC says Paper

**File:** `hosts/operator/priv/static/assets/app.css:373` (UI-SPEC line 408)
**Issue:** `.lx-driver-primary` sets `color: var(--lx-panel)` (#ffffff), but the approved UI-SPEC's Primary row says "Ink ground; Paper text" (`--lx-paper`, #f4f6f8). The UI review's Pillar 3 assumes Paper is used only by the signature, so the two phase artifacts disagree. The visual delta is small and the canon-value test does not catch it because both are canon colors.
**Fix:** Use `color: var(--lx-paper)`, or amend the UI-SPEC to Panel and record the change.

### IN-02: `citation_pointer/1` is duplicated in three modules

**File:** `hosts/operator/lib/operator_host/components/stop_screen.ex:105-106`, `hand_over.ex:57-58`, `failed_reason.ex:43-44`
**Issue:** The same two-clause private helper is copied three times. A change to the citation shape (for example, `%{pointer: ...}` becoming a struct) would have to be made in three places.
**Fix:** Extract a small `@moduledoc false` helper module, or share it through the component `use`; low priority.

### IN-03: Redundant `:if` on the instruction `:for`

**File:** `hosts/operator/lib/operator_host/components/stop_screen.ex:54-61`
**Issue:** `<p :for={line <- @instruction} :if={@instruction != []} ...>` — the `:for` already renders nothing for an empty list, so the loop-invariant `:if` is dead and suggests a condition that does not exist.
**Fix:** Drop `:if={@instruction != []}`.

### IN-04: `StopScreen` advertises delegated-only attributes

**File:** `hosts/operator/lib/operator_host/components/stop_screen.ex:20-22`
**Issue:** `title`, `summary` and `reasons` are declared on `StopScreen.stop/1` but never used by the `:stop` branch; they exist only to pass through to `HandOver` and `FailedReason`. The `driver_app` component metadata (`components.json`) therefore advertises them for every `screen` value, so a catalog consumer setting `title` on a `:stop` screen sees nothing.
**Fix:** Document the per-`screen` applicability in the attr docs, or split the public contract so each `screen` value carries its own attrs; at minimum, add a test that the `:stop` branch ignores them intentionally.

### IN-05: No dark-scheme token block for the driver root

**File:** `hosts/operator/priv/static/assets/app.css:268-283`; `hosts/operator/lib/operator_host/components/stop_screen.ex:8`
**Issue:** `attr(:scheme, :string, required: true)` accepts any value and `data-scheme` is rendered, but only `.lx-driver-screen[data-scheme="light"]` defines the `--lx-*` variables. A `scheme: "dark"` driver Scenario would render with undefined tokens (no border/background, inherited text color), silently. The UI-SPEC scopes the driver to light, so this is latent.
**Fix:** Constrain the attribute to a documented `["light"]` set (or add a dark block if dark is intended) and add a test that a non-light scheme is rejected or styled.

### IN-06: The declared Id typography role is unbuilt

**File:** `hosts/operator/storybook/driver_app.ex:44-46`
**Issue:** The UI-SPEC declares an Id role (16px / 400 / 22px, Red Hat Mono, `LGX-NNNN-DE`, never wrapped), but no driver Scenario renders an id and there is no `.lx-driver-id` rule; the Red Hat Mono face is unused by the driver. The Story doc records this as a reasoned difference and the UI review accepted it (3/4 Typography), so it is documented rather than a surprise. It remains a contract gap.
**Fix:** Add an id to one Scenario with a `.lx-driver-id` rule, or formalize the Story-scoped waiver in the Story's `waiver` metadata and UI-SPEC so the gap is explicit and tested.

---

_Reviewed: 2026-12-22T19:50:42Z_
_Reviewer: Claude (gsd-code-reviewer)_
_Depth: standard_
