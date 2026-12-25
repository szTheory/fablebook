# Phase 31: Recovery Journey and evidence - Research

**Researched:** 2026-12-22
**Domain:** Elixir/Phoenix LiveView canon resolution, catalog UI navigation, browser evidence
**Confidence:** HIGH (all findings read from this checkout; no external package changes)

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

**Journey canon entry**
- A `journey` canon entry linked to `job-dispatcher`, with the initiating driver persona recorded as provenance, and five story-qualified steps: driver next stop → failed stop → operator failed shipment → operator bulk selected → operator bulk reassigned.
- Steps are declared as story-qualified Scenario references in the entry frontmatter; the catalog resolves each against the built Stories and Scenarios.
- The catalog build fails when a referenced Scenario is missing, with a typed error naming the journey, step and reference.
- Each step may declare an action with an accessible name; the terminal read step declares none.

**Catalog surface**
- The Book title becomes `Logistify` (owner direction, INT-20261222-01), reflecting both Sections; the rename touches the sidebar, Foundations copy and pinned tests.
- The Journey is a first-class catalog entry with its own id and route; each step links to its Scenario.
- The sidebar separates Screens from Journeys.
- The existing `?view=journeys` listing becomes the canon Journeys listing; a Journey detail route renders the five steps.
- The host-session `journey_previews` map is removed; the Journey renders from canon data only.
- The contract-test rename lands in its own test-only PR under ADR 0021, separate from the implementation.

**Browser proof**
- The existing operator `e2e` leg proves the catalog, the operator board, the driver components and the Journey with computed geometry, `document.fonts.ready` and zero console or page errors on a hosted exact head.
- No new CI job or workflow; `ci.yml` stays within its 250-line cap and exactly three workflows.
- No visual baseline is auto-accepted.

**Owner review**
- The owner reviews named routes and viewports at the exact head, with screenshots as review artifacts, after an adversarial pre-presentation pass.
- The review records a "canon caught issues" report and confirms the `assumed`/`proposal` canon entries.
- Anything unrun is `not-run`, never `pass`.

### Claude's Discretion
- The Journey detail route shape and the step card composition, within the shipped catalog patterns.

### Deferred Ideas (OUT OF SCOPE)
- Placement, static render, Themes, Directions, `mix fablebook.tokens`, the shipper portal and the three-Book split stay directional.
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| RECOVERY-01 | Journey is a canon `journey` entry linked to `job-dispatcher`, records the initiating driver persona as provenance, resolves five story-qualified steps, and the build fails on a missing Scenario. | `Fablebook.Canon.Entry` already admits `journey`; the frontmatter subset already parses the needed shapes; the resolver belongs in `Fablebook.Catalog.build_raw/2` beside `build_coverage/2`; `:broken_citation` is the existing fail-closed pattern. See Patterns 1-2. |
| RECOVERY-02 | All five steps render with real Scenarios, zero gaps, each declared action exists on its Scenario with that accessible name, the terminal step has no action. | `Fablebook.Render.render/3` + `Fablebook.HTML.Tokenizer`/`LazyHTML` already give a structural action-to-screen check (`canon_copy_test.exs:211-228` is the proven seam). See Pattern 3. |
| RECOVERY-03 | Journey is a first-class catalog entry with its own id and route; sidebar separates Screens from Journeys; `journey_previews` removed; contract-test rename in its own PR. | `BookLive` sidebar/overview/listing and `journey_previews` reads are enumerated with lines; `Fablebook.Router` does not own Book routes, so both host routers need one new `live` line. See Patterns 4-6 and Runtime State Inventory. |
| EVID-01 | The existing `e2e` lane's operator leg proves catalog, board, driver components and Journey with geometry, fonts ready and zero errors; hosted exact-head receipt. | `bin/verify_e2e` already starts a dev server and runs `mix test --only browser`; `operator_browser_test.exs` has the helpers but a canvas helper hard-wired to `iframe#book-canvas`. See Pattern 7. |
| EVID-02 | Owner reviews named routes/viewports with screenshots, after the adversarial pass; records "canon caught issues" and confirms `assumed`/`proposal`; nothing unrun is `pass`. | `.planning/VERIFICATION.md` supplies the `judgment`/`authority` classes and the `not-run` rule; `OWNER-UX-FEEDBACK.md` supplies the 5-question pass. See Pattern 8. |
</phase_requirements>

## Summary

Phase 31 has three coupled jobs: give the canon a resolvable `journey` entity, make the catalog render it as a first-class surface, and produce browser plus owner evidence. The canon and evidence halves are well supported by shipped seams. The catalog half is where the cost hides.

Three findings dominate planning:

1. **`journey_previews` is not a cosmetic session map.** It is the only source of the Story-route Journey view (`book_live.ex:18, 562, 638, 687-703, 1336`), and two vanilla-host browser tests depend on it (`ui_contract_backstops_browser_test.exs:16,110-125` and `host_consumption_browser_test.exs:16,51-53,185-192`). Removing it (RECOVERY-03) turns the Story route into the always-"Available states" branch and deletes the only place the deliberately-long Step titles render. The approved UI-SPEC still calls those long titles "the regression case", so the planner must either give a test-only Book a canon journey or rehome that regression deliberately.
2. **Switching the Journeys collections from Stories to canon Journeys orphans every Story that has no component and no journey.** In the operator Book that is `scenario_controls` and `scenario_empty_controls`; the sidebar's `.scenario-link` cue disappears entirely. Nine pinned assertions across five host test files depend on those nodes today.
3. **The Book rename is a recorded-output change, not just a string edit.** `hosts/operator/test/fixtures/manifest/index.json` embeds `"title":"Logistify operator console"` and must be regenerated by `mix fablebook.manifest` under a `Recorded-Output-Change:` trailer; eight assertions across four host test files pin the title.

**Primary recommendation:** Four plans: (31-01) canon entry + build-time resolver + fixture canon; (31-02) test-only move of the Story-route Journey assertions into a dedicated file, landed green before any behavior change; (31-03) catalog surface, sidebar split, `journey_previews` removal and the `Logistify` rename; (31-04) operator browser proof plus the owner-review evidence record.

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Journey frontmatter parsing and kind validation | Canon loader (`Fablebook.Canon`) | — | Entries are files; the loader already owns shape and required keys. |
| Journey step → Scenario resolution | Catalog build (`Fablebook.Catalog`) | — | Only the catalog holds both the merged canon and the built Stories; fail-closed belongs where `build_coverage/2` already fails closed. |
| Journey data on the page | LiveView render (`Fablebook.BookLive`) | — | Server-rendered from `catalog.canon`/`catalog.journeys`; no client state, no hook. |
| Route shape and canonical query | Host routers + `BookLive.handle_params/3` | — | `Fablebook.Router` deliberately owns only the catalog and canvas routes. |
| Step Scenario embedding | Canvas iframe through the host pipeline | Host layout/CSS | ADR 0003; the Journey must not render screen markup inline. |
| Action-to-screen truth | Structural test (Elixir) | Browser leg | A rendered-fragment assertion is cheaper and stricter than a screenshot. |
| Browser proof | Operator host `e2e` leg | — | EVID-01; no new job, no visual baseline. |
| Owner acceptance | Owner (`judgment`/`authority`) | — | Irreducible visual and canon-status judgment (`.planning/VERIFICATION.md`). |

