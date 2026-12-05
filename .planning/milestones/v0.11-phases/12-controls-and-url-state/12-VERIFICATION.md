---
phase: 12-controls-and-url-state
verified: 2026-12-05T01:16:19Z
status: passed
score: 44/51 must-haves verified
covered_files:
  - .credo.exs
  - .github/workflows/ci.yml
  - .planning/phases/12-controls-and-url-state/12-01-PLAN.md
  - .planning/phases/12-controls-and-url-state/12-01-SUMMARY.md
  - .planning/phases/12-controls-and-url-state/12-02-PLAN.md
  - .planning/phases/12-controls-and-url-state/12-02-SUMMARY.md
  - .planning/phases/12-controls-and-url-state/12-03-PLAN.md
  - .planning/phases/12-controls-and-url-state/12-03-SUMMARY.md
  - .planning/phases/12-controls-and-url-state/12-04-PLAN.md
  - .planning/phases/12-controls-and-url-state/12-04-SUMMARY.md
  - .planning/phases/12-controls-and-url-state/12-REVIEW-DISPOSITION.md
  - .planning/phases/12-controls-and-url-state/12-REVIEW.md
  - .planning/phases/12-controls-and-url-state/12-SECURITY.md
  - .planning/phases/12-controls-and-url-state/12-UAT.md
  - .planning/phases/12-controls-and-url-state/12-UI-REVIEW.md
  - .planning/phases/12-controls-and-url-state/12-UI-SPEC.md
  - .planning/phases/12-controls-and-url-state/12-VALIDATION.md
  - bin/verify_root_dependency_boundary
  - docs/adr/0029-security-property-and-mutation-test-dependencies.md
  - hosts/operator/priv/static/assets/app.css
  - hosts/operator/priv/static/assets/app.js
  - hosts/operator/storybook/operator_book.ex
  - hosts/operator/storybook/phase12_controls_demo.ex
  - hosts/operator/test/catalog_ui_test.exs
  - hosts/operator/test/controls_control_test.exs
  - hosts/operator/test/controls_copy_test.exs
  - hosts/operator/test/controls_security_test.exs
  - hosts/operator/test/controls_tracer_test.exs
  - hosts/operator/test/controls_url_test.exs
  - hosts/operator/test/fixtures/manifest/index.json
  - hosts/operator/test/operator_host_test.exs
  - lib/fablebook/book_live.ex
  - lib/fablebook/controls/cast.ex
  - lib/fablebook/controls/draft_scenario.ex
  - lib/fablebook/url_state.ex
  - mix.exs
  - mix.floor.lock
  - mix.lock
  - test/contract/controls_security_test.exs
  - test/contract/mutation_floor_discovery_test.exs
  - test/fablebook/controls/cast_test.exs
  - test/fablebook/controls/draft_scenario_test.exs
  - test/fablebook/controls/security_boundary_test.exs
  - test/fablebook/url_state_test.exs
  - test/mutation_floor.exs
  - test/support/sweep_evidence.ex
covered_digest: "v4:sha256:5748e8f4707c09fbba5bc5b773365d116dd84122e6a5ab234a52e2e2aae08f90"
behavior_unverified: 0
overrides_applied: 0
human_verification:
  - test: "Inspect Inspector controls, selected Canvas/media, long labels and values, and the copy-failure code region at 320px, 375px, 768px, 1279px, and 1280px, plus 200% text zoom."
    expected: "Controls, Canvas/media, and the labelled selectable source remain reachable and readable; content wraps or scrolls inside its region without unintended page overflow."
    why_human: "No viewport measurement, DOM inspection, or screenshot was captured. The Owner accepted this specific residual in 12-UAT test 13 and INT-20261204-07; it remains unobserved and is not a visual pass."
---

# Phase 12: Controls and URL State Verification Report

**Phase Goal:** An author can safely edit a Scenario's declared attributes, reproduce the selected view through its URL, and copy Draft Scenario text without evaluating code, creating atoms from input, or writing files.
**Verified:** 2026-12-05T01:16:19Z — CI boundary re-verification; product behavior evidence reused from the prior report.
**Status:** passed with the Owner-accepted responsive residual — seven UI backstop truths remain unobserved. No visual pass is claimed.
**Re-verification:** Yes — refreshed the CI dependency-boundary evidence after the workflow and guard changed. The official UAT acceptance gate confirms the accepted residual; product behavior evidence is reused from the prior report.

