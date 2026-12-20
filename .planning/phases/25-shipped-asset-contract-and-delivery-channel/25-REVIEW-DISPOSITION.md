---
phase: 25
review: 25-REVIEW.md
disposed_at: "2026-12-20"
critical: 0
warning: 5
info: 6
fixed: 3
deferred: 5
accepted: 3
open: 0
---

# Phase 25 — Review Disposition

One row per finding in `25-REVIEW.md`. No finding is left without a disposition.

| Finding | Severity | Disposition | Evidence / reason |
|---------|----------|-------------|-------------------|
| WR-01 Reduced-motion rule leaves animations running | warning | fixed | `assets/css/fablebook.css` now also sets `animation-duration: 0.01ms` and `animation-iteration-count: 1` in the scoped reduced-motion block; committed copy rebuilt; PR #179 |
| WR-02 `.book-overview-scenarios li > a` is 36px | warning | fixed | Raised to the declared 44px floor; PR #179 |
| WR-03 CSRF skip on a GET-only asset route | warning (necessity) | fixed, then corrected | The skip was removed in PR #179 on the review's assumption that GET is exempt. Phase 26's browser proof found `Plug.CSRFProtection`'s before-send guard rejects a `text/javascript` response without it (403), so `Fablebook.Assets` now applies `put_private(:plug_skip_csrf_protection, true)` to the JS route only, documented in code; the CSS route does not need it |
| WR-04 Mobile Browse/Attrs disclosures have no shipped script | warning | deferred | The approved UI-SPEC assigns this behavior to the host, not the three-hook contract; Phase 26 owns host consumption and its browser proof |
| WR-05 Tarball test derives the expected assets from `package.files` | warning | deferred | Hardening is a test-only change under ADR 0021; `bin/verify_root_dependency_boundary` already backstops the risk in CI. Recorded for a test-only follow-up |
| IN-01 Conditional JS copy can leave a stale committed asset | info | deferred | The drift test covers every authored file; an orphan check is a low-value follow-up. No stale copy exists today |
| IN-02 Asset route test does not assert the plug or action | info | deferred | The delivery test exercises the route end to end; asserting route metadata is a test-quality follow-up, not a phase claim |
| IN-03 JS content test omits `innerHTML`/`document.write` | info | deferred | The bundle is clean today; adding the patterns is a test-only contract change under ADR 0021 |
| IN-04 Unscoped generic class selectors can leak into the host page | info | accepted | Extraction fidelity: these are the operator's accepted chrome selectors. Phase 26 host consumption is the point to scope them if a conflict appears |
| IN-05 Form interception drops the HTTP method and body | info | accepted | Pre-existing Phase 24 navigation-interception behavior, unchanged by this phase; out of scope |
| IN-06 Undeclared translucent-ink shadow value | info | accepted | Pre-existing operator chrome value preserved by the extraction; changing it would be a redesign |
