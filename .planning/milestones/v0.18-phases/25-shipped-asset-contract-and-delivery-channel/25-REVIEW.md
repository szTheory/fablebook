---
phase: 25-shipped-asset-contract-and-delivery-channel
reviewed: 2026-12-20T07:39:15Z
depth: standard
files_reviewed: 16
files_reviewed_list:
  - assets/css/fablebook.css
  - assets/js/fablebook.js
  - bin/build_chrome_assets
  - bin/verify_root_dependency_boundary
  - lib/fablebook/assets.ex
  - lib/fablebook/book_live.ex
  - lib/fablebook/router.ex
  - mix.exs
  - test/contract/asset_css_content_test.exs
  - test/contract/asset_drift_test.exs
  - test/contract/asset_js_content_test.exs
  - test/contract/mount_literal_ast_test.exs
  - test/contract/tarball_test.exs
  - test/fablebook/assets_delivery_test.exs
  - test/fablebook/book_live_csp_nonce_test.exs
  - test/fablebook/router_canvas_test.exs
findings:
  critical: 0
  warning: 5
  info: 6
  total: 11
  necessity: 1
status: issues_found
---

# Phase 25: Code Review Report

**Reviewed:** 2026-12-20T07:39:15Z
**Depth:** standard
**Files Reviewed:** 16
**Status:** issues_found

## Summary

I reviewed the authored chrome CSS/JS, the digest asset plug, the router wiring and session MFA, the `BookLive` render tags, the package config, and the contract/delivery tests. The delivery path is sound: `Phoenix.Router.get(path, Fablebook.Assets, :css|:js)` dispatches through `Phoenix.Router.__call__/5` as `plug.call(conn, plug.init(opts))`, which matches `Fablebook.Assets.init/1` + `call/2` exactly; the digest route segment, `url/2`, and the session-carried `asset_base` agree; nonce propagation and the classic no-`defer`/`async` script tag are correct; the committed `priv/static` copies are byte-identical to `assets/`.

No Critical findings. Five Warnings and six Info items remain, led by a reduced-motion rule that collapses transitions but not animations, a sub-44px interactive target, a dead CSRF-skip call, a mobile disclosure that the package styles but cannot operate, and a tarball assertion that derives its expectation from the same config it verifies. The mobile-disclosure gap is explicitly deferred by `25-UI-SPEC.md:84` and already tracked as the top warning in `25-UI-REVIEW.md`; the fix belongs to Phase 26 or an owner scope decision.

## Warnings

### WR-01: Reduced-motion rule collapses transitions but leaves animations running

**File:** `assets/css/fablebook.css:1158-1168`
**Issue:** The `@media (prefers-reduced-motion: reduce)` block sets `scroll-behavior` and `transition-duration` only. It does not set `animation-duration`/`animation-iteration-count`, so any CSS keyframe animation inside `.ui-catalog` or `.canvas-document` (the rule deliberately targets rendered Scenario content) still runs at full speed for a reduced-motion user. ADR 0025 lists "any movement that survives reduced motion" as a banned outcome, and this rule's own scope claims to cover canvas content. The CSS contract test only checks that the selectors are scoped (`test/contract/asset_css_content_test.exs:65-80`), not that motion is actually disabled.
**Fix:**
```css
@media (prefers-reduced-motion: reduce) {
  .ui-catalog *,
  .ui-catalog *::before,
  .ui-catalog *::after,
  .canvas-document *,
  .canvas-document *::before,
  .canvas-document *::after {
    animation-duration: 0.01ms !important;
    animation-iteration-count: 1 !important;
    scroll-behavior: auto !important;
    transition-duration: 0.01ms !important;
  }
}
```
Then re-run `bin/build_chrome_assets`.

### WR-02: `.book-overview-scenarios li > a` is a 36px interactive target

**File:** `assets/css/fablebook.css:440-445`
**Issue:** `min-height: 36px` contradicts the declared 44px floor (`25-UI-SPEC.md:103`, "every interactive target is at least 44px high") and makes secondary Scenario links smaller than every other nav row. Already recorded as priority fix #2 in `25-UI-REVIEW.md`.
**Fix:** raise to `min-height: 44px` and rebuild the committed copy.

### WR-03: Impossible-state guard — CSRF skip on a GET-only asset route

**File:** `lib/fablebook/assets.ex:37`
**Category:** necessity
**Issue:** `put_private(:plug_skip_csrf_protection, true)` cannot have any effect. The asset routes are `Phoenix.Router.get` only (`lib/fablebook/router.ex:78,83`), and `Plug.CSRFProtection` treats `HEAD GET OPTIONS` as unprotected before it ever consults this private flag (`deps/plug/lib/plug/csrf_protection.ex:111,425-426`). The guarded state (a CSRF check on this request) cannot occur.
**Fix:** remove the `put_private/3` line. If the intent was defensive, record the GET-only invariant instead of a dead branch.

### WR-04: Mobile `Browse`/`Attrs` disclosures are styled and emitted but no shipped script operates them

