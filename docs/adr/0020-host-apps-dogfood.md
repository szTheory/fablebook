# 0020. Host apps for CI ("digital twins in CI") and the dogfood plan

**Status:** Accepted · **Cites:** INT-20261028-01 ("digital twin in the ci itself … dont want to over do it")

## Decision
The host apps live in `hosts/`. They have no Ecto, depend on Fablebook via `{:fablebook, path: "../.."}`, and each has its own lockfile and cache key. They are named "host apps" so that **Twin** stays reserved for the fictional organizations in a canon (see GLOSSARY).

1. **`hosts/vanilla`**: literal `phx.new 1.8.16 --no-ecto --no-mailer` output with daisyUI and the installer applied. It drives the floor lockfile, the installer goldens and the clean-room shape. The PR lane runs compile plus 2 smoke specs.
2. **`hosts/operator`**: the adversarial host. It has:
   - custom Tailwind v4 `@theme` tokens, with no daisyUI;
   - self-hosted fonts (the regression case for the serif override);
   - a mount at `/admin/dev/fablebook`;
   - a strict nonce CSP;
   - a custom root layout;
   - `current_scope` `on_mount`;
   - colocated hooks, JS commands and `<.portal>`;
   - streams and async assigns;
   - `to_form`, `:let` slots, and LiveComponents with no attr declarations;
   - Gettext with an RTL locale;
   - a design canon, including an abracabrand-shaped brandbook fixture.

   The PR E2E suite, the visual-core suite and the prod-guard build all run against it.

The five showcase twins (`docs/research/TWINS.md`) live in `hosts/operator`, one Book per product (seven Books; Logistify has three) with its own theme and canon. Shared stories live in `hosts/shared/stories/`. Bomb components and the N-scenario generator live in `test/support/`. There is no third app.

## Dogfood plan
A **skeleton** `hosts/operator` exists from phase 1 (nested `/admin/dev/fablebook` mount, strict nonce CSP, self-hosted fonts, custom tokens) so the prod-guard build, PR E2E and visual-core have an adversarial target from day one; the canvas-fidelity phase fills in the rest of the list above. CI jobs: `core` compiles both host apps; `e2e` runs the vanilla smoke specs and the operator specs plus visual-core. In the dogfood phase:
1. migrate the **mailglass demo** (it has the most stories and the methodology);
2. then **accrue_admin**;
3. then scrypath_ops and threadline.

The LiveView 1.2 upgrade comes first (ADR 0007). Clearance is defined in `.planning/intent/CLEARANCE.md`.

## Amendment (Phase 24 canvas browser proofs, 2026-12-19)
Phase 24 added the real-browser canvas proofs on `hosts/vanilla`. Each item below is a test-only fixture deviation, not a lowered gate: the host keeps its production shape, and the normal host suite still runs without Node.

- **Host-only browser runner.** `hosts/vanilla/mix.exs` declares `{:phoenix_test_playwright, "== 0.19.0", only: :test, runtime: false}` with the resulting `hosts/vanilla/mix.lock` entries. The root `mix.exs`, `mix.lock`, `mix.floor.lock` and the dependency budget are untouched. ADR 0011's Phase 23 amendment owns the pin and placement; ADR 0018 is the dependency justification.
- **Test-only nonce CSP.** `lib/vanilla_web/plugs/browser_csp.ex` assigns a nonce and replaces Phoenix's stock header, but only when `FABLEBOOK_E2E=1`; the dev host and the normal host suite keep the stock CSP. The `:browser_csp` pipeline is passed as the `canvas_pipeline` mount option so it applies to canvas routes only.
- **Nonce on the inline theme script.** `root.html.heex` carries `nonce={assigns[:csp_nonce]}` so the existing no-flash theme bootstrap is allowed under the test policy.
- **Copied hook.** `assets/js/app.js` carries the `FablebookCanvas` hook and `announceCanvasState`, copied from `hosts/operator` per ADR 0018's copy-paste rule rather than imported from a shipped asset.
- **Gated test configuration.** `config/test.exs` and `test/test_helper.exs` enable the server, the Playwright supervisor and `:phoenix_test` `base_url` only when `FABLEBOOK_E2E=1`; otherwise `ExUnit.start(exclude: [:browser])` keeps the browser modules out of the normal host suite.

**The install/DX follow-up.** The library emits `phx-hook="FablebookCanvas"` but ships no registration, so an adopter must copy the hook or run the installer. A shipped hook asset and installer wiring are a follow-up, not part of this phase. The vanilla workbench also has no `#canvas-status` consumer, so the operator host's full parent status protocol is intentionally absent here; that is a known vanilla gap, not a regression.

## Amendment (Phase 26 host consumption, 2026-12-20)
Phase 25 shipped `priv/static/fablebook.css` and `priv/static/fablebook.js`, and Phase 26 consumes them. This supersedes the Phase 24 "Copied hook" bullet and "The install/DX follow-up" paragraph above.

- Each host merges `window.FablebookHooks` at `LiveSocket` construction and carries no local copy of the three hooks.
- `BookLive` emits the nonce'd digest stylesheet link and classic script; a host adds no Fablebook `<link>` or `<script>`.
- The parent Canvas status watcher and the mobile `Browse` and `Attrs` disclosures remain host JavaScript, not shipped hooks.
- The operator keeps its hand-wired `live_session`, journey-preview session and code reloader while adding the two asset routes and the session keys.

This is a wording correction only; no new ADR and no gate change.

## Amendment (Phase 27 topology, 2026-12-20)

Phase 27 resolves the Logistify host's book topology for the canon foundation and the operator board.

- **One Book, two Sections.** There is one Logistify Book with an Operator console Section and a
  Driver app Section, with one product canon layered over the brand canon. Phase 27 renders the
  Operator console's dispatch board; the Driver app Section's screens arrive in Phase 30.
- **The three-Book split remains directional.** Splitting Logistify into three Books remains a later,
  separately activated direction. It is not part of Phase 27 and no gate depends on it.
- **Journeys stay inside one Book.** A Journey cannot reference a Scenario in another Book. This is
  the bounded topology the one-Book/two-Sections model relies on until the later split is activated.
