---
phase: 22-canvas-containment-core
plan: 03
subsystem: canvas
tags: [ctain-02, adr-0003, adr-0004, adr-0005, containment, error-panel]
requires: [22-02]
provides:
  - Fablebook.Canvas contains Scenario prepare and render in a monitored child (2000 ms, 8_000_000 words)
  - Bounded.run/3 with opt-in max_heap_words and a :heap_exceeded result
  - BookLive error_panel with data-error-type for render_failed, render_timeout, render_memory_exceeded
  - hosts/vanilla adversarial fixtures and live/2 containment proofs
affects: [22-04, 22-05]
key-files:
  created:
    - lib/fablebook/canvas.ex
    - test/fablebook/bundle/bounded_heap_test.exs
    - test/fablebook/canvas_test.exs
    - test/contract/canvas_caps_pin_test.exs
    - hosts/vanilla/test/support/adversarial/probe.ex
    - hosts/vanilla/test/vanilla_web/canvas_containment_test.exs
  modified:
    - lib/fablebook/bundle/bounded.ex
    - lib/fablebook/book_live.ex
    - .planning/intent/OPEN-QUESTIONS.md
key-decisions:
  - "The panel keeps the existing unavailable-state structure and the h1 'Screen unavailable' (so test/fablebook/render_test.exs passes unchanged) and adds fixed per-type copy plus data-error-type; no link, no style attribute"
  - "A LiveComponent handle_event crash is proven isolated only; no panel after it (INT-20261209-06, resolves Q45)"
  - "Q47 added for the residual: raises inside a LiveComponent's own mount, update, render and handle_event end only that canvas with no typed panel (pending owner confirmation, not blocking)"
status: complete
commits: 3
plan_head_before: 3f10323750bab26bb4c0707bc6df8ca696b96b08
plan_head_after: 219d73077ec14be6c395fceeb2bf5ef5f2b465e8
actuals:
  tokens: 26000
  tasks: 3
  commits: 3
completed: 2026-12-09
---

# Phase 22 Plan 03: Canvas containment Summary

A Scenario that raises, throws, exits, runs past 2000 ms or exceeds 8_000_000 heap words now ends as a typed error panel inside its own canvas, with the workbench and a sibling canvas still running.

## Commits
- 317d07d feat: Bounded.run/3 heap cap, Fablebook.Canvas (contain, prepare, render, probe), caps pin contract file (new), unit tests
- ad65696 feat: BookLive prepares and renders through Canvas once per handle_params; error_panel; adversarial fixtures and containment table on hosts/vanilla
- 219d730 test: Counter LiveComponent fixtures, inline-path probe row, crash isolation test, Q47

## What was built
- `Fablebook.Bundle.Bounded.run/3`: the third argument is opt-in. Without `max_heap_words:` behavior is unchanged (bounded_test.exs and builder_test.exs untouched and green). With it, `:erlang.spawn_opt` applies `max_heap_size` with `kill: true` and a `:killed` DOWN is `{:error, :heap_exceeded}`. Off-heap refc binaries are not counted by the cap and are bounded by the timeout alone (documented in the function doc).
- `Fablebook.Canvas`: caps as module attributes with `timeout_ms/0` and `max_heap_words/0`; `contain/2` maps timeout, heap and raise/throw/exit to fixed-copy `render_timeout`, `render_memory_exceeded`, `render_failed`; `prepare/2` and `render/2` run in the child. `render/2` flattens with `Phoenix.HTML.Safe` in the child. When flatten raises the ArgumentError starting "cannot convert component" (a LiveComponent in the markup) the same child probes the tree (dynamic expressions, comprehensions, function components; LiveComponent structs skipped) and returns `:inline` only if the probe completes. Public APIs only; no named process, no global term, no eval.
- `Fablebook.BookLive`: `prepare_canvas/1` goes through `Canvas.prepare/1` (no `Render.prepare` call remains in book_live.ex), so the workbench no longer runs the Scenario function either. A `canvas_render` assign is computed once per `handle_params` (and after a catalog reload) for the canvas action; `render/1` never calls Canvas.
- Error panel: `<section class="unavailable-state canvas-error" role="alert" data-canvas-error data-error-type>` with fixed copy per type. Non-render errors still show the unchanged unavailable state.

## Verification
- `mix test` bounded_heap_test, bounded_test, builder_test, canvas_test, canvas_caps_pin_test: 66 passed.
- `(cd hosts/vanilla && MIX_ENV=test mix test --warnings-as-errors)`: 21 passed (containment table: 6 failing rows plus control and negative control; component rows: inline render, render-time raise with all pids alive, handle_event crash isolation with fresh mount, non-crashing click control with a failing `assert_down` helper). Only the `times_out` row waits the real 2000 ms.
- `bin/verify_vanilla_host`: passes (21 tests, vanilla dev compile with warnings as errors, hex.audit).
- Root `mix test test/fablebook test/contract/style_attr_test.exs test/contract/canvas_caps_pin_test.exs test/contract/canvas_containment_pins_test.exs`: 638 passed.
- `mix format --check-formatted`, `mix compile --warnings-as-errors`, `mix credo --strict` (no issues), `mix xref graph ... --fail-above 0` (no cycles), `mix dialyzer` (0 errors): pass.
- No existing file under test/contract modified; one added (canvas_caps_pin_test.exs). Nothing changed under hosts/operator, hosts/vanilla/storybook, hosts/vanilla/lib or .github.
- `bin/verify_operator_host`: not-run locally (deps absent); the hosted partition-3 run is the unchanged-pass receipt. `test/contract/prod_guard_test.exs` (heavy) and the full root suite: not-run locally.

## Deviations from Plan
None of Rules 1 to 4. One interpretation, not a deviation: the plan's panel spec gives `<h1>` copy freely; the h1 keeps "Screen unavailable" because test/fablebook/render_test.exs (a Scenario crash shows "Screen unavailable") must pass unchanged. The type-specific sentence follows in a `<p>`.

## Owner decisions applied
- INT-20261209-06 (resolves Q45): isolation only for a LiveComponent `handle_event` crash. The crashed canvas pid is DOWN, the workbench and a sibling stay alive, a fresh mount renders again, and no panel is shown after that crash (ADR 0005 forbids remembering it; `_mounts` is deliberately not used because it also increments on benign reconnects). The typed panel covers render-time failures.
- Q47 added to OPEN-QUESTIONS.md for the residual that no public API can contain (raises in a LiveComponent's own mount, update, render, plus handle_event). Pending owner confirmation, not blocking.

## Not-run rows for plan 22-05
- LiveComponent callback residual (mount, update, render, handle_event): not-met, Q47.
- Browser-level isolation and DOM isolation of the iframe: not-run (server-side proof only).
- The `FablebookCanvas` hook is not present on hosts/vanilla (operator host assets only): not-run.
- Panel styling under hosts without the operator CSS: not-run; no canvas UI-SPEC exists and no visual baseline was created or accepted.
- Operator host local run: not-run.

## Known Stubs
None.

## Threat Flags
None beyond the plan's threat model.

## Self-Check: PASSED
Files and commits 317d07d, ad65696, 219d730 verified present on gsd/22-03-containment.