## Standard Stack

**No new dependency is introduced by this phase.** The work uses what is already locked:

| Library | Version (this checkout) | Purpose | Why Standard |
|---------|------------------------|---------|--------------|
| `phoenix_live_view` | 1.2.18 (`hosts/operator/mix.lock:13`) | Workbench LiveView, HEEx, `link patch` | Already the product surface. |
| `phoenix_test_playwright` | `== 0.19.0` (`hosts/operator/mix.exs:56`) | Browser proof | ADR 0011; the operator leg already runs it. |
| `playwright_ex` | `~> 0.15` (resolved 0.16.0 per phase 29 summary) | `Frame.evaluate`, `wait_for_function` | Wrapped by the case module; used directly only through `unwrap/2`. |
| `lazy_html` | 0.1.16 (`hosts/operator/mix.lock:8`) | DOM assertions and accessible-name extraction | Test-only oracle (ADR 0030); already in the operator and root test envs. |
| `stream_data`, `mox` | unchanged | Not required by this phase | — |

**Installation:** none.

**Version verification:** versions read from `hosts/operator/mix.lock` and `hosts/operator/mix.exs` in this session; no registry lookup was needed because no package is added or bumped. [VERIFIED: hosts/operator/mix.lock:8,13,16,17; hosts/operator/mix.exs:55-56]

## Package Legitimacy Audit

Not applicable. Phase 31 installs no external package and changes no lockfile. The Package Legitimacy Gate is skipped for that reason; if a later plan adds a package, this section must be produced before that plan executes.

## Architecture Patterns

### System Architecture Diagram

```
design/product/journeys/<id>.md           compiled Stories (dispatch_board, driver_app, ...)
        |                                          |
        v                                          v
 Fablebook.Canon.load/1                    Fablebook.Catalog.build_stories/2
 (Frontmatter.parse -> Entry.from_frontmatter)      |
        |                                          |
        +------------------+-----------------------+
                           v
             Fablebook.Catalog.resolve_journeys/2      <-- NEW, fail closed
             (journey -> job title, persona who,
              steps -> {story_id, scenario_id} -> built scenario)
                           |
                           v
                  catalog.journeys  (+ catalog.canon)
                           |
        +------------------+------------------+
        v                  v                  v
  ?view=journeys     /book/:id/journeys/:jid   sidebar Journeys group
  (entry cards)      (detail: 5 steps)         (canon journeys only)
                           |
                           v
              each step -> iframe Canvas (host pipeline)
                           |
        +------------------+------------------+
        v                                     v
  structural test                      operator e2e leg
  (Render.render + tokenizer/          (geometry, fonts, zero errors)
   LazyHTML accessible name)
```

### Recommended Project Structure (touched files only)

```
lib/fablebook/
├── canon/entry.ex            # keep key_lines so typed errors name a line
├── catalog.ex                # journeys: field, resolve_journeys/2, fail closed
└── book_live.ex              # :journey_detail action, sidebar/listing/overview
lib/fablebook/catalog_components.ex   # unchanged (tier_groups/section_groups already split)
hosts/operator/
├── storybook/operator_book.ex         # title, session module without journey_previews
├── lib/operator_host.ex               # one new live route before the *rest fallback
├── design/product/journeys/dispatcher-recovery.md   # five story-qualified steps
└── test/journey_catalog_test.exs      # NEW canon surface tests
    test/journey_action_test.exs       # NEW action-to-screen check
hosts/vanilla/
├── lib/vanilla_web/router.ex          # new route, drop the e2e preview plug
├── lib/vanilla_web/plugs/e2e_journey_preview.ex  # delete the plug
└── test/support/long_names.ex         # only if the long-title regression moves here
```

### Pattern 1: The canon entry is already admitted; only the shape is new

`Fablebook.Canon.Entry` already lists `journey` as a kind, so no kind registration is needed:

```elixir
@kinds ~w(term persona job twin rule section journey voice tone)
@statuses ~w(confirmed assumed proposal)
```

[VERIFIED: lib/fablebook/canon/entry.ex:6-7]

The shipped entry today declares five titles but only two scenario references, and no `provenance`:

```yaml
kind: journey
id: dispatcher-recovery
status: proposal
owner: "Fablebook"
reviewed: "2026-12-20"
job: "job-dispatcher"
steps:
  - title: "Report a problem at the stop"
  - title: "Tell dispatch the stop failed"
  - title: "Find the failed shipment"
    scenario: "dispatcher_recovery/failed_shipment"
  - title: "Reassign the selected shipments"
  - title: "Check the reassignment result"
    scenario: "dispatcher_recovery/bulk_reassignment"
```

[VERIFIED: hosts/operator/design/product/journeys/dispatcher-recovery.md:1-17]

The frontmatter subset already parses everything the new shape needs: a block list of maps (depth 2), scalar values, quoted strings, and an inline or block list of scalars for `provenance`. Depth limit is 3 (`@max_depth 3`), so `steps: [{title, scenario, action, description}]` is inside it. [VERIFIED: lib/fablebook/canon/frontmatter.ex:6-9,278-304]

**One gap to close:** `Entry.from_frontmatter/2` receives `key_lines` and then discards it — the struct has no field for it (`@enforce_keys [:id, :kind, :status, :owner, :reviewed, :file, :data, :body]`). [VERIFIED: lib/fablebook/canon/entry.ex:10-11,32-52] The UI-SPEC requires a typed error naming "file, line, key, value and fix" for a missing journey key. Without `key_lines` on the entry, every journey-shape error can only cite `line: 1`. Recommendation: add `key_lines` to the struct and populate it in `from_frontmatter/2` (one field, one assignment, `@moduledoc false` module, additive).

### Pattern 2: The resolver belongs beside `build_coverage/2` and reuses `:broken_citation`

The build pipeline already has the exact shape needed:

```elixir
with {:ok, declaration} <- book_declaration(book_module),
     {:ok, book} <- normalize_book(declaration, book_module),
     {:ok, canon} <- load_canon(book.canon),
     {:ok, modules} <- story_modules(book, book_module),
     {:ok, stories} <- build_stories(modules, book),
     :ok <- ensure_unique_ids(stories),
     {:ok, coverage} <- build_coverage(stories, canon),
     {:ok, components} <- build_components(book.components, stories, reader) do
```

[VERIFIED: lib/fablebook/catalog.ex:155-170]

`build_coverage/2` is the template for "resolve canon against stories, halt on the first error":

