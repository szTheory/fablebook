# Phase 22: Canvas containment core - Research

**Researched:** 2026-12-09
**Domain:** Phoenix router macro emission, LiveView process containment, Phoenix.Token, server-side proof (ConnTest, `live/2`, StreamData)
**Confidence:** HIGH for routing, token, process-containment and CI facts (read from code and run locally); MEDIUM for the LiveComponent-crash and "Would navigate" behaviors (see Open Questions)

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

**Canvas route**
- `fablebook/2` emits a second `live_session` for the canvas with no `root_layout` override, reusing the existing canvas URL shape `<mount>/canvas/:book_id/:story_id/:scenario_id` already served by `hosts/operator` and built by `canvas_path/2` — **Reversibility:** costly — the URL is a public contract baked into iframe `src` values and the operator host's hand-written routes
- Macro options `canvas_pipeline` and `canvas_root_layout` are validated with `NimbleOptions` and default to the enclosing scope's pipeline and root layout (ADR 0003) — **Reversibility:** costly — option names are public API once an adopter writes them
- `hosts/operator` keeps its hand-written canvas routes untouched in this phase, so its tests prove "passes unchanged"; `hosts/vanilla` switches to the macro-owned route — **Reversibility:** costly — changing operator routes would change a guarded host

**Containment**
- Scenario render runs in a supervised-less monitored process (`spawn_monitor`) with `max_heap_size` and a 2 s timeout, returning a typed `Fablebook.Error` (`:render_failed`, `:render_timeout`, `:render_memory_exceeded`) that the canvas shows as a typed error panel; types already exist in `Fablebook.Error` — **Reversibility:** costly — the closed error-type list is a published contract and the panel's `data-` attributes become test hooks
- A LiveComponent `handle_event` crash is contained by the canvas being its own LiveView process per iframe; the panel is shown on remount, and the workbench process is unaffected — **Reversibility:** costly — relies on the per-tile iframe default recorded in ADR 0003
- Heap cap value: 8M words, timeout 2000 ms, as module attributes with a test that pins them — **Reversibility:** costly — changing a cap changes which Scenarios render

**Token and event log**
- The topic is `Phoenix.Token`-signed by the canvas endpoint secret with `max_age` 300 s and a fixed salt; forged or expired tokens return `:invalid_canvas_token` — **Reversibility:** one-way — the token format crosses the workbench/iframe boundary and any adopter hook that reads it
- Event log keeps `String.t()` names only, truncates payload inspection to 4096 bytes, and is scoped to the canvas topic; no `String.to_atom`/`to_existing_atom` on input, shown by a StreamData property — **Reversibility:** costly — ADR 0004 binds it

**Claims**
- `sandbox` leaves SEC-03 and the security guide; ADR 0003 gets an amendment (per-tile lazy iframes default, stacked single iframe only for Primitive and Pattern after a passing spike, reversal trigger kept) — **Reversibility:** costly — ADRs are locked decisions

**Decided autonomously**
- [Canvas route] "Keep `Fablebook.BookLive` with `:canvas` live_action, no new module"
- [Containment] "Scenario modules under `test/support/adversarial/` with one failing control per fixture"
- [Containment] "Reuse `unavailable_state` styling with a new `error_panel` function component carrying `data-error-type`"
- [Token and event log] "Private `Fablebook.CanvasToken` module marked `@moduledoc false`"
- [Token and event log] "`handle_event/3`, `handle_info/2`, `handle_params/3` fall-through clauses in `BookLive` log and return `{:noreply, socket}`"
- [Verification] "Phase VERIFICATION.md rows for iframe fidelity and DOM isolation set to `not-run`"
- [Delivery] "Plan 1 docs and ADR 0003 amendment, then contract pin in its own PR before any `lib/**` change"
- [Delivery] "CTAIN-05 Placement and static render: Plan last; drop to the next milestone if the first four plans use the budget"

### Claude's Discretion
Plan count and wave grouping within the five-plan cap; exact names of internal test helpers.

### Deferred Ideas (OUT OF SCOPE)
All-scenarios grid and spike, Canvas diagnostics and hot reload, browser/e2e lane, Doctor core, installer, Q41 render-seam change tracking, CI partition rebalance.
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| CTAIN-01 | `fablebook/2` canvas `live_session`, `canvas_pipeline`/`canvas_root_layout`, vanilla serves, operator unchanged, test on each host | Macro design, nested-scope pipeline finding, vanilla `dev_routes` finding, `bin/verify_vanilla_host` runs no tests today |
| CTAIN-02 | raise/throw/exit/2 s/heap/LiveComponent crash contained, typed panel, failing controls | `Bounded` reuse plus `max_heap_size` (run locally), eager-render finding, LiveComponent caveat |
| CTAIN-03 | Signed topic, forged/expired rejected, string-only 4 KB log, atom property | `Phoenix.Token` API, URLState interaction, operator-src finding, existing atom-count property pattern |
| CTAIN-04 | Catch-all event/info/params, "Event recorded"/"Would navigate to /x", `layout: false` | Catch-alls already exist but are silent; live_session accepts `layout: false` |
| CTAIN-05 | Containers/Placement and static render | NOT feasible in five plans (see Feasibility); recommend defer |
| CTAIN-06 | `sandbox` removed as a claim; ADR 0003 amendment | Exact claim locations listed |
| CTAIN-07 | Verification reports only what ran; ci.yml at most 250 lines, no new job | `ci.yml` is 247 lines; use `bin/verify_vanilla_host`, not ci.yml |
</phase_requirements>

## Project Constraints (from CLAUDE.md)

- Vocabulary: Scenario, Canvas, Book, host app. Never "variant"/"variation"; never "sandbox" as a claim (it appears below only as the claim being removed).
- No runtime eval, no atoms from input (ADR 0004). `Code.eval_*`, `String.to_atom`, `:erlang.binary_to_term` are banned in `lib/` and a BEAM walker enforces it.
- Copy-paste beats a dependency; no new dependency without an ADR. No new dependency is needed here.
- ADR 0021: a PR that modifies (`M`/`D`) a `test/contract/**` file must not also change `lib/**` or `.github/**`; adding (`A`) a contract file is allowed. A PR that modifies `test/planning/**` must not also change `.planning/intent/**` or `.planning/REQUIREMENTS.md`.
- `ci.yml` at most 250 lines, no new job, no `paths:` filters. Currently 247 lines. This phase needs zero `ci.yml` lines (see CTAIN-07).
- Start zero processes in the host; no `name: __MODULE__` singletons, no `:persistent_term`, no `compile_env` outside config (ADR 0005/0008). A transient `spawn_monitor` per render is the same pattern `Bundle.Bounded` already uses.
- `style_attr_test` forbids `style=`, `:style`, `"style"` and `<style` anywhere in `lib/**/*.{ex,heex}`. The error panel must be class-based, with no inline style.
- No PII, no absolute home paths in git. Public LiveView APIs only.
- End GSD flows with the next command; push early; every phase ends in a merged green PR.

