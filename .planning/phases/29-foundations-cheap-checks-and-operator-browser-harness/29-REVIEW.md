---
phase: 29-foundations-cheap-checks-and-operator-browser-harness
reviewed: 2026-12-22T03:39:19Z
depth: standard
files_reviewed: 33
files_reviewed_list:
  - assets/css/fablebook.css
  - bin/verify_canon
  - bin/verify_e2e
  - bin/verify_operator_host
  - hosts/operator/config/test.exs
  - hosts/operator/design/brand/glossary/assignment.md
  - hosts/operator/design/brand/glossary/carrier.md
  - hosts/operator/design/brand/glossary/delivered.md
  - hosts/operator/design/brand/glossary/delivery-window.md
  - hosts/operator/design/brand/glossary/failed.md
  - hosts/operator/design/brand/glossary/pallet.md
  - hosts/operator/design/brand/glossary/proof-of-delivery.md
  - hosts/operator/design/brand/glossary/recipient.md
  - hosts/operator/design/brand/glossary/route.md
  - hosts/operator/design/brand/glossary/shipment.md
  - hosts/operator/design/brand/glossary/shipper.md
  - hosts/operator/design/brand/glossary/stop.md
  - hosts/operator/design/product/jobs/job-dispatcher.md
  - hosts/operator/design/product/jobs/job-driver.md
  - hosts/operator/design/product/rules/known-source-differences.md
  - hosts/operator/design/provenance.json
  - hosts/operator/mix.exs
  - hosts/operator/test/canon_conformance_test.exs
  - hosts/operator/test/canon_copy_test.exs
  - hosts/operator/test/canon_test.exs
  - hosts/operator/test/catalog_ui_test.exs
  - hosts/operator/test/operator_browser_test.exs
  - hosts/operator/test/support/e2e_js_logger.ex
  - hosts/operator/test/test_helper.exs
  - lib/fablebook/book_live.ex
  - lib/fablebook/catalog_components/foundations.ex
  - priv/static/fablebook.css
  - test/fablebook/storybook_value_lint_test.exs
findings:
  critical: 0
  warning: 5
  info: 6
  total: 11
  necessity: 1
status: issues_found
---

# Phase 29: Code Review Report

**Reviewed:** 2026-12-22T03:39:19Z
**Depth:** standard
**Files Reviewed:** 33
**Status:** issues_found

## Summary

The change adds a `?view=foundations` catalog view that renders the operator canon (tokens, glossary, personas, jobs, contrast pairs, provenance, known source differences), four new cheap canon checks in `bin/verify_canon`, data-derived copy checks, and an operator-host Playwright browser leg wired into `bin/verify_e2e`. I read all 33 files and traced the new component against the canon loaders (`Fablebook.Canon.Tokens`, `Contrast`, `Scheme`, `Provenance`, `Entry`, `Layers`) and the operator's actual token/scheme/provenance data.

No security issue, crash, data-loss path, PII, absolute home path, or inline style was found. `assets/css/fablebook.css` and `priv/static/fablebook.css` are byte-identical (the `asset_drift_test` contract holds), and the new CSS passes the existing `asset_css_content_test` forbidden-rule and reduced-motion scoping checks. `bin/verify_canon --check-canon` runs green locally (19/19).

The substantive defects are in the Foundations view's fidelity to the canon: the glossary "Avoid" column contradicts the canon's `avoid_exceptions`, the "Canon entries" provenance count is not the canon entry count, and the library component hard-codes Logistify/operator copy that will render for any adopter Book. There is also an edge-case navigation bug on catalog reload. Findings are grouped below; each carries a concrete fix.

## Warnings

### WR-01: Glossary "Avoid" column ignores `avoid_exceptions`, contradicting the canon

**File:** `lib/fablebook/catalog_components/foundations.ex:541-557`
**Issue:** `glossary_rows/1` renders `entry.data["avoid"]` verbatim. The `shipment` term declares `avoid: [order, package, load]` **and** `avoid_exceptions: [load]` (`hosts/operator/design/brand/glossary/shipment.md:7-8`). The canon's own copy check derives retired words as `avoid -- avoid_exceptions` (`hosts/operator/test/canon_copy_test.exs:144`), i.e. `load` is explicitly allowed. The Foundations view still prints `order, package, load` under the "Avoid" heading, telling readers to avoid a word the canon permits. Both `catalog_ui_test.exs:795` and `operator_browser_test.exs:127` assert the wrong output, so the tests lock the defect in.
**Fix:** Subtract exceptions when building the label, and update the two assertions.
```elixir
defp avoid_label(list, exceptions) when is_list(list) do
  case list -- List.wrap(exceptions) do
    [] -> "—"
    words -> Enum.join(words, ", ")
  end
end

defp avoid_label(_value, _exceptions), do: "—"
```
Then `avoid: avoid_label(entry.data["avoid"], entry.data["avoid_exceptions"])`.