```elixir
defp build_coverage(stories, %Canon{} = canon) do
  personas = canon_entries(canon, "persona")
  jobs = canon_entries(canon, "job")
  {findings, _waived} = citation_findings(stories, personas, jobs)

  case Enum.find(findings, &(&1.status == :error)) do
    nil -> {:ok, coverage(stories, canon)}
    %{error: %Error{} = error} -> {:error, error}
  end
end
```

[VERIFIED: lib/fablebook/catalog.ex:1019-1028]

The error type to reuse is `:broken_citation`, whose existing construction carries structured context:

```elixir
Error.new(:broken_citation, "A Scenario cites a record absent from the Book canon", %{
  kind: kind,
  id: id,
  story_id: story.id,
  scenario_id: scenario.id,
  file: file,
  line: line,
  fix: "Add the #{kind} to the Book canon or cite an existing id"
})
```

[VERIFIED: lib/fablebook/catalog.ex:1142-1154]

`@types` in `Fablebook.Error` is a closed list that already contains `:canon_invalid` and `:broken_citation`, so no new error type is needed. [VERIFIED: lib/fablebook/error.ex:12-35]

**Resolver contract to implement** (all fail closed):

| Check | Error type | Details to carry |
|-------|-----------|------------------|
| `title:` missing or blank | `:canon_invalid` | `file`, `line` from `key_lines["title"]`, `key: "title"`, `value`, `fix` |
| `job:` missing or not a canon `job` | `:canon_invalid` / `:broken_citation` | `journey_id`, `job`, `file`, `line`, `fix` |
| `provenance:` missing, not a list, or naming no canon persona | `:canon_invalid` / `:broken_citation` | `journey_id`, `provenance`, `file`, `line`, `fix` |
| `steps:` missing, not a list, or empty | `:canon_invalid` | `journey_id`, `key: "steps"`, `file`, `line`, `fix` |
| step without `title:` | `:canon_invalid` | `journey_id`, step index, `file`, `line`, `fix` |
| step without a story-qualified `scenario:` | `:canon_invalid` | `journey_id`, step title, `file`, `line`, `fix` |
| `scenario:` does not resolve to a built Scenario | `:broken_citation` | `journey_id`, `step`, `reference`, `file`, `line`, `fix` |

The reference format is `"<story_id>/<scenario_id>"`, the same shape the shipped entry uses and the same shape `Fablebook.Bundle` selectors use (`The first segment is the Book id, the last is the Scenario id, and the middle segments rejoined with `/` are the Story id.`). [VERIFIED: hosts/operator/design/product/journeys/dispatcher-recovery.md:13; docs/adr/0030-bundle-tokenizer-test-oracle.md:24]

**Exposure:** add `journeys: [journey()]` to the `catalog` map and its `@type` (the catalog is a plain map, not a struct — no `@enforce_keys` to change). [VERIFIED: lib/fablebook/catalog.ex:88-100] No test pins `Map.keys(catalog)` (grep found none).

### Pattern 3: The action-to-screen check has a proven seam

`canon_copy_test.exs` already renders a real Scenario fragment and walks its tokens:

```elixir
defp scenario_strings(scenario) do
  {:ok, iodata} = Render.render(scenario, %{}, :canvas)
  markup = IO.iodata_to_binary(iodata)
  {:ok, tokens} = Fablebook.HTML.Tokenizer.tokenize(markup)

  tokens
  |> Enum.flat_map(&token_strings/1)
  |> Enum.reject(&(String.trim(&1) == ""))
  |> Enum.map(&normalize/1)
end

defp token_strings({:open, _name, attrs, _self_closing?}) do
  for {name, value} <- attrs, name in @accessible_names, is_binary(value), do: value
end
```

[VERIFIED: hosts/operator/test/canon_copy_test.exs:211-228]

`Render.render/3` takes a catalog scenario map and renders its real subject through `Render.prepare/2` → `:attrs_slots` → the subject component. [VERIFIED: lib/fablebook/render.ex:27-41,79-113,124-139]

The tokenizer emits `{:open, name, attrs, self_closing?}`, `{:close, name}`, `{:text, text}`, `{:comment, text}`. [VERIFIED: lib/fablebook/html/tokenizer.ex:14-21,35-48]

Two workable implementations, both already available in the operator test env:

- **`LazyHTML`** (recommended for this check): `LazyHTML.from_document/1` then query `button, a, [role="button"]` and compare `LazyHTML.text/1` trimmed to the canon action. It handles nesting and entities without hand-walking tokens.
- **Tokenizer walk**: accumulate text between an interactive element's open and close tokens. More code, no new behaviour.

Whichever is chosen, the test must include a **negative control**: a bogus label must not match, so the check cannot pass vacuously.

### Pattern 4: `BookLive` route wiring for a first-class Journey detail

`assign_current_route/3` dispatches on `live_action`; a new `:journey_detail` clause goes beside `:journey`. [VERIFIED: lib/fablebook/book_live.ex:1197-1207]

The existing Story-route Journey action and its canonical check:

```elixir
defp assign_journey(%{"book_id" => book_id, "story_id" => story_id} = params, uri, socket) do
  with %{book: _book} = catalog when not is_nil(catalog) <- socket.assigns.catalog,
       {:ok, info} <- Fablebook.Catalog.resolve_book(catalog, book_id),
       story when not is_nil(story) <- Enum.find(catalog.stories, &(&1.id === story_id)),
       scenario_id = Map.get(params, "scenario"),
       true <- canonical_journey_uri?(uri, info, story, scenario_id) do
    assign_journey_selection(socket, catalog, info, story, scenario_id)
  else
    _ -> unavailable_socket(socket)
  end
end
```

[VERIFIED: lib/fablebook/book_live.ex:1311-1323]

Path helpers to mirror:

```elixir
defp book_path(info), do: "#{info.path}/book/#{info.id}"
defp journeys_path(info), do: "#{book_path(info)}?view=journeys"
defp journey_path(info, story), do: "#{book_path(info)}/journey/#{URI.encode_www_form(story.id)}"
```

[VERIFIED: lib/fablebook/book_live.ex:1529-1541]

`canonical_query?/2` delegates to `URLState.without_state?/2`; a detail route with any query is non-canonical, so pass `nil` as the expected query (same as `canonical_canvas_uri?/3`). [VERIFIED: lib/fablebook/book_live.ex:1614-1617]

**The router macro does not own Book routes.** `fablebook/3` emits only `<path>`, `<path>/canvas`, `<path>/canvas/:book_id/:story_id/:scenario_id` and the two canvas fallbacks. [VERIFIED: lib/fablebook/router.ex:73-108,141-170] Both hosts declare the Book routes themselves:

```elixir
live("/fablebook/book/:book_id/journey/:story_id", Fablebook.BookLive, :journey)
live("/fablebook/book/:book_id/screen/:component_id", Fablebook.BookLive, :screen)
live("/fablebook/book/*rest", Fablebook.BookLive, :unavailable)
```

