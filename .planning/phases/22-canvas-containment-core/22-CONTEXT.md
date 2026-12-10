# Phase 22: Canvas containment core - Context

**Gathered:** 2026-12-09
**Status:** Ready for planning

<domain>
## Phase Boundary

A fresh Phoenix host serves Scenarios in a macro-owned canvas route, and whatever one Scenario does wrong stays inside its own canvas. Proof is server-side only (ConnTest, `live/2`, StreamData); no browser lane, no `ci.yml` change. Covers CTAIN-01 to CTAIN-07 (CTAIN-05 Placement and static render drops to the next milestone if five plans do not fit, deferred and not weakened). Browser-level isolation and rendered-iframe fidelity stay `not-run`.

</domain>

<decisions>
## Implementation Decisions

### Canvas route
- `fablebook/2` emits a second `live_session` for the canvas with no `root_layout` override, reusing the existing canvas URL shape `<mount>/canvas/:book_id/:story_id/:scenario_id` already served by `hosts/operator` and built by `canvas_path/2` — **Reversibility:** costly — the URL is a public contract baked into iframe `src` values and the operator host's hand-written routes
- Macro options `canvas_pipeline` and `canvas_root_layout` are validated with `NimbleOptions` and default to the enclosing scope's pipeline and root layout (ADR 0003) — **Reversibility:** costly — option names are public API once an adopter writes them
- `hosts/operator` keeps its hand-written canvas routes untouched in this phase, so its tests prove "passes unchanged"; `hosts/vanilla` switches to the macro-owned route — **Reversibility:** costly — changing operator routes would change a guarded host

### Containment
- Scenario render runs in a supervised-less monitored process (`spawn_monitor`) with `max_heap_size` and a 2 s timeout, returning a typed `Fablebook.Error` (`:render_failed`, `:render_timeout`, `:render_memory_exceeded`) that the canvas shows as a typed error panel; types already exist in `Fablebook.Error` — **Reversibility:** costly — the closed error-type list is a published contract and the panel's `data-` attributes become test hooks
- A LiveComponent `handle_event` crash is contained by the canvas being its own LiveView process per iframe; isolation is proven (crashed canvas pid dies, workbench and a sibling canvas stay alive, a fresh mount renders again), and the typed panel is shown for render-time failures only because ADR 0005 forbids a process or `:persistent_term` to remember a crash (recorded as OPEN-QUESTIONS Q45, decided here) — **Reversibility:** costly — relies on the per-tile iframe default recorded in ADR 0003
- Heap cap value: `max_heap_size` 8_000_000 words, timeout 2000 ms, as module attributes with a test that pins them — **Reversibility:** costly — changing a cap changes which Scenarios render

### Token and event log
- The topic is `Phoenix.Token`-signed by the canvas endpoint secret with `max_age` 300 s and a fixed salt; forged or expired tokens return `:invalid_canvas_token` — **Reversibility:** one-way — the token format crosses the workbench/iframe boundary and any adopter hook that reads it
- Event log keeps `String.t()` names only, truncates payload inspection to 4096 bytes, and is scoped to the canvas topic; no `String.to_atom`/`to_existing_atom` on input, shown by a StreamData property — **Reversibility:** costly — ADR 0004 binds it

### Claims
- `sandbox` leaves SEC-03 and the security guide; ADR 0003 gets an amendment (per-tile lazy iframes default, stacked single iframe only for Primitive and Pattern after a passing spike, reversal trigger kept) — **Reversibility:** costly — ADRs are locked decisions

### Decided autonomously
- [Canvas route] Q: "Where does the canvas LiveView live?" → Selected: "Keep `Fablebook.BookLive` with `:canvas` live_action, no new module" — the module split can be done later without any public change
- [Containment] Q: "How are adversarial fixtures laid out?" → Selected: "Scenario modules under `hosts/vanilla/test/support/adversarial/` (they need an endpoint; pure-function fixtures stay in the root suite) with one failing control per fixture" — test layout only
- [Containment] Q: "Panel markup" → Selected: "Reuse `unavailable_state` styling with a new `error_panel` function component carrying `data-error-type`" — internal component, local to one module
- [Token and event log] Q: "Where does token minting live?" → Selected: "Private `Fablebook.CanvasToken` module marked `@moduledoc false`" — internal until published
- [Token and event log] Q: "Catch-all handlers" → Selected: "`handle_event/3`, `handle_info/2`, `handle_params/3` fall-through clauses in `BookLive` log and return `{:noreply, socket}`" — contained to one module
- [Verification] Q: "How is `not-run` recorded?" → Selected: "Phase VERIFICATION.md rows for iframe fidelity and DOM isolation set to `not-run`" — documentation only
- [Delivery] Q: "Plan order under ADR 0021" → Selected: "Plan 1 docs and ADR 0003 amendment, then contract pin in its own PR before any `lib/**` change" — ordering only
- [Delivery] Q: "CTAIN-05 Placement and static render" → Selected: "Deferred to the next milestone, recorded in plan 1; research shows no placement CSS delivery path and no container support in story.ex or catalog.ex" — roadmap permits the deferral and it is deferred, not weakened
- [Containment] Q: "Where does containment wrap?" → Selected: "Wrap Render.prepare, overrides, render and Safe.to_iodata in Bundle.Bounded extended with max_heap_size, once per handle_params" — internal module
- [Canvas route] Q: "Where do live/2 proofs run?" → Selected: "hosts/vanilla mix test, added to bin/verify_vanilla_host so ci.yml stays unchanged" — script change only
- [Token and event log] Q: "Token delivery" → Selected: "Mint only when the macro marks the canvas session; a missing token means no topic, a forged or expired one is rejected; strip it inside BookLive, not URLState" — operator iframe src tests stay unchanged
- [Token and event log] Q: "Expired token wording" → Selected: "Panel says Reload the workbench to refresh this Canvas" — copy only

### Claude's Discretion
Plan count and wave grouping within the five-plan cap; exact names of internal test helpers.

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `Fablebook.Error` already lists `:render_timeout`, `:render_memory_exceeded`, `:invalid_canvas_token`.
- `Fablebook.Bundle.Builder` already handles `{:error, :timeout}` for bundle rendering; reuse the pattern.
- `canvas_path/2` and `canonical_canvas_uri?/3` in `lib/fablebook/book_live.ex` define the canvas URL.

### Established Patterns
- `Fablebook.Router.fablebook/2` is a compile-time macro with a literal Book check and a prod guard (ADR 0006); the canvas session must sit under the same guard.
- Contract tests live in `test/contract/**`; ADR 0021 forbids editing one in the same PR as the code it guards.

### Integration Points
- `lib/fablebook/router.ex` (macro), `lib/fablebook/book_live.ex` (canvas render, lines ~772-795, 1067-1109, 1480-1497), `hosts/vanilla/lib/vanilla_web/router.ex`, `hosts/operator/lib/operator_host.ex`, ADR 0003, SEC-03 docs.

</code_context>

<specifics>
## Specific Ideas

Owner adopted Q8 and Q23 recommendations in INT-20261209-04; this phase implements them. No other specific references.

</specifics>

<deferred>
## Deferred Ideas

All-scenarios grid and spike, Canvas diagnostics and hot reload, browser/e2e lane, Doctor core, installer, Q41 render-seam change tracking, CI partition rebalance.

</deferred>
