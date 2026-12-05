---
phase: 12-controls-and-url-state
verified: 2026-12-04T23:22:02Z
status: passed
score: 44/51 must-haves verified
covered_files:
  - .github/workflows/ci.yml
  - .planning/CI-PERFORMANCE.md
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
  - .planning/phases/12-controls-and-url-state/12-UI-REVIEW.md
  - .planning/phases/12-controls-and-url-state/12-VALIDATION.md
  - docs/adr/0029-security-property-and-mutation-test-dependencies.md
  - docs/adr/README.md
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
  - test/fablebook/controls/cast_test.exs
  - test/fablebook/controls/draft_scenario_test.exs
  - test/fablebook/controls/security_boundary_test.exs
  - test/fablebook/url_state_test.exs
  - test/mutation_floor.exs
  - test/support/sweep_evidence.ex
covered_digest: "v4:sha256:ec8ccee76b97a602320a5198b8a702f295d0566c54e7dce311b1181aac0e70fc"
behavior_unverified: 0
overrides_applied: 0
human_verification:
  - test: "Check the selected Canvas, including its approved media, at 320px, 375px, 768px, 1279px, and 1280px, then at 200% zoom."
    expected: "Scenario controls remain usable, the selected Canvas and its media remain reachable, and no unintended horizontal overflow obscures the view."
    why_human: "Responsive layout and media overflow were not observed in a live browser; source and CSS contract checks cannot establish the rendered result."
---

# Phase 12: Controls and URL State Verification Report

**Phase Goal:** An author can safely edit a Scenario's declared attributes, reproduce the selected view through its URL, and copy Draft Scenario text without evaluating code, creating atoms from input, or writing files.
**Verified:** 2026-12-04T23:22:02Z
**Status:** passed with accepted residual visual risk
**Re-verification:** No — initial verification

## Goal Achievement

### Observable Truths

| # | Truth | Status | Evidence |
|---|---|---|---|
| 1 | Authors can edit only declared Scenario attributes through type-appropriate controls, and invalid values produce an error without crashing. | ✓ VERIFIED | `lib/fablebook/controls/cast.ex` validates binary names against compiled declarations and casts supported types; `BookLive` renders those declarations and error state. Control and Cast test sources cover typed values and invalid input; the final focused control/copy suite was reported as 10 passing tests. |
| 2 | URL state reproduces the selected view, rejects oversized overrides, and restores prior state through browser Back. | ✓ VERIFIED | `lib/fablebook/url_state.ex` owns the fixed query-key and canonical value grammar, duplicate checks, and 2,048-byte limit. `BookLive.handle_params/3` decodes and applies state and uses `push_patch`; URL and host tests recorded in phase evidence cover reload/history behavior. |
| 3 | Copy as scenario emits deterministic Draft Scenario text from accepted typed values, with TODO text for the author. | ✓ VERIFIED | `lib/fablebook/controls/draft_scenario.ex` serializes only `Cast.encode_value/2` results with fixed escaping and ordering. `BookLive` exposes the generated source through the copy control; its browser hook calls `navigator.clipboard.writeText` on user action. Copy and serializer tests cover accepted values and invalid draft exclusion. |
| 4 | Hostile input cannot evaluate code or create atoms, and security checks remain enforced. | ✓ VERIFIED | Cast and URL parsing use fixed declarations/keys and binary comparisons; source scan found no runtime eval/compile, `String.to_atom`, or file-write path in the controls flow. Security boundary and contract tests exercise bans and mutation-floor enforcement. |
| 5 | The selected Canvas remains visible with its approved media and controls at narrow widths and 200% zoom. | ? ACCEPTED RISK | The approved selected Canvas includes media per `12-UI-SPEC.md`. Live responsive/media overflow remains unobserved; the Owner accepted this residual risk in UAT test 13. This is not a visual pass. |
| 6 | Copy does not call the listed file, persistence, or external-effect APIs. | ✓ VERIFIED | The updated copy selector parses `DraftScenario` and `BookLive` ASTs, resolves default/custom aliases, and rejects calls to its explicit file/Erlang file, repository/database, process, network, socket, ETS/persistent-term, Agent/GenServer/Task, and PubSub denylist (allowing only the existing PubSub subscribe). It separately checks the copy hook for named storage, network, cookie, service-worker, popup, and download APIs while allowing clipboard writes. The guard is scoped to these listed APIs; it is not a general sandbox. The latest selector passed 6 tests. |