[VERIFIED: hosts/operator/lib/operator_host.ex:151-153; hosts/vanilla/lib/vanilla_web/router.ex:77-79]

The new `journeys/:journey_id` line must sit **before** the `*rest` fallback in both files, inside the existing `live_session` (so the host session still supplies `book`, `asset_base` and the nonce).

### Pattern 5: The sidebar and overview switch from Stories to canon Journeys

Today the sidebar group iterates `@stories` and nests each story's scenario groups; the overview collection does the same. [VERIFIED: lib/fablebook/book_live.ex:543-586,630-653]

The component tree already does the Screens/Areas/Patterns/Primitives split that the sidebar needs, via a private `@tiers` list and `tier_groups/1` → `section_groups/1`:

```elixir
@tiers [
  {:screen, "Screens"},
  {:area, "Areas"},
  {:pattern, "Patterns"},
  {:primitive, "Primitives"}
]
```

[VERIFIED: lib/fablebook/catalog_components.ex:6-11,150-181]

`tier_groups/1` and `section_groups/1` are private and are **not** the mechanism for the Journeys group: the Journeys group is canon data, not components. Keep `CatalogComponents` unchanged and render the Journeys group directly in `book_live.ex` from `catalog.journeys`. The existing order assertion (`journeys-heading` before `>Screens</h2>`) stays valid because the group already precedes the components tree. [VERIFIED: hosts/operator/test/catalog_ui_test.exs:280]

The sidebar link class `.journey-link` is reused for canon journey entries, so the `aria-current` bookmark CSS keeps working. [VERIFIED: assets/css/fablebook.css:337-356]

### Pattern 6: `journey_previews` removal is a multi-file deletion, not a one-line assign

Current reads, all in `book_live.ex`:

| Line | Use |
|------|-----|
| 18 | `assign(:journey_previews, Map.get(session, "journey_previews", %{}))` in `mount` |
| 562 | sidebar: hide scenario children when a preview exists |
| 638, 641 | overview: hide scenario children when a preview exists |
| 687 | Journey view description fallback |
| 694-695 | render `.journey_steps` with the preview |
| 703 | otherwise render the "Available states" section |
| 1133 | `assign_defaults` initial value |
| 1336 | `assign_journey_entry` branches on `Map.has_key?` |

[VERIFIED: lib/fablebook/book_live.ex:18,562,638,641,687,694-695,703,1133,1336]

`journey_steps/1` (lines 1074-1122) becomes unreachable and should be deleted; it also carries the only `phx-hook="FablebookJourneySteps"` usage. [VERIFIED: lib/fablebook/book_live.ex:1074-1122] The shipped hook asset stays (UI-SPEC), and `AssetJsContentTest` still requires all three hook names. [VERIFIED: test/contract/asset_js_content_test.exs:6-10,24]

Host-side session providers that must lose the key (and should be renamed, since the name would then lie):

- `OperatorHost.Book.JourneyPreview` at `hosts/operator/storybook/operator_book.ex:119-160`, referenced by `hosts/operator/lib/operator_host.ex:147`.
- `VanillaWeb.Book.JourneyPreview` and `VanillaWeb.Plugs.E2eJourneyPreview` at `hosts/vanilla/lib/vanilla_web/plugs/e2e_journey_preview.ex:1-53`, referenced by `hosts/vanilla/lib/vanilla_web/router.ex:12,33,74`.

[VERIFIED: hosts/operator/storybook/operator_book.ex:119-160; hosts/operator/lib/operator_host.ex:147; hosts/vanilla/lib/vanilla_web/plugs/e2e_journey_preview.ex:1-53; hosts/vanilla/lib/vanilla_web/router.ex:12,33,74]

### Pattern 7: Extending the operator browser leg without a new job

`bin/verify_e2e` already: installs Playwright into `hosts/vanilla/assets`, runs the vanilla browser tests, starts a `MIX_ENV=dev` operator server on `FABLEBOOK_OPERATOR_PORT` (default 4019) with a 180-try readiness poll, runs `MIX_ENV=test FABLEBOOK_E2E=1 FABLEBOOK_OPERATOR_E2E_URL=... mix test --only browser`, kills the exact PID and asserts the port is free. [VERIFIED: bin/verify_e2e:46-129]

`ci.yml` runs that script as the single step of the `e2e` job. [VERIFIED: .github/workflows/ci.yml:179-198]

The existing test module already has the pieces, with one hard-coded selector to generalise:

```elixir
defp wait_for_canvas(conn, selector) do
  wait_for_function(
    conn,
    """
    () => {
      const frame = document.querySelector("iframe#book-canvas")
      return !!(frame && frame.contentDocument && frame.contentDocument.querySelector("#{selector}"))
    }
    """,
    "the canvas iframe never loaded #{selector}"
  )
end
```

[VERIFIED: hosts/operator/test/operator_browser_test.exs:247-258]

The Journey detail renders five `iframe.journey-step-frame` with **no id** and `loading="lazy"` (UI-SPEC step anatomy). `wait_for_canvas/2` therefore needs a frame-selector parameter, and each lazy frame must be scrolled into view before its `contentDocument` is read.

### Pattern 8: Owner evidence fits the existing UAT shape

`.planning/VERIFICATION.md` fixes the human-item classes (`judgment`, `authority`, `product-decision`), requires `why_human` to name the automated check already attempted, and states that a check that did not run is `not-run`, never `pass`. [VERIFIED: .planning/VERIFICATION.md:17-31]

`OWNER-UX-FEEDBACK.md` supplies the five pre-presentation questions and the rule that screenshots stay local and out of public PRs unless asked. [VERIFIED: .planning/references/OWNER-UX-FEEDBACK.md:45-58]

ADR 0012 already fixes that agent-written canon entries stay `proposal` until a person confirms them, which is why the `assumed`/`proposal` confirmation is an `authority` item, not a UI bug. [VERIFIED: docs/adr/0012-canon-format.md:39-41]

### Anti-Patterns to Avoid

