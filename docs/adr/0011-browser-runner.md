# 0011. Browser runner: phoenix_test_playwright, with a runner-agnostic probe and a spike-backed reversal trigger

**Status:** Accepted (Phase 23 spike, 2026-12-19) · **Cites:** INT-20261028-05, INT-20261028-01

## Context
The owner's other libraries run JS `@playwright/test` with axe against host apps. phoenix_test_playwright (0.16.x when this decision was written; `== 0.19.0` per the Phase 23 amendment) keeps everything in ExUnit and reads the manifest from Elixir directly. Its `assert_screenshot/3` supports `:mask`, `:animations`, `:threshold` and `:max_diff_pixels`, but by default it **auto-accepts a missing baseline**. The owner asked: "follow ur rec now then if we get signals … port later?" The answer is yes.

## Decision
- Use phoenix_test_playwright as an optional dev/test dependency, wrapped by `Fablebook.Test.Visual`.
- The **probe JS** (`priv/static/fablebook-probe.js`, `window.__fablebook.probe()`) and the **Evidence JSON schema** are runner-agnostic. Any runner just navigates, calls the probe, and captures.
- The **phase-1 spike** runs the primary runner (`phoenix_test_playwright`) against these criteria; the generated `@playwright/test` fallback remains untested until a reversal trigger fires (see the Phase 23 amendment):
  1. ARIA snapshot access;
  2. byte-identical screenshots, 3 captures, in the pinned `mcr.microsoft.com/playwright:vX-noble@sha256` container;
  3. a `securitypolicyviolation` listener;
  4. WebSocket frame byte counts;
  5. axe injection under a strict nonce CSP;
  6. sharding.
- Guards against auto-accepted baselines:
  - fail if the baseline is missing when `CI=true`;
  - fail if `git status --porcelain test/__screenshots__` is non-empty after the run;
  - fail if the baseline set doesn't equal the manifest's visual selection.

## Rejected for now
- A generated `@playwright/test` spec (`mix fablebook.gen.runner`): it means a second runner and test code in Node. It remains the fallback.
- An Elixir CDP client: reimplements Playwright.

## Reversal trigger
Any spike criterion is blocked, or needs more than about 50 lines of workaround, or there are 2 or more upstream bugs blocking us for over 2 weeks. If triggered, port to a generated JS spec. The probe and schema stay unchanged.