**Score:** 44/51 truths verified (0 present, behavior-unverified; 7 non-inferable/layout truths routed to human verification)

### Required Artifacts

All declared artifacts passed the GSD artifact check across the four plans (25/25). Manual source inspection confirmed these central files are substantive and connected to the live flow.

| Artifact | Expected | Status | Details |
|---|---|---|---|
| `lib/fablebook/controls/cast.ex` | Typed validation against compiled attribute declarations | ✓ VERIFIED | Handles declared types and safe value conversion; names remain binaries. |
| `lib/fablebook/url_state.ex` | Bounded, canonical URL state parser/encoder | ✓ VERIFIED | Fixed query keys, duplicate rejection, canonical forms, and size limit are implemented. |
| `lib/fablebook/controls/draft_scenario.ex` | Safe deterministic Draft Scenario serializer | ✓ VERIFIED | Emits fixed Elixir syntax from Cast-approved values; no dynamic evaluation or file operations. |
| `lib/fablebook/book_live.ex` | Connect controls, URL state, rendering, and copy action | ✓ VERIFIED | `handle_params`, control handlers, declaration rendering, URL patching, selected Canvas and copy source are wired. |
| `hosts/operator/priv/static/assets/app.js` | User-initiated clipboard behavior | ✓ VERIFIED | Clipboard hook writes the supplied source on click and reports success/failure. |
| `hosts/operator/priv/static/assets/app.css` | Inspector and responsive layout styling | ✓ VERIFIED | Styles and breakpoint rules exist; live visual behavior is still human-needed. |
| `test/fablebook/controls/*_test.exs`, `test/fablebook/url_state_test.exs`, `hosts/operator/test/controls_*_test.exs` | Focused control, URL, copy, and security coverage | ✓ VERIFIED | Test sources cover core behavior; no tests were run during this verification. The parent supplied the final focused control/copy result: 11 tests passed; the latest copy selector passed 6. |
| `test/contract/controls_security_test.exs`, `test/mutation_floor.exs`, `.github/workflows/ci.yml` | Security guard and mutation floor enforcement | ✓ VERIFIED | Contract checks verify the guard and selector; mutation floors and scheduled Muex lane are wired. |

### Key Link Verification

| From | To | Via | Status | Details |
|---|---|---|---|---|
| `BookLive.handle_params/3` | `URLState` | Decode route parameters and apply selected view/overrides | ✓ WIRED | Alias and call sites are present; URL values feed the rendered Scenario state. |
| `BookLive` control handler | `Cast` | Validate submitted binary attribute name/value against compiled declarations | ✓ WIRED | Handler rejects unknown names and invalid values before URL state changes. |
| `BookLive` copy control | `DraftScenario` | Serialize current accepted overrides and expose source to clipboard hook | ✓ WIRED | Generated source is placed in the copy control; JS performs the user-initiated clipboard call. |
| `BookLive` selected view | `Render` and Canvas markup | Apply accepted overrides and render prepared result with selected Canvas URL | ✓ WIRED | Data flows from compiled Story declarations and URL state through rendering; the selected Canvas includes media. |

The generic key-link matcher reported false negatives for some Elixir aliases/call patterns. The links above were checked manually against imports, calls, and value flow; no broken link was found.

### Data-Flow Trace (Level 4)