- **Reading the design directory a second time in `BookLive`.** The UI-SPEC forbids it; use `catalog.canon`/`catalog.journeys`.
- **Adding a `journeys` Story tier or a `:journey` component tier.** Journeys are canon entries, not Stories; `Fablebook.Story` tiers are `[:primitive, :pattern, :area, :screen]`. [VERIFIED: lib/fablebook/story.ex:13]
- **Reusing `/journey/:story_id` for the detail.** It is the Story route and is canonical by path; a journey id could collide with a Story id.
- **Hand-editing `hosts/operator/test/fixtures/manifest/*.json`.** Regenerate with `MIX_ENV=test mix fablebook.manifest`; the task writes `hosts/operator/test/fixtures/manifest`. [VERIFIED: hosts/operator/storybook/mix/tasks/fablebook.manifest.ex:8-24]
- **Editing `test/contract/**` in the implementation PR.** ADR 0021's enforced table covers `test/contract/**` and `test/planning/**` only. [VERIFIED: docs/adr/0021-delivery-rules.md:20-33]
- **A new CI job or workflow step.** The e2e job is one `bin/verify_e2e` call and `ci.yml` is 240 lines against a 250 cap. [VERIFIED: .github/workflows/ci.yml:198; `wc -l` = 240]

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Parsing journey frontmatter | A second YAML-ish reader | `Fablebook.Canon.Frontmatter.parse/2` | It already handles block lists of maps, inline lists and quoting, with typed errors. |
| Resolving `story/scenario` references | A new selector format | `"<story_id>/<scenario_id>"` split on `/`, matched against `story.scenarios` | Same shape the shipped entry and bundle selectors already use. |
| Finding an element's accessible name | A regex over HTML | `LazyHTML` query + `LazyHTML.text/1`, or the shipped tokenizer | Nesting, entities and attribute forms break regexes. |
| Reading a Scenario's rendered fragment | Re-implementing the Canvas render | `Fablebook.Render.render(scenario, %{}, :canvas)` | It is the same seam `canon_copy_test` proves today. |
| Waiting for a frame | `Process.sleep` or `setTimeout` | `PhoenixTest.Playwright.unwrap/2` + `PlaywrightEx.Frame.wait_for_function/2` | UI-SPEC forbids timing crutches; the existing helper already does it. |
| A Journeys sidebar group builder | Extending `CatalogComponents.tier_groups/1` | Render the group in `book_live.ex` from `catalog.journeys` | `tier_groups/1` groups components by tier, a different domain. |
| A visual baseline | A screenshot diff | The existing structural assertions plus the owner's local screenshots | Phase 31 accepts no baseline. |

**Key insight:** every hard part of this phase already has a shipped seam. The risk is not missing machinery; it is missing a *consumer* — the pinned tests and the vanilla browser leg that assume the Story-route Journey view exists.

## Runtime State Inventory

Phase 31 is a rename plus a session-data removal, so the runtime inventory is required.

| Category | Items Found | Action Required |
|----------|-------------|------------------|
| **Stored data** | None. The canon is read-only files; no database, no cache, no collection name embeds `Logistify operator console` or `journey_previews`. Verified by grepping the repo for both strings outside `_build`. | None |
| **Live service config** | None. The only external services are CI (GitHub Actions) and the pinned Logistify source repository, neither of which carries the Book title or the session key. | None |
| **OS-registered state** | None. No scheduler, unit, plist or pm2 process references either string. | None |
| **Secrets/env vars** | `FABLEBOOK_OPERATOR_E2E_URL`, `FABLEBOOK_OPERATOR_PORT`, `FABLEBOOK_E2E` are env *names* only; no value or key embeds the renamed string, and no env var is renamed. | None |
| **Build artifacts** | (1) `hosts/operator/test/fixtures/manifest/index.json` embeds `"title":"Logistify operator console"` — a recorded output that must be regenerated. (2) `priv/static/fablebook.css` is a committed copy of `assets/css/fablebook.css`; new `journey-*` selectors require `bin/build_chrome_assets` or `AssetDriftTest` fails. (3) `hosts/operator/_build/.../bundles` is regenerated by the test suite; bundle goldens in `hosts/operator/test/fixtures/bundles/*` do **not** contain the Book title. | Regenerate the manifest with `Recorded-Output-Change:` trailer; rebuild chrome assets; no bundle-golden change from the rename |

## Common Pitfalls

### Pitfall 1: Removing `journey_previews` silently deletes the vanilla long-title regression case
**What goes wrong:** `ui_contract_backstops_browser_test.exs` visits `@journey "/dev/fablebook/book/vanilla/journey/header?scenario=title_only"` and asserts `#journey-step-1 h3` wraps without truncation; `host_consumption_browser_test.exs` asserts `#journey-steps[data-selected-step='journey-step-1']` and that the hook focuses that heading. Both come from the e2e preview plug.
**Why it happens:** the Story route only renders steps when `journey_previews[story.id]` exists.
**How to avoid:** decide deliberately (Open Question 1). Either give a test-only Book a canon journey with long step titles, or move the long-title regression to the canon Journey and record the change.
**Warning signs:** `#journey-step-1` not found in the vanilla leg; the `e2e` job goes red before the operator leg runs.

### Pitfall 2: `loading="lazy"` frames are not loaded when the assertion runs
**What goes wrong:** `frame.contentDocument` is `null` for the off-screen steps, so the browser proof flakes or fails.
**Why it happens:** the step frames are lazy by design (UI-SPEC step anatomy).
**How to avoid:** `scrollIntoView()` each frame inside a `wait_for_function`, then read its document; never assert on a frame without a wait.
**Warning signs:** "the frame never loaded" messages for steps 3-5 only.

### Pitfall 3: The manifest fixture pins source lines, not just content
**What goes wrong:** editing `operator_book.ex` above line 41 shifts `"line": 41` in `index.json` and the reload test's `diagnostic.position == 41`.
**Why it happens:** the manifest records `source: {file, line}` for every Story and Scenario; `catalog_reload_test.exs` asserts the position of the duplicate-subject diagnostic.
**How to avoid:** change the title on line 7 (same line count) and delete the session module at the end of the file; regenerate the manifest; take the position pin from the tool's own output.
**Warning signs:** manifest `--check` fails; the reload test reports a different position.

### Pitfall 4: The sidebar switch orphans Stories that have neither a component nor a journey
**What goes wrong:** `scenario_controls` and `scenario_empty_controls` are reachable only through the story list today; after the switch nothing links to them.
**Why it happens:** the components tree iterates `catalog.components`, and those Stories are not declared components.
**How to avoid:** accept it explicitly (UI-SPEC scope) and record it in the review record, or add a follow-up; do not silently widen the phase.
**Warning signs:** `controls_url_test`/`controls_security_test` still pass by URL but the sidebar cue assertion fails.

### Pitfall 5: The fixture canon journey breaks the canon integration test
**What goes wrong:** `Catalog.build(CanonFixtures.Book)` starts failing once unresolved steps are an error, because `test/fixtures/canon/product/journeys/dispatcher-recovery.md` references `dispatcher_recovery/failed_shipment` and the fixture Book declares `story_modules: []`.
**Why it happens:** the fixture journey mirrors the operator one but has no stories.
**How to avoid:** add one fixture Story with a resolvable scenario and shrink the fixture journey to that reference (keeping the `entry?(canon.entries, "journey", "dispatcher-recovery")` assertion), or remove the fixture journey and its assertion.
**Warning signs:** `test/fablebook/canon/catalog_integration_test.exs:10` fails with a `:broken_citation`.

