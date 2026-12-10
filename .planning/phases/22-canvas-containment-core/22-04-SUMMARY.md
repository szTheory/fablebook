---
phase: 22-canvas-containment-core
plan: 04
subsystem: canvas
tags: [ctain-03, adr-0004, phoenix-token, canvas-topic]
requires: [22-03]
provides:
  - Fablebook.CanvasToken (new_id, bucket, mint, verify, topic, strip, salt, max_age, query_key, topic_prefix)
  - Workbench mints a signed fbt token into the iframe src for macro-owned canvases only
  - Canvas action verifies the token, strips fbt before URLState, shows the invalid_canvas_token panel on rejection
  - New contract pin file test/contract/canvas_token_pin_test.exs
affects: [22-05]
key-files:
  created:
    - lib/fablebook/canvas_token.ex
    - test/fablebook/canvas_token_test.exs
    - test/contract/canvas_token_pin_test.exs
    - hosts/vanilla/test/vanilla_web/canvas_token_test.exs
  modified:
    - lib/fablebook/book_live.ex
key-decisions:
  - "Salt 'fablebook canvas topic' is part of the one-way format; owner or ADR confirmation advised before release (research A2)"
  - "Workbench mints only on the connected render and only when Phoenix.Router.route_info resolves the canvas path to live_session :fablebook_canvas"
  - "Journey-step iframes get the same treatment through an optional signer attr"
  - "Boundary-bucket and connect-time src change accepted: the dead render has no token, so the iframe src gains fbt at connect"
status: complete
commits: 3
plan_head_before: 949882ac2fd499b9fa2fba52fbe95b4a28412702
plan_head_after: 1f768b9
actuals:
  tokens: 30000
  tasks: 3
  commits: 3
completed: 2026-12-09
---

# Phase 22 Plan 04: Canvas token Summary

The workbench and each macro-owned canvas now share a PubSub topic only through a `Phoenix.Token`-signed 128-bit id (300 s, fixed salt); a forged, wrong-salt or expired token shows the typed `invalid_canvas_token` panel without running the Scenario.

## Commits
- 140d1ff feat: Fablebook.CanvasToken, unit and property tests, new pin contract file
- b236470 feat: BookLive mints, subscribes, verifies and strips; vanilla ConnTest and live/2 proofs
- 1f768b9 test: root coverage for nil-router, hand-written live_session and invalid-token paths

## What was built
- `Fablebook.CanvasToken` (`@moduledoc false`): id is 16 random bytes url-base64 (22 chars); `mint/3` signs with `signed_at` bucketed to 60 s; `verify/2` fails closed (nil context, non-binary token, wrong shape, any raise) with `Error` type `:invalid_canvas_token` and builds the topic only from an id matching the 22-char pattern; `strip/1` removes the `fbt` pair from the raw query without re-encoding the other pairs and treats a repeated key as an invalid token.
- `BookLive` workbench: on non-canvas actions, the connected mount with a router and endpoint assigns `canvas_topic_id` and `canvas_signer`, subscribes to its topic, and the iframe src (also journey-step iframes) gets `fbt=` only when `route_info` names `:fablebook_canvas`. Hand-written sessions (operator) and nil-router sockets keep the plain src.
- `BookLive` canvas: `handle_params` strips the token first, so `current_uri`, `canonical_canvas_uri?/3` and URLState never see it (`url_state.ex` untouched). Valid: assign `canvas_topic` and subscribe once when connected. Rejected: `canvas_render: {:error, ...}`, no Scenario assigned or invoked, no subscription, panel in `<main class="unavailable-page" data-canvas-token-error>` with h1 "This Canvas link has expired" and copy "Reload the UI catalog to refresh this Canvas".
- The new assigns are absent-tolerant in the template (`Map.get`), so the operator host's hand-built render still works.

## Verification
- `mix test test/fablebook` (655), contract pin and canvas pins, style_attr: pass. Full `mix test test/contract` (550, 16 excluded): pass. `test/fablebook/canvas_token_test.exs` 18 (16 tests, 2 properties, 120 and 150 runs).
- `(cd hosts/vanilla && MIX_ENV=test mix test --warnings-as-errors)`: 30 passed (9 new in canvas_token_test.exs: token minted and verified, forged, wrong salt, expired each through GET and live/2, absent, shared topic with both pids registered, identical src across renders, unknown key still unavailable).
- `(cd hosts/operator && MIX_ENV=test mix test)`: 85 passed, no operator src gained a token (run before the root-only test additions; no operator-visible change since).
- `mix format --check-formatted`, `mix compile --warnings-as-errors`, `mix credo --strict` (no issues), xref cycles (none), `mix dialyzer` (0 errors): pass.
- No existing contract file modified (one added); nothing changed under hosts/operator, `lib/fablebook/url_state.ex`, `.github/`.
- Not-run: full root suite; hosted CI; browser observation that the iframe reloads once at connect (dead render has no token, connected render adds `fbt=`; accepted, a stable per-page value shared by both mounts was not available through a public API); `bin/verify_vanilla_host` (suite itself ran).

## Deviations from Plan
None of Rules 1 to 4. Interpretations: the strip/property tests are `async: false` because the global atom count is sampled; the workbench subscription is attached in `handle_params` (not `mount`) because the live action is the reliable discriminator between canvas and workbench mounts.

## Owner items
- Q46 (expired token on late reconnect, accepted, pending confirmation) was already recorded in OPEN-QUESTIONS.md; no new entry.
- Salt string confirmation advised before release.

## Known Stubs
None.

## Threat Flags
None beyond the plan's threat model (T-22-14..18 mitigated or accepted as planned).

## Self-Check: PASSED
Commits 140d1ff, b236470, 1f768b9 on gsd/22-04-canvas-token; created files present.