## Goal Achievement

### Observable Truths

The executable behavior below was checked against the committed checkout at `a7d913e`. The plan-level count is preserved: 44 of 51 truths are verified, with the seven UI backstops listed separately.

| # | Truth | Status | Evidence |
|---|---|---|---|
| 1 | Declared Scenario attributes render as type-appropriate controls; accepted values update the selected Canvas and URL, while invalid drafts remain visible without changing the last accepted state. | ✓ VERIFIED | `Cast.declarations/2` and `Cast.cast/3` compare request binaries against compiled declarations; `BookLive` renders the controls and routes accepted values through `URLState.patch/3`. The named invalid-draft transition test passed during this verification. |
| 2 | Canonical URL state restores the selected Scenario and view, refuses malformed or oversized overrides atomically, and restores prior values through browser history. | ✓ VERIFIED | `URLState` validates the fixed key/value grammar and 2 KiB encoded and decoded override boundaries; `BookLive.handle_params/3` applies valid state and retains the base Scenario on invalid overrides. The named Back/Forward LiveView test passed. UAT records the exact-limit, reload, recovery, and history selectors as passed. |
| 3 | Copy as scenario produces deterministic Elixir Draft Scenario text from accepted typed values and compiled presets, with the TODO situation and clipboard feedback. | ✓ VERIFIED | `DraftScenario.generate/3` validates values through Cast and uses a fixed literal serializer. `BookLive` supplies accepted source; the browser hook writes it only after the user clicks and returns success/failure status. The current escaping and clipboard feedback tests passed. |
| 4 | Hostile URL/control input cannot create atoms, evaluate source, crash the real callback path, or render XSS as markup. | ✓ VERIFIED | The control and URL paths use binary declaration lookup and fixed key parsing. Current source scan found no runtime eval/compile or input-derived atom calls in this flow. The phase UAT records connected atom-invariance/XSS tests and security properties as passing. |
| 5 | Security guards and independent Cast/URLState mutation floors are enforced on the required CI triggers without adding Muex to ordinary pull requests. | ✓ VERIFIED | The active Credo contract and removal negative control, mutation runner, locked test-only Muex dependency, and weekly/dispatch/release-please workflow conditions are present and wired. The root test-only boundary permits only the exact Muex/StreamData declarations and lock entries plus the exact filter for the standalone mutation script; its self-test and live delta check pass locally. The CI shape/filter selector passed 72 tests and actionlint passed. Exact-head run 47457873300 exposed the ExUnit discovery warning; the exact filter and regression contract now cover it. Final exact-head run [47460596093](https://github.com/szTheory/fablebook/actions/runs/47460596093) passed the corrected core and floor suites, security, Dialyzer and CI gate. Both mutation floors remain above 80%. |
| 6 | Draft generation does not include invalid drafts or invoke the explicitly prohibited file, persistence, or external-effect APIs. | ✓ VERIFIED | Copy is disabled while invalid drafts exist; the current host test confirms accepted source excludes the bad draft. The alias-aware contract scans the serializer and LiveView against its enumerated APIs and the copy hook against its named browser APIs. This proves the listed guard only, not a general sandbox. |

### Unobserved Plan Backstops

These seven plan truths require rendered viewport evidence. Source/CSS contracts and connected LiveView tests do not establish their visual result.

| # | Truth | Status | Evidence |
|---|---|---|---|
| 1 | Long attr labels and values remain readable without truncation at narrow widths and 200% text zoom. | ? UNCERTAIN | No viewport or zoom observation was captured. |
| 2 | At 320px and 200% text zoom, Inspector controls and navigation remain reachable without horizontal page overflow. | ? UNCERTAIN | No viewport or zoom observation was captured. |
| 3 | Long setting labels and values wrap without truncating attr names or accessible labels. | ? UNCERTAIN | No viewport or zoom observation was captured. |
| 4 | At 320px, 375px, and 200% text zoom, the Inspector scrolls as needed and the page has no horizontal overflow. | ? UNCERTAIN | No viewport or zoom observation was captured. |
| 5 | Long generated source remains selectable in its labelled code block and wraps or scrolls within the block without widening the page. | ? UNCERTAIN | Markup and CSS contracts exist, but no rendered viewport was observed. |
| 6 | Long generated source and string values remain readable and selectable without truncating the copy result. | ? UNCERTAIN | Markup and CSS contracts exist, but no rendered viewport was observed. |
| 7 | Long attr labels, values, and generated source remain readable and selectable without truncation or page overflow. | ? UNCERTAIN | Markup and CSS contracts exist, but no rendered viewport was observed. |

**Score:** 44/51 truths verified (7 plan backstops unobserved; 0 present-but-behavior-unverified state-transition truths).

### Required Artifacts

The official artifact checks pass for all 25 plan-declared artifacts (12-01: 7/7; 12-02: 4/4; 12-03: 6/6; 12-04: 8/8). Manual inspection confirmed these core files are substantive and connected.

| Artifact | Expected | Status | Details |
|---|---|---|---|
| `lib/fablebook/controls/cast.ex` | Typed validation against compiled declarations | ✓ VERIFIED | Closed typed casts, byte bounds, declared choice lookup, and binary attribute-name matching. |
| `lib/fablebook/url_state.ex` | Bounded canonical URL codec | ✓ VERIFIED | Fixed keys, duplicate rejection, canonical values, exact numeric handling, and 2 KiB limits. |
| `lib/fablebook/controls/draft_scenario.ex` | Safe Draft Scenario serializer | ✓ VERIFIED | Fixed Elixir literal grammar, stable map order, and string escaping; rejects unsupported terms. |
| `lib/fablebook/book_live.ex` | Connect controls, URL state, rendering, and copy action | ✓ VERIFIED | LiveView callbacks, selected Scenario state, Canvas assignments, and copy feedback are wired. |
| `hosts/operator/priv/static/assets/app.js` | User-initiated clipboard behavior | ✓ VERIFIED | Clipboard call is click-bound and reports success/failure. |
| `hosts/operator/priv/static/assets/app.css` | Inspector and copy-region styling | ✓ PRESENT | Rules and breakpoints exist; rendered responsive behavior remains unobserved. |
| Phase security/review/CI artifacts | Enforce SEC-01 and quality gates | ✓ VERIFIED | Current security report has 0 open threats; code review is clean with all dispositions closed; CI and mutation contracts are present. |

### Key Link Verification

The generic key-link matcher returned false negatives for Elixir aliases and cross-file links. Manual source and test tracing confirms these links.

| From | To | Via | Status | Details |
|---|---|---|---|---|
| `BookLive` | `Cast` | Resolve submitted name against compiled declarations, then cast | ✓ WIRED | Aliased module call is present in the Scenario control handler. |
| `BookLive` | `URLState` | Decode current URI; patch accepted state; apply overrides to Canvas | ✓ WIRED | `handle_params/3`, accepted-value handler, restore handler, and Canvas path call URLState. |
| `BookLive` | `DraftScenario` | Generate source from compiled control metadata and accepted overrides | ✓ WIRED | `draft_scenario_source/3` calls the aliased serializer. |
| `BookLive` | Clipboard hook | Source to `data-copy-source`; user click; status event | ✓ WIRED | The hook writes the source and sends copied/failed result events handled by LiveView. |
| Security property tests | `BookLive` | Exercise actual `handle_params/3` and `scenario_control` | ✓ WIRED | `SecurityBoundaryTest` aliases BookLive and directly invokes both callbacks after warm-up. |
| Mutation runner | CI nightly job | Independent mutation thresholds on approved triggers | ✓ WIRED | CI runs `elixir test/mutation_floor.exs`; daily schedule skips the mutation step, weekly/dispatch/release-please run it. |

### Data-Flow Trace (Level 4)

| Artifact | Data variable | Source | Produces real data | Status |
|---|---|---|---|---|
| Inspector controls | Declarations/current values | Compiled Story metadata and selected Scenario attrs | Yes | ✓ FLOWING |
| URL state | View and override map | Actual URI query parsed under fixed key/type grammar | Yes | ✓ FLOWING |
| Draft Scenario | Generated source | Selected compiled declaration plus accepted Cast values | Yes | ✓ FLOWING |
| Canvas | Rendered Scenario and iframe URL | Prepared selected Scenario, view state, and accepted overrides | Yes | ✓ FLOWING |

### Behavioral Spot-Checks

Each named test completed in under 10 seconds. All four short test processes have exited.

| Behavior | Command | Result | Status |
|---|---|---|---|
| Invalid draft keeps last accepted Canvas/URL until correction | `hosts/operator`: `env MIX_ENV=test mix test test/controls_control_test.exs:59` | 1 passed, 4 excluded | ✓ PASS |
| Back/Forward restores exact Scenario and Canvas state | `hosts/operator`: `env MIX_ENV=test mix test test/controls_url_test.exs:35` | 1 passed, 5 excluded | ✓ PASS |
| Serializer safely escapes interpolation, quotes, backslashes, newlines, and Unicode | repo root: `env MIX_ENV=test mix test test/fablebook/controls/draft_scenario_test.exs:76` | 1 passed, 3 excluded | ✓ PASS |
| Clipboard result controls success/failure feedback and fallback text | `hosts/operator`: `env MIX_ENV=test mix test test/controls_copy_test.exs:11` | 1 passed, 5 excluded | ✓ PASS |
| Root dependency policy rejects unapproved deltas while admitting only the exact Phase 12 test dependencies | repo root: `bin/verify_root_dependency_boundary` | Policy self-test and live `origin/main` delta check passed | ✓ PASS |
| Normal ExUnit discovery ignores the separately invoked mutation floor script | repo root: `mix test test/contract/ci_shape_test.exs test/contract/mutation_floor_discovery_test.exs --warnings-as-errors --include prod_guard --include release` | 72 passed; exact filter contract and CI shape checks passed | ✓ PASS |
| Real-boundary hostile-input, Credo, mutation-floor, and CI checks | Existing current phase UAT and security receipts; not rerun in this verification | All recorded as passing; see 12-UAT and 12-SECURITY | ✓ EXISTING EVIDENCE |

### Probe Execution

No phase-declared or conventional `scripts/*/tests/probe-*.sh` probe was found. Not applicable.

### Requirements Coverage

| Requirement | Source plan | Description | Status | Evidence |
|---|---|---|---|---|
| CTRL-01 | 12-01, 12-02 | Typed editing of declared Scenario attributes | ✓ SATISFIED locally | Cast/control implementation, connected LiveView tests, and current invalid-draft spot-check. |
| CTRL-03 | 12-02 | Reproduce selected view and history through URL | ✓ SATISFIED locally | URLState codec, BookLive wiring, URL tests, and current Back/Forward spot-check. |
| CTRL-06 | 12-03 | Copy safe Draft Scenario text | ✓ SATISFIED locally | Serializer, clipboard hook, accepted-value test, current escaping/copy spot-checks, and scoped side-effect guard. |
| SEC-01 | 12-01, 12-04 | Prevent eval/input-derived atoms and guard hostile boundaries | ✓ SATISFIED locally | Security contracts/properties, connected host evidence, Credo negative control, mutation floors, and CI wiring. |

All four scoped requirements are satisfied and delivered through PR #120 at reviewed head `695f738fe716ec09c8a73f23b7484f5aa6abb8d1`, merge commit `de4492fe19618bd8d7c14580dc7d88a8c686c2f1`, and exact-head CI [47460596093](https://github.com/szTheory/fablebook/actions/runs/47460596093). The merged tree is identical to the tested tree. The roadmap has no later phase to which the accepted unobserved backstops can be deferred.

### Anti-Patterns Found

| File | Line | Pattern | Severity | Impact |
|---|---:|---|---|---|
| — | — | None in the Phase 12 controls flow | — | No debt markers, placeholder implementations, input-derived atoms, runtime evaluation/compilation, or file-write path was found. Existing “not available” copy belongs to unrelated route states. |

### Human Verification Required

The only unresolved human-visible evidence is the responsive Inspector/Canvas/media and long-content viewport check above. The Owner accepted this residual in UAT test 13 and [INT-20261204-07](../../../intent/sources/2026-12-04-07-accept-phase12-responsive-uat-risk.md). No viewport, DOM, or screenshot evidence exists, so it remains unobserved and is not reported as visually passed. No further UAT action is pending under that acceptance.

### Gaps Summary

No implementation gaps, broken data flows, or open code-review/security findings were found. Seven responsive and long-content backstops remain unobserved; the Owner accepted that specific residual, which is recorded in UAT and INT-20261204-07. The official UAT acceptance gate keeps the report status `passed` while preserving the unobserved risk in this report; no visual pass is claimed. This re-verification changed only CI boundary validation and its evidence, not Phase 12 product behavior.

---

_Verified: 2026-12-05T01:16:19Z_
_Verifier: Codex (scoped CI boundary re-verification; product evidence retained from prior verifier run)_