### Pitfall 6: New operator test files never run in CI
**What goes wrong:** `bin/verify_operator_host` runs an explicit file list; a new `journey_catalog_test.exs` or `journey_action_test.exs` is invisible to CI.
**Why it happens:** the script enumerates files rather than globbing. [VERIFIED: bin/verify_operator_host:5-6]
**How to avoid:** add each new file to that list in the same PR; `ci_scripts_test` only counts dispatched commands, so the list change is safe. [VERIFIED: test/contract/ci_scripts_test.exs:47-52]
**Warning signs:** the test passes locally, the hosted run never mentions it.

### Pitfall 7: Treating ADR 0021 as covering host tests
**What goes wrong:** the planner blocks the rename behind a rule that does not apply, or skips the sequencing that does.
**Why it happens:** the enforced guard table is `test/contract/**` → `lib/**`/`.github/**` and `test/planning/**` → `.planning/intent/**`/`.planning/REQUIREMENTS.md`. Host tests are outside it. [VERIFIED: docs/adr/0021-delivery-rules.md:22-27]
**How to avoid:** honour the phase's own decision (a test-only move PR) for host tests, and keep the hard ADR rule for `test/contract/**` — which this phase should not need to touch at all.
**Warning signs:** a plan that edits `test/contract/asset_css_content_test.exs` to list the new selectors (unnecessary; that test asserts a subset).

### Pitfall 8: The `?view=journeys` heading id and the listing list class are pinned
**What goes wrong:** renaming `<ul class="book-overview-journeys">` to `.journey-entry-list` breaks `operator_host_test.exs:163-175`; changing the `h1` id breaks nothing required, so keep it.
**Why it happens:** the existing listing test extracts the `<ul>` by regex.
**How to avoid:** keep `id="book-overview-journeys-heading"`; update the extraction to the new list class in the same plan that changes the markup.
**Warning signs:** `Regex.run` returning `nil` and a confusing `MatchError`.

### Pitfall 9: The rename touches a stale code comment
**What goes wrong:** `driver_app.ex` still says "The Book title stays `Logistify operator console` while the Book now contains a Driver app", which becomes false.
**Why it happens:** Phase 30 recorded the decision as a comment.
**How to avoid:** update it in the rename plan; it is documentation, not a guard.
**Warning signs:** a reviewer greps for the old title and finds a contradiction.

### Pitfall 10: `journey_steps/1` left in place with no caller
**What goes wrong:** the component survives, still references `phx-hook="FablebookJourneySteps"`, and `BookLive` accumulates dead code.
**Why it happens:** it is private, so nothing fails when it loses its last caller.
**How to avoid:** delete it with the `journey_previews` removal; keep the hook asset and its content contract.
**Warning signs:** `grep phx-hook` finds the hook in the Journey surface, contradicting the UI-SPEC's "no hook on the Journey page".

## Code Examples

### Resolving journeys at build (shape, not final code)

```elixir
# lib/fablebook/catalog.ex — beside build_coverage/2
defp resolve_journeys(nil, _stories), do: {:ok, []}

defp resolve_journeys(%Canon{entries: entries}, stories) do
  scenarios =
    for story <- stories, scenario <- story.scenarios, into: %{} do
      {{scenario.story_id, scenario.id}, scenario}
    end

  entries
  |> Enum.filter(&(&1.kind == "journey"))
  |> Enum.reduce_while({:ok, []}, fn entry, {:ok, acc} ->
    case resolve_journey(entry, scenarios) do
      {:ok, journey} -> {:cont, {:ok, [journey | acc]}}
      {:error, %Error{} = error} -> {:halt, {:error, error}}
    end
  end)
  |> case do
    {:ok, journeys} -> {:ok, Enum.reverse(journeys)}
    error -> error
  end
end
```

### Action-to-screen structural check (shape)

```elixir
# hosts/operator/test/journey_action_test.exs
{:ok, catalog} = Catalog.build(OperatorHost.Book)

for journey <- catalog.journeys,
    step <- journey.steps,
    step.action != nil do
  {:ok, iodata} = Render.render(step.scenario, %{}, :canvas)
  doc = iodata |> IO.iodata_to_binary() |> LazyHTML.from_fragment()

  names =
    doc
    |> LazyHTML.query(~s{button, a, [role="button"]})
    |> Enum.map(&(&1 |> LazyHTML.text() |> String.trim()))

  assert step.action in names,
         "step #{inspect(step.title)} declares #{inspect(step.action)}; the screen offers #{inspect(names)}"
end
```

### Canonical detail route (shape)

```elixir
# hosts/operator/lib/operator_host.ex, before the "*rest" fallback
live("/fablebook/book/:book_id/journeys/:journey_id", Fablebook.BookLive, :journey_detail)
```

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| Journeys declared inside job files as linear steps | Journeys are separate `product/journeys/<id>.md` entries with story-qualified steps | Phase 27 ADR 0012 amendment | Phase 31 enforces what Phase 27 loaded as a warning. [VERIFIED: docs/adr/0012-canon-format.md:48-51] |
| Sidebar lists Stories, then each Story's Scenario groups | Sidebar separates Screens (components tree) from Journeys (canon) | Phase 31 | Scenario reachability moves to the Screens tree and the Journey detail. |
| Story-route Journey preview from the host session | Canon Journey detail route | Phase 31 | Removes the only host-supplied page data in the catalog. |
| Book title `Logistify operator console` | `Logistify` | Phase 31 (INT-20261222-01) | Recorded-output regeneration. |

**Deprecated/outdated:**
- `journey_previews` session key: retired by RECOVERY-03.
- `.journey-step-gap` markup: retired; a gap cannot reach the UI because the build fails.
- `Fablebook.BookLive.journey_steps/1`: retired with its only caller.

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | The five action labels exist verbatim on the rendered screens: `Report a problem` (driver next stop secondary button), `Nobody was there` (failed-reason button), `Reassign` (failed row and bulk bar) | Pattern 3 | The action check fails at implementation and the canon copy must change; the labels were read from `driver_app.ex:99,350` and `dispatch_board.ex:167,488` but not rendered this session. |
| A2 | `test/fixtures/canon` can gain one fixture Story without breaking the canon fixture's other consumers | Pitfall 5 | The fixture canon is shared by several tests; a Story with citations could change coverage assertions. |
| A3 | The owner's visual review can be satisfied with local screenshots and no committed baseline | Pattern 8 | If the owner wants committed baselines, that is a separate ADR 0011 change. |
| A4 | The `e2e` job duration stays under its 20-minute timeout with five lazy frames and two extra geometry tests | Pattern 7 | Hosted duration grows; the job is off the critical path at 132 s today. |
| A5 | A `provenance:` list on a journey entry needs no new frontmatter grammar | Pattern 1 | If the parser rejects it, a small parser change lands with its own property tests. |

## Open Questions (RESOLVED)

Resolved by the Phase 31 plans: Q1 by 31-04 (test-only canon on the long-names Book), Q2 by 31-03 (childless sidebar, recorded reachability change), Q3 by 31-03 (recorded, no fallback group), and Q4 by 31-02 plus 31-03 (test-only move, title pins with the rename; deviation recorded as Q48 in `.planning/intent/OPEN-QUESTIONS.md`).