### WR-02: "Canon entries" reports the provenance file count (30), not the canon entry count (29)

**File:** `lib/fablebook/catalog_components/foundations.ex:346-347`
**Issue:** The Provenance section prints `length(@provenance["entries"])` under the label "Canon entries". That list has 30 paths, but `Canon.load/1` produces 29 entries: the product `orange-not-status` rule overrides the brand rule of the same `{kind, id}` (`lib/fablebook/canon/layers.ex:60-67`), and `bin/verify_canon --check-canon` confirms `entries: 29 entries`. So the UI overstates the canon by one and labels a provenance fact as an entry count. `catalog_ui_test.exs:808-809` asserts `Canon entries 30`.
**Fix:** Either count the loaded entries (`<dd>{length(@canon.entries)}</dd>`) or relabel the row to "Canon source files" and keep the provenance count. Update the test to match.

### WR-03: Library component hard-codes Logistify/operator copy and curation

**File:** `lib/fablebook/catalog_components/foundations.ex:6-42,101`
**Issue:** `Fablebook.CatalogComponents.Foundations` is a library module (`lib/`) that renders *any* Book's canon, yet it embeds one adopter's content:
- `@specimen_samples` hard-codes "Logistify", "Dispatch board", "One consignment, one id.", "LGX-0417-DE · Today", "STATUS", "LGX-0417-DE". For any other canon the sample falls back to the token path (`typography.display` rendered as the specimen).
- The Signal note "Orange is artwork, never a status." duplicates the canon `orange-not-status` rule body (`hosts/operator/design/brand/rules/orange-not-status.md`), and renders for any Book that happens to have a `color.signal.*` group even when no such rule exists.
- `@color_groups` and `@role_order` are operator-specific curation; `color_groups/1` silently drops every color token outside the five prefixes (`color_groups/1:439-446`), so an adopter's other color namespaces disappear with no notice.

This is the opposite of the library's core value (canon-driven, explainable to adopters) and will ship wrong brand copy to every other host.
**Fix:** Drive specimens, the Signal note, and the group/role curation from the canon or a host-supplied config (e.g. read the `orange-not-status` rule body; accept `specimen_samples`/`color_groups` as options defaulting to neutral values like the token path or "Aa"). Do not keep Logistify literals in `lib/`.

### WR-04: Catalog reload can leave a stale `book_view_pending_patch` and hijack the next navigation

**File:** `lib/fablebook/book_live.ex:188-215,1247-1260`
**Issue:** `assign_book_selection(%{"view" => "foundations"}, ...)` sets `book_view_pending_patch` when the catalog has no canon, and `resolve_params/3` consumes it with a replace patch. But the `{:fablebook_catalog_reloaded, ...}` handler calls `assign_current_route/3` directly and never consumes the pending patch. If a canon disappears during a reload while the user is on Foundations, the socket renders the overview, the URL still says `view=foundations`, and the stale pending patch makes the *next* unrelated navigation `push_patch(replace: true)` back to the overview. The handler is the only caller of `assign_current_route/3` outside `resolve_params/3`.
**Fix:** After `assign_current_route/3` in the reload handler, handle the pending patch the same way `resolve_params/3` does:
```elixir
socket = assign_current_route(socket, socket.assigns.current_params, socket.assigns.current_uri)

case socket.assigns.book_view_pending_patch do
  nil ->
    {:noreply, assign_canvas_render(socket)}

  pending ->
    {:noreply, socket |> assign(:book_view_pending_patch, nil) |> push_patch(to: pending, replace: true)}
end
```

### WR-05: `storybook_value_lint_test` can pass vacuously