## Summary

Eight findings change how this phase should be planned.

1. **Catch-all handlers already exist** in `BookLive` (`handle_info/2` at `lib/fablebook/book_live.ex:66`, `handle_event/3` at `:201`) but are silent. `handle_params/3` has a single clause. CTAIN-04 is mostly recording and displaying, not adding clauses.
2. **Containment must wrap `Render.prepare/2` as well as the render.** Today `prepare_canvas/1` calls the Scenario function inside the LiveView process during `handle_params`. A Scenario function that sleeps or allocates blocks the canvas process before any template renders. And `render_canvas/2` returns a lazy `%Rendered{}` whose expressions evaluate later inside the LiveView diff, outside every `rescue` in `Render`. So today a raising HEEx expression kills the canvas process with no panel.
3. **`Fablebook.Bundle.Bounded` already is the monitored-process-with-timeout seam.** It lacks a heap cap. Verified locally: `:erlang.spawn_opt(..., [:monitor, {:max_heap_size, %{size: 8_000_000, kill: true, error_logger: false}}])` exits with reason `:killed` on overflow, and `Process.exit(self(), :kill)` also gives `:killed` (an `exit(:kill)` call gives `:kill`). Map `:killed` to `:render_memory_exceeded`; the self-kill ambiguity is acceptable and should be documented.
4. **The root test suite has no endpoint, so `live/2` proofs live in host apps.** `hosts/vanilla` has no test run in CI today (`bin/verify_vanilla_host` only compiles). `hosts/vanilla` `mix test` passes locally with 5 tests. `config :vanilla, dev_routes: true` is set only in `config/dev.exs`, so in `MIX_ENV=test` the vanilla router has no Fablebook mount. Add the test run to `bin/verify_vanilla_host` (a script, not `.github/**`) and enable `dev_routes` in vanilla's `config/test.exs`.
5. **`canvas_pipeline` can only add a pipeline.** `Phoenix.Router.Scope.pipe_through/2` appends to the enclosing scope's pipes and raises on a duplicate. "Defaults to the enclosing pipeline" therefore means "adds nothing". Emit the option as a nested `scope "/"` with `pipe_through`. `canvas_root_layout` maps to `live_session ... root_layout:`.
6. **A token in the iframe `src` changes `src` assertions.** `hosts/operator` tests assert `src="#{@root}/canvas/operator/dispatcher_recovery/failed_shipment"` exactly. Tokens must be minted only when the Book is mounted by the macro (signalled through the session), and a missing token must be accepted as "no topic". Forged or expired tokens are rejected. The token also reaches `URLState`/`canonical_canvas_uri?`, which reject unknown query keys, so `BookLive` must strip it before those checks.
7. **A stateful LiveComponent crash cannot show a panel without memory.** After a channel crash the client remounts and the Scenario re-renders fresh; ADR 0005 forbids a host process or `:persistent_term` to remember the crash. The only stateless signal is the `"_mounts"` connect param, which also fires on benign reconnects. See Open Question 1; the planner must resolve this before the plan that owns CTAIN-02.
8. **CTAIN-05 does not fit.** There is no `container`/`placement`/`render:` support in `story.ex`, `catalog.ex` or `compile.fablebook.ex`; Placement CSS has no delivery channel (no `priv/static` chrome, and `style_attr_test` forbids a `<style>` in `lib/`); a static controller plus route plus `phx-*` check is a plan of its own. The four containment plans plus closeout already reach the five-plan cap. Recommend recording the deferral in Plan 1 (the roadmap permits it).

**Primary recommendation:** Reuse and extend `Fablebook.Bundle.Bounded` (heap cap), add `Fablebook.CanvasToken` and a small canvas-render module, run `Render.prepare` and render to markup inside the bounded child, keep stateful-LiveComponent Scenarios on the inline path, prove everything with root unit tests plus new `hosts/vanilla` `live/2` tests run from `bin/verify_vanilla_host`, change no `ci.yml` line, and defer CTAIN-05.

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Canvas route emission (`live_session`, pipeline, root layout) | Frontend Server (router macro in host) | — | Macro expands in the host router at compile time |
| Scenario render containment (timeout, heap, raise/throw/exit) | API / Backend (canvas LiveView process plus transient child) | — | BEAM process isolation; no browser involvement |
| LiveComponent crash isolation | API / Backend (one LiveView process per iframe) | Browser (iframe per tile) | The process boundary is the proof; the iframe boundary is `not-run` |
| Signed topic mint and verify | API / Backend (`Phoenix.Token`, endpoint secret) | Browser (token rides in iframe `src`) | Secret never leaves the server |
| Event log (string names, 4 KB cap) | API / Backend (canvas LiveView assigns plus PubSub broadcast) | Browser (displays the log) | Truncation and typing enforced server-side |
| Catch-all event/params | API / Backend (`BookLive` callbacks) | — | Server-observable subset only; `navigate`/`href` interception is browser-level |
| Error panel | Frontend Server (HEEx function component) | — | Class-based markup, no inline style |
| SEC-03/ADR docs | Docs | — | No runtime tier |
| Fidelity and DOM isolation | Browser | — | `not-run` this phase |

## Standard Stack

### Core (all already in the dependency closure; no additions)

| Library | Version (repo) | Purpose | Why Standard |
|---------|---------|---------|--------------|
| `phoenix` | `>= 1.8.17 and < 2.0.0` (`mix.exs`) | `Phoenix.Token`, router macros, `Phoenix.ConnTest` | Public API |
| `phoenix_live_view` | 1.2.16 in `deps/` (`>= 1.2.9 and < 2.0.0`) | `live_session`, `live/4`, `Phoenix.LiveViewTest` | Public API |
| `nimble_options` | `~> 1.1` | Validate `canvas_pipeline` and `canvas_root_layout` | Already a runtime dependency per project constraints |
| `stream_data` | `~> 1.4`, `only: :test` | Atom-count property | Already allowed by ADR 0029 |
| `lazy_html` | `~> 0.1.16`, `only: :test` (also in vanilla `only: :test`) | DOM assertions in `live/2` tests | Already present |

### Alternatives Considered

| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| Extending `Bundle.Bounded` | New `Task.Supervisor`-based runner | Starts a supervisor (ADR 0005 forbids host processes). Keep `spawn_monitor`. |
| `Phoenix.Token` | `Plug.Crypto.MessageVerifier` directly | The ADR and requirement name `Phoenix.Token`. |

**Installation:** none. No package is added.

**Version verification:** `deps/phoenix_live_view/mix.exs` line 4 reads `@version "1.2.16"`. [VERIFIED: deps/phoenix_live_view/mix.exs:4] Local toolchain: Elixir 1.20.4, OTP 29. [VERIFIED: `elixir --version` this session]