**File:** `assets/css/fablebook.css:1022-1057,1100-1126`; `lib/fablebook/book_live.ex:499-510,799-808`; `assets/js/fablebook.js:134-138`
**Issue:** The markup renders `#catalog-navigation-toggle` and `#scenario-attrs-toggle` with the `hidden` attribute, and the stylesheet reveals them only under `:not([hidden])` and `.scenario-inspector.is-open`. Nothing in the shipped bundle removes `hidden` or toggles `aria-expanded`/`.is-open`: `window.FablebookHooks` registers only `FablebookCanvas`, `FablebookCopyScenario`, and `FablebookJourneySteps`. Only the operator dogfood copy implements the toggles (`hosts/operator/priv/static/assets/app.js:129-193`). A host that links only the package therefore cannot open the mobile inspector, making the primary "Copy as scenario" CTA unreachable at ≤767px, and the shipped CSS rules for those states are unreachable. `25-UI-SPEC.md:84` explicitly defers this to host JS, so this is a scope decision rather than a code defect to fix inline; it is flagged here because the shipped stylesheet and the CSS contract test (`test/contract/asset_css_content_test.exs:11,89`) assert the selectors as part of the shipped surface.
**Fix:** close it in Phase 26 by shipping the disclosure logic (a fourth hook or installer-emitted script) or by amending the UI-SPEC Interaction Contract to assign it to the host and adding a Phase 26 acceptance check.

### WR-05: Tarball test derives the expected asset set from the same `package.files` it verifies

**File:** `test/contract/tarball_test.exs:108-114,159-161`
**Issue:** `expected_files/0` builds the expected asset list with `packaged_assets/0`, which filters `@assets` by `Mix.Project.config()[:package][:files]`. If `priv/static/fablebook.css` or `.js` is dropped from `mix.exs` `package.files`, both the expectation and the built tarball omit it, so `file_violations/2` reports nothing and the test passes — yet `Fablebook.Assets` reads both files at compile time (`lib/fablebook/assets.ex:6-12`), so the published package would fail to compile for adopters. `bin/verify_root_dependency_boundary` backstops this in CI (`.github/workflows/ci.yml:46,74`) by rejecting the removal relative to `origin/main`, but the tarball test itself cannot catch it and would not catch a regression already on the base branch.
**Fix:** assert the two asset paths unconditionally, independent of `package.files`, e.g. require `@assets -- packaged_assets() == []` and check both appear in `metadata["files"]`.

## Info

### IN-01: Conditional JS copy can leave a stale committed asset

**File:** `bin/build_chrome_assets:10-12`
**Issue:** The `if [ -f assets/js/fablebook.js ]` guard means deleting or renaming the authored JS silently leaves `priv/static/fablebook.js` in place, and `Fablebook.Assets` keeps reading that stale copy at compile time. The drift test only iterates authored files (`test/contract/asset_drift_test.exs:6-16`), so an orphan committed asset is never flagged.
**Fix:** copy the JS unconditionally (fail loudly if the source is missing), and add an orphan check to the drift test.

### IN-02: Asset route test does not assert the plug or action

**File:** `test/fablebook/router_canvas_test.exs:198-203`
**Issue:** The test asserts the route path and pipeline but not `route.plug` or `route.plug_opts`. A route wired to the wrong plug or the wrong `:css`/`:js` action would still pass; the plug is only exercised directly in `assets_delivery_test.exs`, bypassing the router.
**Fix:** assert `route(PlainRouter, path).plug == Fablebook.Assets` and `route(PlainRouter, path).plug_opts == :css`/`:js` for the two routes.

### IN-03: Dynamic-evaluation guard omits `innerHTML`/`document.write`

**File:** `test/contract/asset_js_content_test.exs:18-22,41-45`
**Issue:** `@eval_patterns` covers only `eval`/`new Function`. `25-SECURITY.md` T-25-01 claims "no … `innerHTML` (grep verified)", but no automated guard covers it. The shipped bundle is clean today.
**Fix:** add `~r/\binnerHTML\b/`, `~r/\binsertAdjacentHTML\b/`, `~r/\bdocument\.write\b/`, and `~r/\bouterHTML\b/` to the pattern list (and rename the helper from `dynamic_evaluation` to match).

### IN-04: Generic, unscoped class selectors can leak into the host workbench page

**File:** `assets/css/fablebook.css:606,610,746-764,971-982`
**Issue:** `.screen-heading`, `.breadcrumbs`, `.empty-state`, `.unavailable-state`, `.text-link`, and `.visually-hidden` are not scoped under `.ui-catalog` or `.canvas-document`. The stylesheet is linked into the host's workbench page (BookLive renders inside the host root/app layout), so these rules apply to the host's own header/nav/footer too. `.visually-hidden` in particular is a common host utility class. The contract test's "carries no host or unscoped rules" check (`test/contract/asset_css_content_test.exs:29-38`) only rejects element selectors and a handful of named host classes, so these pass. The UI-SPEC lists these as shipped catalog-shell selectors, so this is a known design choice, but it is still a bleed vector worth recording.
**Fix:** scope them under `.ui-catalog` (and `.canvas-document` for the canvas) or rename with the `fb-` prefix.

### IN-05: Form interception drops the HTTP method and body

**File:** `assets/js/fablebook.js:45-58`
**Issue:** A same-origin `<form method="post">` is `preventDefault`ed and pushed as `fablebook_navigate` with only `path`; the method and field values are silently discarded, and the event log records a navigation that never carried the form data. This is intended for canvas containment, but it misrepresents a POST form in the log.
**Fix:** skip non-GET forms (`form.method !== "get"`) so the browser handles them, or include the method in the logged event.

### IN-06: Undeclared translucent-ink shadow value

**File:** `assets/css/fablebook.css:1125`
**Issue:** `box-shadow: 0 -8px 24px rgb(23 24 28 / 16%)` introduces a translucent ink value that is not in the UI-SPEC's declared palette/token set (also noted in `25-UI-REVIEW.md`, Pillar 3).
**Fix:** express it from a declared token/color, or add the value to the UI-SPEC so it is not an undeclared magic number.

---

_Reviewed: 2026-12-20T07:39:15Z_
_Reviewer: Claude (gsd-code-reviewer)_
_Depth: standard_