| Artifact | Data Variable | Source | Produces Real Data | Status |
|---|---|---|---|---|
| `BookLive` attribute controls | Declared attributes and current values | Compiled Story/Scenario declarations plus decoded route state | Yes | ✓ FLOWING |
| `URLState` | Selected view and override map | Actual route query parameters, restricted by fixed key/type grammar | Yes | ✓ FLOWING |
| `DraftScenario` | Draft source text | Cast-approved current overrides and the compiled Scenario declaration | Yes | ✓ FLOWING |
| Selected Canvas | Rendered output and iframe URL | Prepared Story result and current selected view/override state | Yes | ✓ FLOWING |

### Behavioral Spot-Checks

| Behavior | Command | Result | Status |
|---|---|---|---|
| Typed edit and copy controls | Not rerun in this verification, per instruction | Parent reports the final focused control/copy suite passed 11 tests; source and test wiring inspected | ✓ EXISTING EVIDENCE |
| Copy side-effect denylist | Not rerun in this verification | Parent reports latest copy selector passed 6 tests, including alias-aware denylist and default/custom PubSub and File alias regression probes | ✓ EXISTING EVIDENCE |
| URL reload/history behavior | Not rerun in this verification | Phase summaries record focused URL/host test results; route parser and `push_patch` flow inspected | ✓ EXISTING EVIDENCE |
| Security guards and mutation floors | Not rerun in this verification | Phase summaries record security/contract/floor results; guard and CI wiring inspected | ✓ EXISTING EVIDENCE |
| Live responsive layout and Canvas media overflow | Not run | Requires visual inspection at listed widths and zoom | ? HUMAN NEEDED |

### Probe Execution

No phase-declared probe was identified in the required plans; not applicable.

### Requirements Coverage

| Requirement | Source Plan | Description | Status | Evidence |
|---|---|---|---|---|
| CTRL-01 | 12-01, 12-02 | Safely edit declared Scenario attributes with typed controls | ✓ SATISFIED | Cast, BookLive wiring, and focused control tests. |
| CTRL-03 | 12-02 | Reproduce selected view through URL state | ✓ SATISFIED | URLState parser/encoder, BookLive route application, and URL/history test evidence. |
| CTRL-06 | 12-03 | Copy a Draft Scenario from accepted values | ✓ SATISFIED | Draft serializer, clipboard hook, accepted-value tests, and the scoped file/persistence/external-effect API denylist. |
| SEC-01 | 12-01, 12-04 | Prevent unsafe evaluation/atom creation and enforce security guards | ✓ SATISFIED | Safe parsing/serialization source, security contract, mutation floor, and CI wiring. |

No additional Phase 12 requirement IDs were orphaned in `REQUIREMENTS.md`.

### Anti-Patterns Found

| File | Line | Pattern | Severity | Impact |
|---|---:|---|---|---|
| — | — | None found in scanned implementation files | — | No debt markers, placeholders, empty implementations, unsafe runtime evaluation, atom creation from input, or file-write path was found in the controls flow. The generated `TODO: describe this case` is intentional Draft Scenario text. |

### Accepted Residual Risk

#### 1. Responsive controls and selected Canvas media

**Test:** Inspect the selected view at 320px, 375px, 768px, 1279px, and 1280px, then at 200% zoom. Exercise the controls and confirm the selected Canvas, including its approved media, remains reachable.
**Expected:** Controls remain usable and the selected Canvas/media is not obscured by unintended horizontal overflow.
**Why unverified:** CSS and contract tests cannot establish actual browser layout or media overflow. The bounded Playwright/browser attempts did not produce rendered evidence. The Owner accepted this residual risk in UAT test 13 on 2026-12-04, so no further human action is pending for this phase. This acceptance does not turn the check into a visual pass.

### Gaps Summary

No implementation gaps were found. The core control, URL, copy, and security paths are present and wired. The copy no-side-effect prohibition is covered by an alias-aware contract for explicitly enumerated APIs; that evidence does not claim a general sandbox. Responsive layout and Canvas media behavior remain unobserved and are recorded as an Owner-accepted residual risk; the report remains explicit that no visual pass was obtained.

---

_Verified: 2026-12-04T23:22:02Z_
_Verifier: the agent (gsd-verifier)_