## Package Legitimacy Audit

No external packages are installed or recommended by this phase. Nothing to audit.

**Packages removed due to [SLOP] verdict:** none
**Packages flagged as suspicious [SUS]:** none

## Architecture Patterns

### System Architecture Diagram

```
Browser (iframe src = <mount>/canvas/:book/:story/:scenario[?o=..&fbt=<signed>])
   |
   v
Host endpoint -> host pipeline (:browser, root layout via put_root_layout)
   |            [+ optional nested scope pipe_through canvas_pipeline]
   v
live_session :fablebook_canvas (session %{"book" => Book}, layout: false,
   |                              optional root_layout: canvas_root_layout)
   v
Fablebook.BookLive :canvas  -- mount: verify fbt (Phoenix.Token, max_age 300)
   |        |                         absent -> no topic; invalid/expired -> error panel :invalid_canvas_token
   |        v
   |   handle_params: strip fbt -> canonical URI check -> URLState decode
   |        |
   |        v
   |   Contain.run(prepare + overrides + render_prepared + Safe.to_iodata)
   |        spawn_opt [:monitor, max_heap_size 8M words kill:true], 2000 ms receive-after
   |        |-- {:ok, markup}                  -> assign markup
   |        |-- :timeout                       -> Error :render_timeout
   |        |-- DOWN :killed                   -> Error :render_memory_exceeded
   |        |-- raise/throw/exit               -> Error :render_failed
   |        `-- "cannot convert component"     -> inline Rendered path (stateful LiveComponent)
   v