## Amendments (Phase 23 browser spike, 2026-12-19)
- **Runner and pin (Q1, Q9).** phoenix_test_playwright stays the runner. The exact pin is `phoenix_test_playwright == 0.19.0`; `playwright_ex` is not pinned directly and resolved through the lock to 0.16.0 in the spike; the npm Playwright the spike ran is `1.64.1` (Chromium revision 1248). The container image is `mcr.microsoft.com/playwright:v1.64.1-noble`; `docker buildx imagetools inspect` on 2026-12-19 reports the manifest-list digest `sha256:2f05f8a734509a7b3f26a912639488ee08f58a7b292d14d62271bcff9038768f` for linux/amd64 and linux/arm64 ([inspection receipt](../../.planning/phases/23-ci-headroom-and-browser-runner/evidence/23-04-digest-inspection.md)). Phase 24 re-confirms the digest when it pins `@sha256`. The last three minors (0.17–0.19) each raised the Playwright floor, so a bump of either gets its own PR; `phoenix_test_playwright 0.20.0-rc.3` on `playwright_ex` 1.x is the later upgrade path and is not pinned. npm, not pnpm, was enough because the runner only needs `assets/node_modules/playwright/cli.js`. (INT-20261210-01, INT-20261210-02)
- **Placement and dependency justification.** Phase 24 adds the dependency only to `hosts/vanilla/mix.exs` as `only: :test, runtime: false` and the resulting `hosts/vanilla/mix.lock` entries. The root `mix.exs`, `mix.lock`, `mix.floor.lock` and the dependency budget are untouched. ADR 0018 is the written justification its new-dependency rule asks for: its Optional line already names `phoenix_test_playwright` (browser capture), and its Banned line allows Node only behind opt-in browser features, which covers the npm `playwright` package. ADR 0011 plus this amendment is therefore that record, so Path A needs no new ADR. Adopters never need Node; Node appears only in the opt-in browser path and the later `e2e` job. Both packages stayed spike-only (uncommitted and reverted) until Phase 24 adds them to `hosts/vanilla`.
- **Wrapper placement, superseding the Decision's "optional dev/test dependency, wrapped by `Fablebook.Test.Visual`".** The dependency is a host test dependency (`hosts/vanilla/mix.exs`, `only: :test, runtime: false`), outside the library budget, so the Decision's "optional dev/test" wording is superseded to host-only and test-only. Phase 24's browser proofs (FIDEL-03 to FIDEL-06) are host-side ExUnit tests under `hosts/vanilla/test/` that use the runner directly and take no screenshots, so the missing-baseline guard above binds the eventual visual-baseline wrapper, not Phase 24; if a host test adds a screenshot assertion, the guard is a host-side helper under `hosts/vanilla/test/support/`, not a library module. `Fablebook.Test.Visual` is not in `lib/` today. If a later visual-baseline phase adds it, it must gate on `Code.ensure_loaded?(PhoenixTest.Playwright)`, and the root optional dependency, `test/contract/dependency_budget_test.exs` and the `bin/verify_root_dependency_boundary` allowlist change together under an ADR 0018 amendment. The Decision bullet stays in this file untouched.
- **Missing-baseline guard.** phoenix_test_playwright 0.19.0 `assert_screenshot/3` writes a missing baseline and passes, so the runner alone cannot fail a missing baseline. The Fablebook wrapper must therefore fail before calling the runner when the baseline file is absent (`File.exists?` is false) unless an explicit accept flag is set, in every environment. The Decision bullet "fail if the baseline is missing when `CI=true`;" is superseded by this amendment, because a local run with `CI` unset would silently accept a missing baseline; that original bullet stays in this file untouched. The accept flag is never set in CI; `git status --porcelain test/__screenshots__` must be empty after the run; the baseline set must equal the manifest's visual selection; and `threshold: 0.1` and `max_diff_pixels: 0` are always passed explicitly because the runner's default threshold is 0.2. Phase 23 ships no guard code, and a changed baseline is never accepted without owner review.
- **Fallback and reversal trigger.** The generated `@playwright/test` spec remains the fallback. The Reversal trigger above is unchanged: any spike criterion blocked, more than about 50 lines of workaround, or 2 or more upstream bugs blocking for over 2 weeks. Criterion 4 (WebSocket frame byte counts) is dropped because PERF-03 is measured server-side (Q9).
- **Results, copied from the committed ledger.** The spike tested commit `571d02f8465350b6960edf47064073328cd222f8` and recorded 15 rows in [23-spike-criteria.md](../../.planning/phases/23-ci-headroom-and-browser-runner/evidence/23-spike-criteria.md). The three in-scope rows:

  | # | Criterion | Verdict | Reason |
  |---|---|---|---|
  | C1 | Canvas navigation: workbench iframe src then the canvas top-level | pass | A real browser loaded `/dev/fablebook`, read `iframe#book-canvas` src, and the canvas page rendered `#canvas-screen` with text "probe ok"; the unavailable panel was absent |
  | 3 | `securitypolicyviolation` listener installed before navigation | pass | The init script installed before the first navigation; the clean canvas load recorded zero violations; a provoked base href recorded `["base-uri"]` under the stock header `base-uri 'self'; frame-ancestors 'self';` |
  | C2 | Hook mount | pass | The throwaway `FablebookCanvas` registration set `data-spike-mounted="true"` on `#canvas-screen` after the LiveSocket connected |

  The other eleven criteria remain `not-run` and open; criterion 4 is `not-run` but dropped per Q9. The narrowing of the spike to the three containment-relevant criteria is the phase CONTEXT decision (`23-CONTEXT.md`, Runner spike, "Which criteria?"), decided autonomously under INT-20261210-01; it is not an owner reduction of ADR 0011's criteria. No in-scope row is `not-run`; all three passed. Phase 24 findings that affect design: the vanilla host returns Phoenix's stock `base-uri 'self'; frame-ancestors 'self';` with no nonce CSP; `FablebookCanvas` is not registered in `hosts/vanilla` (it is defined only in the operator host) but mounted once registered; `mix assets.setup` and `mix assets.build` succeeded (tailwind 4.3.3, esbuild 0.25.4); the same-origin iframe's `contentDocument` is reachable from the workbench page.
- **Out of scope for this decision (Q9).** media emulation (7), per-rendition viewport sweeps (8), visual baselines and byte-identical screenshots (2 and 12), plus criteria 1, 5, 6, 9, 10, 11 and 13; they remain open under Q9.
- **Status.** All three in-scope rows (`C1`, `3`, `C2`) are `pass`, so the status line above changes from "Accepted (provisional pending the phase-1 spike)" to "Accepted" with the spike date. (INT-20261210-01, INT-20261210-02)