1. **Where does the long-title Step regression live after `journey_previews` is removed?**
   - What we know: the UI-SPEC calls the vanilla fixture's long step titles "the regression case", but RECOVERY-03 removes the only mechanism that renders them there.
   - What's unclear: whether the planner should give a test-only Book a canon journey, or rehome the regression.
   - Recommendation: give `VanillaWeb.LongNamesBook` (test-only, behind `/dev/fablebook-long`) a minimal canon whose single journey carries the two long step titles, and repoint the two vanilla assertions at the new detail route. Cost is a small canon fixture (a token file with contrast pairs, a `scheme.json`, a `provenance.json`, one journey entry, one Story with one Scenario) — `Canon.load/1` requires `scheme.json`, `provenance.json` and `color.contrast-pairs`, so a two-file fixture is not enough. If that cost is unacceptable, the fallback is to assert the Story route's "Available states" surface and record the long-title Step regression as moved to the operator catalog UI test (LiveView, not browser) with an explicit note.

2. **Does the sidebar keep Scenario children under a Journey?**
   - What we know: the UI-SPEC defines the group as "each canon journey links to its detail" and the card anatomy has no children; but OWNER-UX-FEEDBACK says a Journey tree shows its child list labelled "Scenarios".
   - What's unclear: whether "Screens from Journeys" means the child lists go away entirely.
   - Recommendation: follow the UI-SPEC literally (childless journey entries) and record the reachability change as a deliberate, owner-visible difference. The Journey detail's five Scenario links and the Screens tree keep every Scenario reachable.

3. **What happens to Stories that are neither components nor canon journeys?**
   - What we know: `scenario_controls` and `scenario_empty_controls` lose their only link.
   - What's unclear: whether the owner wants a fallback "Stories" group.
   - Recommendation: accept and record; a fallback group is a separate phase (it reintroduces the exact collection this phase replaces).

4. **Is the title-copy test change separable into a test-only PR?**
   - What we know: ADR 0021's enforced table does not cover host tests; the phase decision still asks for a test-only rename PR.
   - What's unclear: how a title assertion can be green before the title changes.
   - Recommendation: make the test-only PR the **move** of the Story-route Journey assertions into `hosts/operator/test/journey_catalog_test.exs` with unchanged expectations (green because behaviour is unchanged), and change the title assertions with the title in the implementation PR. Record the reasoning in the plan so the sequencing is auditable.

5. **Does `catalog.journeys` become public surface?**
   - What we know: the catalog is a plain map type with no public struct; adding a field is additive.
   - What's unclear: whether the field should be documented in `Fablebook.Catalog`'s moduledoc.
   - Recommendation: add the field and one `@type journey`, keep `@moduledoc` unchanged (the module is already public and describes assembly, not fields).

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| Elixir / OTP | Everything | ✓ | project-pinned (floor + latest lanes) | — |
| Node + npm | `bin/verify_e2e` only | ✓ locally; installed in CI by the script | `playwright@1.64.1` fetched by the script | — |
| Playwright browsers | Operator/vanilla browser legs | ✓ | image `mcr.microsoft.com/playwright@sha256:2f05f8…` | local run supplements, hosted receipt required |
| `lazy_html` | Structural DOM assertions | ✓ | 0.1.16 in operator and root test envs | tokenizer-only assertions |
| `mix fablebook.manifest` | Recorded-output regeneration | ✓ | `hosts/operator/storybook/mix/tasks/fablebook.manifest.ex` | — |
| `bin/build_chrome_assets` | Shipped CSS rebuild | ✓ | `bin/build_chrome_assets` | — |
| A browser for the owner's screenshots | EVID-02 | ✓ (Playwright locally) | — | owner's own browser |

**Missing dependencies with no fallback:** none.

**Missing dependencies with fallback:** none identified.

## Validation Architecture

### Test Framework

| Property | Value |
|----------|-------|
| Framework | ExUnit (root + three host apps); `PhoenixTest.Playwright` 0.19.0 for the browser legs |
| Config file | root `test/test_helper.exs`; `hosts/operator/test/test_helper.exs` (excludes `:browser` unless `FABLEBOOK_E2E=1`); `hosts/operator/config/test.exs` |
| Quick run command | `cd hosts/operator && MIX_ENV=test mix test test/journey_catalog_test.exs test/journey_action_test.exs` |
| Full suite command | `bin/pre_push && bin/verify_operator_host && bin/verify_vanilla_host && bin/verify_e2e` |

### Phase Requirements → Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| RECOVERY-01 | Canon entry loads with kind `journey`, id `dispatcher-recovery`, `job: job-dispatcher`, a provenance list naming `persona-driver`, five story-qualified steps | unit | `cd hosts/operator && MIX_ENV=test mix test test/canon_test.exs` | ✅ existing file, assertion changes |
| RECOVERY-01 | A missing Scenario fails the build with a typed error naming journey, step and reference; zero steps fails | unit | `mix test test/fablebook/catalog_test.exs test/fablebook/canon/catalog_integration_test.exs` | ❌ new cases (Wave 0) |
| RECOVERY-02 | Five steps render, zero `.journey-step-gap`, five Scenario links, step index in canon order | integration | `cd hosts/operator && MIX_ENV=test mix test test/journey_catalog_test.exs` | ❌ new file |
| RECOVERY-02 | Each action exists as an interactive element with that accessible name; the terminal step has no action and shows `End of journey.` | integration | same file (action check may be its own file) | ❌ new file |
| RECOVERY-02 | A bogus action label does not match (negative control) | unit | same file | ❌ new file |
| RECOVERY-03 | Sidebar renders the Journeys group before `>Screens</h2>`; hidden for a canon-less Book | integration | `cd hosts/operator && mix test test/catalog_ui_test.exs`; root `test/fablebook/book_live_cardinality_test.exs` | ✅ existing, assertions change |
| RECOVERY-03 | Listing card (title, job, `5 steps`, status, description) links to the detail route | integration | `test/journey_catalog_test.exs` | ❌ new file |
| RECOVERY-03 | No `journey_previews` in the library session, the operator session or the vanilla plug | unit + source scan | root `mix test`; `grep -r journey_previews lib hosts` | ✅ existing files change |
| RECOVERY-03 | The Story route renders "Available states" and no step ids | integration | `test/journey_catalog_test.exs` (moved assertions) | ✅ moved file |
| EVID-01 | Listing, detail, five frames, driver geometry, 320 px no-overflow, fonts ready, zero errors | browser | `bin/verify_e2e` | ✅ existing file, tests added |
| EVID-01 | Hosted exact-head receipt | CI | PR run of `ci.yml` → `e2e` | ✅ existing job |
| EVID-02 | Owner review record, screenshots, canon-caught-issues table, `not-run` ledger | manual (owner) | — | ❌ `31-UAT.md` / review record (Wave 0) |