**File:** `test/fablebook/storybook_value_lint_test.exs:15-17`
**Issue:** The guard runs `scan(Path.wildcard("hosts/operator/storybook/*.ex"), @patterns)` and asserts `hits == []`. If the glob matches nothing (directory renamed, cwd differs, files moved), `scan/2` returns `[]` and the test passes without scanning anything. There is no assertion that the file set is non-empty, so the lint can silently stop guarding the "no raw literal" rule.
**Fix:** Assert the scan is non-empty before checking hits:
```elixir
paths = Path.wildcard("hosts/operator/storybook/*.ex")
assert paths != [], "no operator storybook files matched"
assert scan(paths, @patterns) == []
```

## Info

### IN-01: `Foundations.foundations/1` declares an unused `info` attr

**File:** `lib/fablebook/catalog_components/foundations.ex:46`
**Issue:** `attr :info, :map, required: true` is never read in the component, yet `book_live.ex:665` passes `info={@book_info}`. This is a dead required parameter that forces every caller to supply it.
**Fix:** Remove the attr and the `info={@book_info}` argument, or use it (it is not currently needed).

### IN-02: `verify_canon --check-source` exits 0 for a `not-run` result

**File:** `bin/verify_canon:428-460`
**Issue:** When the pinned cache is absent or at a different commit, `check_source/0` prints `not-run: ...` and returns `0`. That is honest in text, but a CI consumer keying on the exit code would read it as success. The mode is not wired into CI today (only `--check-canon` is), so the risk is latent.
**Fix:** If this mode is ever gated in CI, return a distinct non-zero code (or an explicit `not-run` sentinel) so an unrun check cannot be mistaken for a pass.

### IN-03: `difference_rows/1` trusts an unvalidated `differences` shape

**File:** `lib/fablebook/catalog_components/foundations.ex:684-689`
**Issue:** `rule.data["differences"] |> List.wrap() |> Enum.sort_by(& &1["number"])` assumes every row is a map with a numeric `"number"`. The canon verifier validates entry kinds/fields/body but not the `differences` list shape, so a malformed `known-source-differences.md` row (string, or mixed/nil `number`) would raise in `sort_by` and 500 the Foundations page. The current data is valid (24 rows, 1..24).
**Fix:** Validate `differences` rows in `bin/verify_canon` (map with integer `number`, string `source`/`contract`/`why`), or guard the sort (`Enum.filter(&is_map/1)` with a fallback).

### IN-04: `@contrast_order` duplicates the eight pair names from `Contrast.@minimums`

**File:** `lib/fablebook/catalog_components/foundations.ex:24-33`
**Issue:** The eight pair names are already the contract in `lib/fablebook/canon/contrast.ex:8-17` (`@minimums`). The component keeps a second copy, so a future change to the contract would silently drift the display.
**Fix:** Expose the ordered pair list from `Fablebook.Canon.Contrast` and reference it, or add a test asserting the two sets are equal.

### IN-05: `section_reference_check` label/logic mismatch (pre-existing)

**File:** `bin/verify_canon:308-314`
**Issue:** The problem is labelled "Sections referenced by no persona or job" (neither), but the predicate flags a section that is missing *either* a persona *or* a job (`not any persona or not any job`). A section with personas but no jobs would fail with a misleading message. The current canon has both for both sections, so it does not fire. This code predates the Phase 29 diff but lives in a reviewed file.
**Fix:** If the intent is "neither", use `and`; if the intent is "both required", update the label to "Sections not referenced by both a persona and a job".

### IN-06: Impossible-state guard — unreachable token fallbacks in Foundations

**File:** `lib/fablebook/catalog_components/foundations.ex:450-459,488-490,532`
**Category:** necessity
**Issue:** `color_hex/1`'s `#000000` catch-all, `color_hex_at/2`'s `:error` branch, `typography_value/1`'s `%{}` catch-all, and `role_rows/1`'s catch-all cannot occur for a loaded canon: `Fablebook.Canon.Tokens.normalize_color/3` always writes a `hex` (or a resolvable `resolved` color) for every color token (`lib/fablebook/canon/tokens.ex:527-576`), and `Fablebook.Canon.Contrast.check/1` fails the canon load if any `color.contrast-pairs.<pair>.<scheme>.<role>` token is missing (`lib/fablebook/canon/contrast.ex:186-205`). They are cheap defensive fallbacks rather than reachable states. This is a judgment call (Info): keeping them is harmless, but they are not covered behavior.
**Fix:** Either remove the unreachable branches or document the invariant they defend; no defect to fix.