render/1: markup | error_panel(data-error-type) ; event log region (outside #canvas-screen)
   |
   events: phx-click unknown -> catch-all -> "Event recorded" (string name, 4096-byte inspect)
           patch to other URL -> handle_params catch -> "Would navigate to /x"
           broadcast on "fablebook:canvas:<id>" only when a verified topic exists
```

### Recommended Project Structure

```
lib/fablebook/router.ex              # + canvas live_session, NimbleOptions, nested scope
lib/fablebook/canvas_token.ex        # @moduledoc false: mint/1, verify/2, salt, max_age
lib/fablebook/canvas.ex              # @moduledoc false: contain/render + event-log helpers (or keep in book_live.ex)
lib/fablebook/bundle/bounded.ex      # + max_heap_size option (keep Builder callers unchanged)
lib/fablebook/book_live.ex           # error_panel/1, event log assigns, token verify in mount
test/contract/canvas_containment_pins_test.exs   # NEW file (A): caps, error types, route shape
test/fablebook/canvas_test.exs                   # root unit tests: Contain fixtures, token, log, property
hosts/vanilla/config/test.exs        # + config :vanilla, dev_routes: true
hosts/vanilla/test/vanilla_web/canvas_*_test.exs # live/2 + ConnTest proofs
hosts/vanilla/test/support/adversarial/          # Scenario fixtures that need an endpoint
bin/verify_vanilla_host              # + run_mix test test --warnings-as-errors
```

### Pattern 1: Emit the canvas `live_session` from the macro

`live_session` accepts exactly these options: `@live_session_opts [:layout, :on_mount, :root_layout, :session]`. [VERIFIED: deps/phoenix_live_view/lib/phoenix_live_view/router.ex:265] Both `root_layout: {mod, template}` and `root_layout: false` are accepted, and `layout: false` is accepted. [VERIFIED: router.ex:278-282, and the `:layout` clauses below them]

Constraints read from source:
- `live_session` cannot be nested and a name cannot be redefined ("attempting to redefine live_session"). [VERIFIED: router.ex `__live_session__`] The existing catalog session is `:fablebook_catalog`; use `:fablebook_canvas`. Two `fablebook/2` mounts in one router already collide on the catalog name; that limitation is unchanged by this phase.
- `live/4` evaluates `path` with `bind_quoted`, so `unquote(path) <> "/canvas/:book_id/:story_id/:scenario_id"` is fine. [VERIFIED: router.ex:106-116]
- `pipe_through` appends and raises on a duplicate: "duplicate pipe_through for ... A plug may only be used once inside a scoped pipe_through". [VERIFIED: deps/phoenix/lib/phoenix/router/scope.ex:121-132] `Route.build` is passed `top.pipes`, so a nested scope inherits the parent's pipes. [VERIFIED: scope.ex route build call]
- `NimbleOptions` validates values, but option values reach the macro as AST. `Code.eval_quoted` is banned (ADR 0004; BEAM walker). Follow the existing `literal_book_ast?` approach: `Macro.expand` the alias, accept only atom or `{module_atom, atom}` literals, then hand the literal term to NimbleOptions.

Shape (names are proposals; `credo:disable` comments for fully qualified calls follow the existing style):

```elixir
# Source: pattern derived from lib/fablebook/router.ex (existing) and Phoenix.LiveView.Router docs
quote do
  Phoenix.LiveView.Router.live_session :fablebook_canvas,
    session: %{"book" => unquote(book), "canvas_token" => true},
    layout: false do
    live(unquote(path) <> "/canvas", Fablebook.BookLive, :unavailable, as: :fablebook_canvas_index)
    live(unquote(path) <> "/canvas/:book_id/:story_id/:scenario_id", Fablebook.BookLive, :canvas, as: :fablebook_canvas)
    live(unquote(path) <> "/canvas/*rest", Fablebook.BookLive, :unavailable, as: :fablebook_canvas_rest)
  end
end
```

When `canvas_pipeline` is given, wrap in `scope "/" do pipe_through unquote(pipeline) ... end`. When `canvas_root_layout` is given, add `root_layout: unquote(layout)` to the session options. Mirror the three operator routes (`/canvas`, `/canvas/:book_id/:story_id/:scenario_id`, `/canvas/*rest`) so malformed URLs show the unavailable panel instead of a 404. [VERIFIED: hosts/operator/lib/operator_host.ex:150-152, quoted: `live("/fablebook/canvas", Fablebook.BookLive, :unavailable)`, `live("/fablebook/canvas/:book_id/:story_id/:scenario_id", Fablebook.BookLive, :canvas)`, `live("/fablebook/canvas/*rest", Fablebook.BookLive, :unavailable)`]

The prod guard branch (`if Mix.env() == :prod` raise `CompileError`) already wraps the whole macro, so the canvas session sits under it with no extra work. [VERIFIED: lib/fablebook/router.ex:27-35]

**Canvas URL derivation:** `canvas_path/2` builds `"#{info.path}/canvas/#{info.id}/..."` from the Book's declared `path`, not the mount path. [VERIFIED: lib/fablebook/book_live.ex:1261-1263] For vanilla this works because `VanillaWeb.Storybook` declares `path: "/dev/fablebook"` and the router has `scope "/dev"` plus `fablebook "/fablebook"`. [VERIFIED: hosts/vanilla/storybook/book.ex, hosts/vanilla/lib/vanilla_web/router.ex] Add a test that the macro-emitted route path equals `canvas_path` for the vanilla Book (catches a mount/Book path mismatch).

### Pattern 2: Contain the render (prepare plus render), once per `handle_params`

Reuse `Fablebook.Bundle.Bounded.run/2`. [VERIFIED: lib/fablebook/bundle/bounded.ex] It already: `spawn_monitor`s, receives `{ref, result}`, maps `DOWN` to `{:error, {:exit, reason}}`, and on timeout `Process.exit(pid, :kill)` then `{:error, :timeout}`. `Builder` maps `{:error, :timeout}` to `Error.new(:render_timeout, "Scenario rendering timed out")`. [VERIFIED: lib/fablebook/bundle/builder.ex:73-76]

Needed changes:
- Add heap-capped spawn: replace `spawn_monitor/1` with `:erlang.spawn_opt(fun, [:monitor, {:max_heap_size, %{size: words, kill: true, error_logger: false}}])` when a `max_heap_words:` option is given. Keep the two-arity `run/2` behavior byte-identical for `Builder`.
- Map `{:DOWN, ..., :killed}` to a distinct result (for example `{:error, :killed}`) and the canvas maps that to `:render_memory_exceeded`. Verified locally: heap overflow gives reason `:killed`; `Process.exit(self(), :kill)` also gives `:killed`; `exit(:kill)` gives `:kill`. [VERIFIED: elixir script run this session] The `Bounded.guarded/1` already converts `raise`/`throw`/`exit` into `{:exit, ...}` which map to `:render_failed`.
- `error_logger: false` avoids a log line per overflow.
- 8M words is 64 MB on a 64-bit VM. Off-heap refc binaries are not counted, so a Scenario building a huge binary is bounded by the timeout, not the heap cap. Document it.

Run inside the child, in this order: `Render.prepare(entry, %{})` (the Scenario function), apply overrides, `Render.render_prepared/1`, then `Phoenix.HTML.Safe.to_iodata/1`, returning `IO.iodata_to_binary/1`. Only plain data crosses the process boundary. Call once per `handle_params` and store the result in assigns; never contain inside `render/1` (it re-runs on every diff and would spawn per diff).

Caps as pinned attributes (pin with a contract test via a `@doc false` accessor):

```elixir
@timeout_ms 2_000
@max_heap_words 8_000_000   # "8M words": confirm decimal vs 8 * 1024 * 1024 in Plan 1 (A5)
```

### Pattern 3: LiveComponents force the inline path

`Phoenix.HTML.Safe` for `Phoenix.LiveView.Component` raises `ArgumentError` ("cannot convert component ... with id ... to HTML"). [VERIFIED: deps/phoenix_live_view/lib/phoenix_live_view/engine.ex:18-23] `Rendered`'s `Safe` impl recurses into structs, so any `<.live_component>` inside the Scenario markup makes the flatten step raise. Note `Render.mode/1` supports only function-component subjects (`:attrs_slots`, `:heex`); a LiveComponent subject yields `:unsupported_subject`. [VERIFIED: lib/fablebook/render.ex:62-76] So a stateful LiveComponent can reach the canvas only through a `:heex` Scenario that embeds `<.live_component>`.

Design: in the child, a flatten that raises that specific `ArgumentError` returns `{:ok, :inline}`; the canvas then renders the `%Rendered{}` inline (current behavior). Match on the exception struct plus the message prefix `"cannot convert component"`; pin the message prefix in a test so a LiveView upgrade that rewords it fails loudly. The inline path is not contained against lazy expression raises (process isolation only). State this honestly in docs.

### Pattern 4: Token mint and verify

`Phoenix.Token.verify/4` returns `{:ok, term} | {:error, :expired | :invalid | :missing}`; `:max_age` is in seconds. [VERIFIED: deps/phoenix/lib/phoenix/token.ex:229-231 and :129] The context may be an endpoint module; use `socket.endpoint` in a LiveView (the existing code already does `socket.endpoint.config(:pubsub_server)` at `book_live.ex:912`). [VERIFIED: lib/fablebook/book_live.ex:912]

- Payload: a 128-bit random id (ADR 0004: "a 128-bit random token wrapped in `Phoenix.Token`, verified in the canvas `mount`. Query params never choose a topic."). `:crypto.strong_rand_bytes(16) |> Base.url_encode64(padding: false)`. `:crypto` is already used in `Render.content_digest`.
- Fixed salt (suggest `"fablebook canvas topic"`), `max_age: 300`.
- Topic string: `"fablebook:canvas:" <> id` built from the verified payload, never from a query param.
- Carrier: query key (suggest `fbt`). `URLState.without_state?/2` rejects non-state route pairs, and `patch_state/5` allows only `@route_keys ~w(scenario view)` plus `@state_keys`. [VERIFIED: lib/fablebook/url_state.ex:8-10, 182, 205-218] URLState is mutation-floor guarded; do not edit it. Strip `fbt` from the URI inside `BookLive` before `canonical_canvas_uri?/3`, `decode_view_state`, and `decode_overrides_from_uri`.
- Missing token: accept and run without a topic. Reason: `hosts/operator` must pass unchanged and its tests assert exact iframe `src` values, for example `assert body =~ "src=\"#{@root}/canvas/operator/dispatcher_recovery/failed_shipment\""` [VERIFIED: hosts/operator/test/catalog_ui_test.exs:293]. Mint tokens into iframe `src` only when the session carries the macro marker (`"canvas_token" => true`), which the operator's hand-written session lacks.
- Do not sign inside the template: a fresh `signed_at` second changes `src` on each render and reloads the iframe. Sign once per workbench mount and store the signed string in an assign; rebuild only when the Scenario or state changes.
- `:invalid_canvas_token` is declared in `Fablebook.Error` and pinned by `test/fablebook/error_test.exs`, but nothing in `lib/` uses it yet. [VERIFIED: grep of `invalid_canvas_token` across `lib/` and `test/`, results: `lib/fablebook/error.ex:19,44` and `test/fablebook/error_test.exs:194`]

### Pattern 5: Event log

Keep `%{name: String.t(), payload: String.t()}` entries; `payload = params |> inspect(limit: 50, printable_limit: 4_096) |> String.byte_slice(0, 4_096)` (Elixir 1.13+ `String.byte_slice/3`, UTF-8 safe). Bound the log length (suggest the last 50). `inspect` of a decoded client map creates no atoms. Broadcast `{:fablebook_canvas_event, entry}` only to `"fablebook:canvas:" <> verified_id`; with no verified topic, keep the log local. Display the log in a region outside `#canvas-screen` (for example `role="status"` with `data-canvas-event-log`), class-based.

### Pattern 6: Catch-alls

Existing clauses: `def handle_info(_message, socket), do: {:noreply, socket}` and `def handle_event(_event, _params, socket), do: {:noreply, socket}`. [VERIFIED: lib/fablebook/book_live.ex:66, 201] Change the final `handle_event/3` clause to record when `live_action == :canvas` and stay silent otherwise. `handle_params/3` has one clause that always routes; for `:canvas`, when the incoming URI path differs from `canvas_path(info, entry)` (a patch to another URL inside the canvas session), record `"Would navigate to " <> path` and keep the current Scenario instead of falling to the unavailable panel.

### Anti-Patterns to Avoid

- **Containing inside `render/1`:** re-spawns per diff and blocks the process for up to 2 s per render.
- **Editing `URLState` for the token:** mutation-floor guarded; strip in `BookLive` instead.
- **Starting a supervisor or ETS tombstone to remember crashes:** forbidden by ADR 0005.
- **`<style>`/`style=` in the error panel:** fails `style_attr_test`.
- **Signing the token in the template:** reloads the iframe each render.
- **Editing `hosts/operator` routes:** the locked decision keeps it unchanged.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Topic signing and expiry | Custom HMAC and timestamp | `Phoenix.Token.sign/verify` | Key derivation, constant-time compare, `:expired` vs `:invalid` |
| Timeout and monitoring | A new Task runner | `Fablebook.Bundle.Bounded` | Already tested and used by `Builder` |
| Option validation | Manual `Keyword` checks | `NimbleOptions` | Named in the locked decision |
| UTF-8-safe truncation | `binary_part/3` | `String.byte_slice/3` | Avoids splitting a codepoint |
| Atom-count property | New harness | The pattern in `test/fablebook/controls/security_boundary_test.exs` (`atom_count/0` before and after, warm-up in `setup_all`) | [VERIFIED: that file lines 33-47, 493] |

**Key insight:** every containment primitive already exists in the repo or in Phoenix; the work is wiring, wrapping `prepare`, and proving it.

## Runtime State Inventory

Not a rename/refactor/migration phase. Omitted.

## Common Pitfalls

### Pitfall 1: Contract-test modification trapped with a `lib/**` change
**What goes wrong:** `test/contract/mount_literal_ast_test.exs` finds the catalog `live_session` with the exact pattern `[_, [session: {:%{}, _, [{"book", book}]}], _]` (single-pair map, no other options). [VERIFIED: test/contract/mount_literal_ast_test.exs:123-135] Adding any key to the catalog session map or any option to that `live_session` breaks it, and editing it in the same PR as `lib/**` violates ADR 0021.
**How to avoid:** Keep the catalog `live_session` exactly `session: %{"book" => book}` and put every new key and option on the new canvas session (the prewalk returns the first match). If the token marker must be visible to the catalog, loosen that test in its own preceding PR (an `M` of a contract file with no `lib/**` change is allowed).
**Warning signs:** `mix test test/contract/mount_literal_ast_test.exs` fails after a router edit.

### Pitfall 2: Vanilla tests never run in CI
**What goes wrong:** New `hosts/vanilla/test` files pass locally and never execute hosted. `bin/verify_vanilla_host` only runs `deps.get`, `hex.audit` and `compile`. [VERIFIED: bin/verify_vanilla_host] CI calls it from `ci.yml:65` on partition 2. [VERIFIED: .github/workflows/ci.yml:63-65]
**How to avoid:** Add `run_mix test test --warnings-as-errors` to the script's loop or after it. Do not touch `ci.yml`. `ci_shape_test` pins only the operator line, not this script. [VERIFIED: grep result, ci_shape_test.exs:1075 references only `bin/verify_operator_host`]

### Pitfall 3: Vanilla router has no Fablebook mount in test
`dev_routes` is configured only in `hosts/vanilla/config/dev.exs:46`. [VERIFIED: grep] Add `config :vanilla, dev_routes: true` to `hosts/vanilla/config/test.exs`. The router macro raises only for `Mix.env() == :prod`.

### Pitfall 4: Iframe `src` equality in operator tests
See Pattern 4. A token that appears on the operator session fails about 10 existing assertions (`catalog_ui_test.exs:293, 379, 380, 643`; `controls_*` regexes).

### Pitfall 5: `canvas_pipeline` raises on a duplicate pipe
Passing the enclosing pipeline name raises at compile time. Document that the option adds a pipeline (for example one that calls `put_root_layout`), and validate nothing beyond atom-ness in the macro.

### Pitfall 6: Token expiry on long-lived canvases
`max_age` 300 s is locked, but the token sits in the iframe URL. A canvas LiveView that reconnects after five minutes remounts with the same URL, the token verifies as expired, and the canvas shows the `:invalid_canvas_token` panel. See Open Question 2.

### Pitfall 7: Eager versus lazy evaluation
`render_prepared` returns a `%Rendered{}` whose `dynamic` closure runs later. `rescue` inside `Render` never sees a raising HEEx expression. Contain by flattening (Pattern 2), not by wrapping `render_prepared` alone.

### Pitfall 8: `phx-hook="FablebookCanvas"` on a host without that hook
The canvas template always emits `phx-hook="FablebookCanvas"` (`book_live.ex:776`). The hook exists only in `hosts/operator/priv/static/assets/app.js`. [VERIFIED: grep result] The vanilla host has no such hook, so a browser would log an unknown-hook error. Server tests are unaffected; record it under the `not-run` browser rows rather than injecting JS (ADR 0003: no injected JS).

### Pitfall 9: LiveViewTest crash handling
When a component handler crashes the LiveView, `render_click` exits the test process. Use `Process.flag(:trap_exit, true)` or `catch_exit/1`, monitor `view.pid`, and capture logs. Assert the workbench `live/2` pid and a second canvas pid stay alive.

### Pitfall 10: Timeout fixture cost
A real 2 s timeout makes the suite slower. Give `Contain.run` a `timeout:` option for unit tests and keep exactly one end-to-end 2 s case. Pin the production value separately.

## Code Examples

### Heap-capped monitored run (verified behavior)

```elixir
# Source: verified by running this on Elixir 1.20.4 / OTP 29 this session (heap: :killed)
{pid, ref} =
  :erlang.spawn_opt(fn -> send(parent, {:r, length(Enum.to_list(1..20_000_000))}) end,
    [:monitor, {:max_heap_size, %{size: 8_000_000, kill: true, error_logger: false}}])

receive do
  {:DOWN, ^ref, :process, ^pid, :killed} -> {:error, :render_memory_exceeded}
end
```

### Token verify (public API)

```elixir
# Source: deps/phoenix/lib/phoenix/token.ex:229-231 (spec) and :129 (max_age seconds)
case Phoenix.Token.verify(socket.endpoint, @salt, token, max_age: 300) do
  {:ok, id} when is_binary(id) -> {:ok, "fablebook:canvas:" <> id}
  {:error, _reason} -> {:error, Error.new(:invalid_canvas_token, "This canvas link is invalid or expired.")}
end
```

### Live test with crash (vanilla host)

```elixir
# Source: Phoenix.LiveViewTest public API; shape only, adjust names
{:ok, workbench, _} = live(conn, "/dev/fablebook")
{:ok, canvas, _} = live(conn, "/dev/fablebook/canvas/vanilla/<story>/<scenario>")
{:ok, other, _} = live(conn, "/dev/fablebook/canvas/vanilla/<story>/<other>")
ref = Process.monitor(canvas.pid)
catch_exit(render_click(canvas, "boom", %{}))   # or a component-targeted element
assert_receive {:DOWN, ^ref, :process, _, _}
assert Process.alive?(workbench.pid) and Process.alive?(other.pid)
```

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| Iframe attribute-based confinement as a security claim | Real controls only: no eval, signed topic, dev-only mount, CSP nonces, `frame-ancestors 'self'` | Q23, INT-20261209-04 | CTAIN-06 removes the claim; same-origin content can undo the attribute |
| Single stacked iframe per Story | Per-tile lazy iframes by default | Q8, INT-20261209-04 | ADR 0003 amendment; grid itself deferred |

**Deprecated/outdated:** the `sandbox="allow-scripts allow-same-origin allow-forms"` recipe in `docs/research/QUALITY-PERF-SRE.md:90`.

## Claim locations for CTAIN-06

[VERIFIED: grep this session, line numbers as found]
- `FABLEBOOK-SEED.md:169` SEC-03 text: "Iframe sandbox attributes and `frame-ancestors 'self'`." Also line 316 (vocabulary rule; keep).
- `.planning/PROJECT.md:346` SEC-03 (the `:28` line already records the drop; `:505` is the vocabulary rule, keep).
- `.planning/references/PRODUCT-REQUIREMENTS.md:167` SEC-03. Its header says wording is owner-approved seed wording; CTAIN-06 and INT-20261209-04 authorize the change, so cite them in the edit.
- `docs/research/QUALITY-PERF-SRE.md:90` the `sandbox=...` checklist item.
- `docs/research/INTEROP.md:35` (sandboxed HTML iframe for an email subject kind: a different subject, leave) and `docs/research/UX-DESIGN.md:111,113` (vocabulary table, keep).
- `docs/adr/0003-iframe-canvas-through-host-pipeline.md`: amendment section (follow the `## Amendments (...)` heading convention used by ADR 0006/0007) recording per-tile lazy iframes as default, stacked single iframe only for Primitive and Pattern after a passing spike, and the reversal trigger kept. Also update the Decision bullet "The grid ... renders a story's scenarios stacked in a single iframe". Cite INT-20261209-04. `docs/adr/README.md` links by title only; no table change needed unless the title changes.
- `GLOSSARY.md:27,77` already list "sandbox" under `_Avoid_`; no change.
- **"The security guide" does not exist yet**: `docs/` holds only `adr`, `brand`, `domain`, `research`. ADR 0019 plans the 12 guides for 1.0. CTAIN-06's guide clause is satisfied by the docs that exist; record "no guide yet" as the finding rather than creating a guide.
- `.planning/REQUIREMENTS.md` already carries CTAIN-06. Do not edit it in a PR that also edits `test/planning/**`.

## Existing tests, ADR 0021 split points, budgets

- Contract tests are `test/contract/*.exs` (23 files). Likely collision: `mount_literal_ast_test.exs` (Pitfall 1). Unlikely but run them all after the router change: `prod_guard_test`, `prod_guard_message_test`, `banned_calls_test` (scans every `lib/` BEAM; `Phoenix.Token` and `:crypto` are not in its lists; the `mfa_tier` bans `String.to_atom` and friends), `style_attr_test`, `tarball_test`, `dependency_budget_test` (unchanged: no dependency added), `ci_shape_test` (250-line pin).
- New contract file (`A`) allowed in the same PR as `lib/**`. Suggested: `test/contract/canvas_containment_pins_test.exs` pinning the caps (via `@doc false` accessor), the three error types, and the macro's emitted route shape. Per the locked "Decided autonomously" order, land the pin PR first.
- Non-contract tests to extend: `test/fablebook/render_test.exs` (references `FablebookCanvas`), `test/fablebook/error_test.exs` (closed type list; unchanged), `test/fablebook/controls/security_boundary_test.exs` (atom property pattern, calls `BookLive` callbacks with a hand-built socket), `test/fablebook/bundle/*` (`Bounded` callers).
- Operator tests that must stay green unchanged: `hosts/operator/test/*` run by `bin/verify_operator_host`. Its explicit lists: `test/{bundle,operator_host,controls_security,generic_bundle}_test.exs` and `test/{catalog_ui_test,catalog_reload_test,scenario_fixture_test}.exs`. [VERIFIED: bin/verify_operator_host grep, lines 7-8] `bundle_test.exs:469-486` compares the canvas fragment with bundle markup after normalization; flattening both through `Safe.to_iodata` keeps them identical, but run it.
- Dependency budget: StreamData is already allowed `only: :test` (ADR 0029; `mix.exs:52`). No ADR needed.
- `ci.yml`: 247 lines, 3 lines of headroom. This phase changes none. [VERIFIED: `wc -l` this session]

## CTAIN-05 feasibility

Not feasible within five plans, and the phase should record deferral in Plan 1:
- `story.ex`, `catalog.ex` and `compile.fablebook.ex` contain no `container`, `placement` or `render:` handling [VERIFIED: grep this session returned no matches], so CORE-10 and CORE-14 need DSL, catalog metadata and compile-time validation.
- Placement CSS has no delivery channel: ADR 0003 says "through a nonce'd `<style>`", but `style_attr_test` forbids `<style` in `lib/`, and no chrome CSS asset pipeline exists (`priv/` holds only `plts`). Resolving that is a design decision.
- A static controller needs its own route emission in the macro, a controller, a dead-render path without LiveSocket, and a `phx-*` binding check (the project forbids Floki; the existing `Fablebook.HTML` tokenizer could serve).
Plans 1 to 4 already consume the cap (see Suggested plan split), so the deferral is a scope decision, not a weakening.

## Suggested plan split (five-plan cap)

| Plan | Content | ADR 0021 note |
|------|---------|---------------|
| 1 | ADR 0003 amendment, SEC-03 and doc edits, CTAIN-05 deferral record, contract pin file(s) (`A`), loosen `mount_literal_ast_test` only if needed | Docs and `test/contract` only; no `lib/**`; no `test/planning` edit together with `.planning/REQUIREMENTS.md` |
| 2 | Macro canvas session, `NimbleOptions`, vanilla router/config/test run, `bin/verify_vanilla_host`, CTAIN-01 tests | `lib/**` PR with only new contract files |
| 3 | `Bounded` heap cap, canvas contain, `error_panel`, root unit tests, vanilla adversarial fixtures and `live/2` tests, CTAIN-02 | |
| 4 | `CanvasToken`, session marker, URI strip, event log, catch-alls, atom property, CTAIN-03 and CTAIN-04 | |
| 5 | Verification rows (`not-run`), hosted exact-head receipt, closeout (CTAIN-07) | No CI file edit |

Phase-size note: this is the five-plan cap; if Plan 3 needs the LiveComponent decision (Open Question 1) resolved first, resolve it during plan-checking, not during execution.

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | `fbt` is a free query-key name and `"canvas_token"` a free session key | Pattern 4 | Rename only; low |
| A2 | Salt string `"fablebook canvas topic"` and log length 50 are acceptable | Pattern 4/5 | Salt is part of the one-way token format; owner/ADR confirmation advised before release |
| A3 | A nested `scope "/"` with `pipe_through` joins to the same URL prefix as the enclosing scope | Pattern 1 | Route prefix mismatch; prove with a routes test in Plan 2 |
| A4 | Operator hand-written session lacks any marker key, so no token is minted there | Pattern 4 | Operator tests fail; covered by running operator tests unchanged |
| A5 | "8M words" means 8_000_000 words rather than 8 * 1024 * 1024 | Pattern 2 | Cap differs by about 5 percent; pin whichever is chosen |
| A6 | The `ArgumentError` message prefix "cannot convert component" stays stable across LiveView 1.2.x | Pattern 3 | Inline fallback never triggers; the pinned test detects it |
| A7 | Showing a typed `:render_failed` panel after a remount is not desired for benign reconnects | Open Question 1 | UX choice; owner decision |

## Open Questions (RESOLVED)

Resolutions: Q1 isolation proven, panel for render-time failures only (INT-20261209-06); Q2 accepted, panel reads "Reload the workbench to refresh this Canvas"; Q3 navigate/href interception recorded `not-run`; Q4 adversarial fixtures live under `hosts/vanilla/test/support/adversarial/`; Q5 heap cap is `max_heap_size` 8_000_000 words.

1. **LiveComponent `handle_event` crash and "panel shown on remount"**
   - What we know: the canvas LiveView is its own process; a component crash kills only that process, and the client remounts with a fresh render. [VERIFIED: LiveView docs at `phoenix_live_view.ex:1307`: `"_mounts"` is 0 on first mount and increases on each reconnect] ADR 0005 forbids a host process or `:persistent_term`, so nothing can remember the crash. `"_mounts"` also increments on a benign network reconnect, and the docs add "resets ... on errors".
   - What's unclear: how a typed panel can appear after a crash without false positives.
   - Recommendation: prove isolation (the crashed canvas pid dies; the workbench and a sibling canvas stay alive; a fresh `live/2` renders the Scenario) and show the typed panel only for render-time failures. Surface the gap in Plan 1 and in `.planning/intent/OPEN-QUESTIONS.md` per CLAUDE.md precedence, so the owner confirms or amends CTAIN-02's LiveComponent clause. Do not use `_mounts` as the signal.
2. **Token expiry on reconnect.** With `max_age` 300 s locked, a canvas reconnecting after five minutes shows `:invalid_canvas_token`. Recommendation: accept, word the panel as "Reload the workbench to refresh this Canvas", and note it in the verification report. Re-signing on a timer would reload the iframe and lose state.
3. **"Would navigate to /x" scope.** Server-side, only a patch to another URL inside the canvas live_session reaches `handle_params`. `<.link navigate>` and plain `href` navigate the iframe in the browser, and intercepting them needs client JS (`phx:before-navigate` is browser-level; `PITFALLS.md` Pitfall 5 says so). Recommendation: implement and prove the server-side subset, and record the browser interception as `not-run`.
4. **Adversarial fixture location.** CONTEXT says `test/support/adversarial/`. Fixtures that a `live/2` test mounts must be discoverable by a Book inside an app that has an endpoint, which is `hosts/vanilla`. Recommendation: pure-function fixtures (anonymous functions passed to `Contain.run`) at root for unit tests, and Scenario modules under `hosts/vanilla/test/support/adversarial/` (namespace discovered in `:test` only, since `elixirc_paths(:test)` includes `test/support`). [VERIFIED: hosts/vanilla/mix.exs elixirc_paths] Confirm with the owner only if the root path is considered binding.
5. **Where Book discovery picks up adversarial modules.** `VanillaWeb.Storybook` uses `story_modules: :discover` on namespace `VanillaWeb.Storybook`. Test-only modules under that namespace would appear in the dev Book only if compiled in dev; `test/support` is test-only. Verify with a dev `mix compile` that the Book is unchanged.

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| Elixir / OTP | everything | yes | 1.20.4 / OTP 29 | — |
| `hosts/vanilla/deps` | CTAIN-01..04 live tests | yes (present; `mix test` ran, 5 passed) | — | `mix deps.get` |
| `hosts/operator` deps | operator unchanged run | no `hosts/operator/deps` directory found | — | `bin/verify_operator_host` fetches; hosted CI covers it |
| `gh`, hosted CI | exact-head receipt | assumed | — | — |
| Browser/Playwright | iframe fidelity | not used | — | recorded `not-run` |

**Missing dependencies with no fallback:** none.
**Missing dependencies with fallback:** operator host deps are not installed locally; `bin/verify_operator_host` or hosted CI must produce the "passes unchanged" evidence. Do not claim a local operator run unless it actually ran.

## Validation Architecture

(`workflow.nyquist_validation` was not read as `false`; section included.)

### Test Framework
| Property | Value |
|----------|-------|
| Framework | ExUnit (Elixir 1.20.4), StreamData `~> 1.4`, `Phoenix.LiveViewTest`, `Phoenix.ConnTest` |
| Config file | root `mix.exs` (aliases `ci`), `hosts/vanilla/mix.exs`, `hosts/operator` |
| Quick run command | `mix test test/fablebook/canvas_test.exs test/contract/canvas_containment_pins_test.exs` |
| Vanilla run command | `cd hosts/vanilla && MIX_ENV=test mix test` (same as `bin/verify_vanilla_host` after the edit) |
| Full suite command | `mix ci --partitions 4` locally per lane; hosted CI is the receipt |

### Phase Requirements to Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| CTAIN-01 | Macro emits canvas routes; `get`/`live/2` on vanilla serves a Scenario through its pipeline; operator unchanged | root routes test plus vanilla ConnTest plus operator suite | `mix test test/fablebook/router_canvas_test.exs`; `cd hosts/vanilla && MIX_ENV=test mix test` | Wave 0 (new) |
| CTAIN-01 | `canvas_pipeline` adds a pipe; `canvas_root_layout` sets root layout; invalid option rejected by NimbleOptions | unit (macro expansion and `Phoenix.Router.routes/1`) | same | Wave 0 |
| CTAIN-02 | raise, throw, exit, timeout, heap each return the typed error; a well-behaved control returns markup | unit with `timeout:` override | `mix test test/fablebook/canvas_test.exs` | Wave 0 |
| CTAIN-02 | Panel carries `data-error-type`; one real 2 s timeout end to end | vanilla `live/2` | vanilla run | Wave 0 |
| CTAIN-02 | Component crash kills only that canvas pid; workbench and sibling alive | vanilla `live/2` with monitors | vanilla run | Wave 0 |
| CTAIN-02 | Caps pinned (2000 ms, 8M words) | contract (new file) | `mix test test/contract/canvas_containment_pins_test.exs` | Wave 0 |
| CTAIN-03 | Forged, expired (`signed_at` in the past), and tampered token each give `:invalid_canvas_token`; absent token accepted; valid token subscribes | unit plus vanilla `live/2` | quick plus vanilla | Wave 0 |
| CTAIN-03 | Event log: string names, payload at most 4096 bytes, canvas-scoped broadcast | unit | quick | Wave 0 |
| CTAIN-03 | No atoms created from arbitrary event names/params | StreamData property | quick | Wave 0 |
| CTAIN-04 | Unknown `phx-click` logs "Event recorded"; patch to another URL logs "Would navigate to /x"; unknown `handle_info` ignored; no crash | vanilla `live/2` (`render_click`, `render_patch`, `send`) | vanilla run | Wave 0 |
| CTAIN-04 | Macro canvas session sets `layout: false` | routes inspection | quick | Wave 0 |
| CTAIN-06 | `sandbox` absent from SEC-03 in the four files; ADR 0003 amendment present | grep-based planning check | `rg -n "sandbox" FABLEBOOK-SEED.md .planning/PROJECT.md .planning/references/PRODUCT-REQUIREMENTS.md docs/research/QUALITY-PERF-SRE.md` | Wave 0 (one-off or planning test) |
| CTAIN-07 | `ci.yml` at most 250 lines, no new job | existing contract | `mix test test/contract/ci_shape_test.exs`; `wc -l .github/workflows/ci.yml` | exists |
| CTAIN-07 | Operator passes unchanged | existing | `bin/verify_operator_host` (hosted) | exists |

Each adversarial fixture needs a failing control: the same code path with a well-behaved Scenario must succeed, and a deliberately wrong expectation (for example an uncapped call) must fail the test.

### Sampling Rate
- **Per task commit:** the quick command above, plus `mix format --check-formatted`, `mix compile --warnings-as-errors`, `mix credo --strict`, and `mix xref graph --format cycles --label compile-connected --fail-above 0` (the project's pre-push cheap checks).
- **Per wave merge:** `cd hosts/vanilla && MIX_ENV=test mix test` and `mix test test/contract`.
- **Phase gate:** hosted exact-head CI run green (core, floor, vanilla and operator host checks), recorded as a CI run link.

### Wave 0 Gaps
- [ ] `test/fablebook/canvas_test.exs`, `test/fablebook/router_canvas_test.exs`
- [ ] `test/contract/canvas_containment_pins_test.exs`
- [ ] `hosts/vanilla/test/vanilla_web/canvas_*_test.exs` and `hosts/vanilla/test/support/adversarial/`
- [ ] `hosts/vanilla/config/test.exs` `dev_routes: true`; `bin/verify_vanilla_host` test step
- [ ] Phase VERIFICATION rows: iframe fidelity (real `app.css`, fonts, hooks) `not-run`; DOM isolation `not-run`; `navigate`/`href` interception `not-run`; LiveComponent panel-after-crash per Open Question 1

## Security Domain

### Applicable ASVS Categories

| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2 Authentication | no | dev-only mount; no accounts |
| V3 Session Management | yes | Signed, expiring topic token; no query-param topic |
| V4 Access Control | yes | Dev-only mount (prod `CompileError`); topic scoped per canvas |
| V5 Input Validation | yes | Event names and params treated as strings, size-capped, `NimbleOptions` for macro options |
| V6 Cryptography | yes | `Phoenix.Token` with `secret_key_base`; `:crypto.strong_rand_bytes(16)`; never hand-rolled |

### Known Threat Patterns

| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| PubSub topic hijack from query string (GHSA-mrhx-6pw9-q5fh) | Spoofing/Info disclosure | Topic derived only from a verified token payload |
| Atom-table exhaustion from event params (GHSA-833p-95jq-929q) | DoS | Strings only, StreamData atom-count property, BEAM walker bans |
| Forged or replayed token | Spoofing | Signature plus `max_age` 300; replay within the window yields the same low-value topic id |
| Event-log flood or oversized payload | DoS | 4096-byte truncation, bounded log length, `inspect` limits |
| Scenario DoS (loop, memory) | DoS | Monitored child, 2 s timeout, 8M-word heap kill |
| False security claim from iframe attributes | Misrepresentation | Remove the claim (CTAIN-06); list the real controls |
| Log injection through event names | Tampering | Render via HEEx escaping; names only as text |

## Sources

### Primary (HIGH confidence, read this session)
- `lib/fablebook/router.ex`, `lib/fablebook/book_live.ex` (lines 1-290, 765-796, 854-946, 1060-1110, 1255-1405, 1470-1501), `lib/fablebook/render.ex`, `lib/fablebook/error.ex`, `lib/fablebook/bundle/bounded.ex`, `lib/fablebook/bundle/builder.ex`, `lib/fablebook/url_state.ex`
- `deps/phoenix_live_view/lib/phoenix_live_view/router.ex`, `engine.ex`, `lib/phoenix_live_view.ex:1295-1312`, `assets/js/phoenix_live_view/view.ts`; `deps/phoenix/lib/phoenix/token.ex`, `router/scope.ex`
- `hosts/vanilla` (router, config, mix.exs, storybook, tests, `bin/verify_vanilla_host`), `hosts/operator/lib/operator_host.ex`, operator tests, `.github/workflows/ci.yml`
- `docs/adr/0003`, `0004`, `0021`, `0029`; `test/contract/mount_literal_ast_test.exs`, `banned_calls_test.exs`, `style_attr_test.exs`
- Local runs: `hosts/vanilla` `MIX_ENV=test mix test` (5 passed); spawn_opt heap-kill experiment

### Secondary
- `.planning/research/PITFALLS.md` Pitfalls 4 and 5; `.planning/research/SUMMARY.md`

### Tertiary
- none

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH - no new packages; versions read from repo
- Architecture: HIGH for macro, token, `Bounded`; MEDIUM for inline-LiveComponent fallback (not executed)
- Pitfalls: HIGH - each tied to a read file or a local run

**Research date:** 2026-12-09
**Valid until:** 2027-01-08 (LiveView 1.2.x message and router behavior may move; re-read the pinned "cannot convert component" message on any LiveView bump)