### Sampling Rate

- **Per task commit:** the narrowest affected host test file plus `mix format --check-formatted`.
- **Per wave merge:** `bin/pre_push`, then `bin/verify_operator_host` and `bin/verify_vanilla_host`.
- **Phase gate:** `bin/verify_e2e` locally, then one hosted exact-head `e2e` run; full root suite green.

### Wave 0 Gaps

- [ ] `hosts/operator/test/journey_catalog_test.exs` — canon listing, detail, steps, sidebar group, Story-route regression (covers RECOVERY-02, RECOVERY-03).
- [ ] `hosts/operator/test/journey_action_test.exs` (or a block in the file above) — action-to-screen with a negative control (RECOVERY-02).
- [ ] Root resolver cases in `test/fablebook/catalog_test.exs` — missing Scenario, zero steps, missing job/persona (RECOVERY-01).
- [ ] `test/fixtures/canon` fixture Story (or a removed fixture journey) so the canon integration test still builds (RECOVERY-01).
- [ ] `bin/verify_operator_host` file list gains the new test files (Pitfall 6).
- [ ] `31-UAT.md` / review record with the owner-only items (EVID-02).

## Security Domain

`security_enforcement` is enabled (absent from config means enabled).

### Applicable ASVS Categories

| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2 Authentication | no | The catalog is a dev-only mount behind the host's `dev_routes`; no auth surface changes. |
| V3 Session Management | yes (narrow) | Removing `journey_previews` *reduces* session-derived page data; the session keeps only `book`, `asset_base` and the nonce. [VERIFIED: lib/fablebook/router.ex:112-121] |
| V4 Access Control | no | No new route permission; the new route sits inside the existing dev-only `live_session`. |
| V5 Input Validation | yes | Journey frontmatter is untrusted file input: closed kind/status sets, nonempty strings, depth/size caps, and a fail-closed resolver. [VERIFIED: lib/fablebook/canon/frontmatter.ex:6-11,322-345] |
| V6 Cryptography | no | No new crypto; the existing canvas token and digest paths are untouched. |

### Known Threat Patterns for this stack

| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| Path traversal via a canon path | Tampering | `Canon.resolve_root/2` rejects absolute, `..`, NUL, leading `~` and symlinked components. [VERIFIED: lib/fablebook/canon.ex:101-152] |
| Atom creation from input | Tampering / DoS | Journey ids and step references stay strings; never `String.to_atom/1` (ADR 0004). |
| Unescaped canon text in HEEx | Tampering | All journey copy renders through HEEx interpolation (auto-escaped); no `Phoenix.HTML.raw` on canon text. |
| Inline style / CSP bypass | Tampering | No `style=` and no `<style>`; `StyleAttrTest` scans `lib/**/*.{ex,heex}`. [VERIFIED: test/contract/style_attr_test.exs:4-10] |
| Signal color leaking into chrome | Information disclosure (brand rule) | `canon_source_test` forbids `#F0501E`/`#FF6A3D` in host surfaces; the Journey chrome must contain neither. [VERIFIED: test/contract/canon_source_test.exs:40-49] |
| Cross-frame access | Spoofing | The frames are same-origin through the host pipeline with the host CSP; the browser proof reads them legitimately and adds no `bypass_csp`. |

## Sources

### Primary (HIGH confidence — read in this checkout)

- `lib/fablebook/canon/entry.ex`, `lib/fablebook/canon/frontmatter.ex`, `lib/fablebook/canon.ex` — kinds, parsing subset, load pipeline
- `lib/fablebook/catalog.ex` — build pipeline, `build_coverage/2`, `:broken_citation` construction
- `lib/fablebook/book_live.ex` — mount session, sidebar, overview, listing, journey view, `journey_steps/1`, route helpers, canonical queries
- `lib/fablebook/catalog_components.ex` — `@tiers`, `tier_groups/1`, `section_groups/1`
- `lib/fablebook/render.ex`, `lib/fablebook/html/tokenizer.ex`, `lib/fablebook/error.ex`, `lib/fablebook/router.ex`, `lib/fablebook/story.ex`
- `hosts/operator/storybook/operator_book.ex`, `hosts/operator/lib/operator_host.ex`, `hosts/operator/design/product/journeys/dispatcher-recovery.md`
- `hosts/operator/test/{catalog_ui_test,operator_host_test,catalog_reload_test,canon_test,canon_copy_test,controls_url_test,controls_security_test,operator_browser_test,bundle_test}.exs`
- `hosts/operator/test/fixtures/manifest/index.json`, `hosts/operator/storybook/mix/tasks/fablebook.manifest.ex`
- `hosts/vanilla/lib/vanilla_web/{router.ex,plugs/e2e_journey_preview.ex}`, `hosts/vanilla/test/vanilla_web/{ui_contract_backstops_browser_test,host_consumption_browser_test}.exs`, `hosts/vanilla/test/support/long_names.ex`
- `test/fablebook/{book_live_cardinality_test,catalog_test}.exs`, `test/fablebook/canon/catalog_integration_test.exs`, `test/support/fablebook/canon_fixtures.ex`, `test/fixtures/canon/**`
- `test/contract/{style_attr_test,canon_source_test,asset_css_content_test,asset_js_content_test,asset_drift_test,ci_scripts_test,ci_shape_test}.exs`
- `bin/verify_e2e`, `bin/verify_operator_host`, `.github/workflows/ci.yml`
- `docs/adr/{0012,0013,0021,0024,0030}`, `GLOSSARY.md`, `.planning/VERIFICATION.md`, `.planning/CI-PERFORMANCE.md`, `.planning/references/OWNER-UX-FEEDBACK.md`, `.planning/intent/sources/2026-12-22-01-rename-the-book-to-logistify.md`
- `.planning/phases/29-.../29-04-SUMMARY.md`, `.planning/phases/30-.../30-03-SUMMARY.md`

### Secondary (MEDIUM confidence)
- `.planning/phases/31-.../31-UI-SPEC.md` and `31-CONTEXT.md` — the contract this research serves; treated as authoritative, not as evidence about the code.

### Tertiary (LOW confidence)
- None. No claim in this document rests on a web search or training memory alone; the assumptions table lists what was read but not rendered.

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — no package changes; versions read from the lockfiles.
- Architecture: HIGH — every seam and every pinned assertion was located by file and line in this checkout.
- Pitfalls: HIGH for the code ripples (grep-verified); MEDIUM for the two design consequences (sidebar childlessness, long-title regression) because they are judgment calls recorded as open questions.
- Validation: HIGH for lanes and commands; the hosted `e2e` duration effect is an estimate (A4).

**Research date:** 2026-12-22
**Valid until:** 2027-01-21 (stable, in-repo surface; re-verify if Phase 31 lands after a Phoenix/LiveView minor bump or a `phoenix_test_playwright` bump)
