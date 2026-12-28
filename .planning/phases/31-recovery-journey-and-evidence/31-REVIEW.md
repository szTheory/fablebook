---
phase: 31-recovery-journey-and-evidence
reviewed: 2026-12-23T01:56:59Z
depth: standard
files_reviewed: 36
files_reviewed_list:
  - assets/css/fablebook.css
  - bin/verify_operator_host
  - hosts/operator/design/product/journeys/dispatcher-recovery.md
  - hosts/operator/lib/operator_host.ex
  - hosts/operator/storybook/driver_app.ex
  - hosts/operator/storybook/operator_book.ex
  - hosts/operator/test/canon_test.exs
  - hosts/operator/test/catalog_reload_test.exs
  - hosts/operator/test/catalog_ui_test.exs
  - hosts/operator/test/controls_security_test.exs
  - hosts/operator/test/controls_url_test.exs
  - hosts/operator/test/fixtures/manifest/index.json
  - hosts/operator/test/journey_action_test.exs
  - hosts/operator/test/journey_catalog_test.exs
  - hosts/operator/test/operator_browser_test.exs
  - hosts/operator/test/operator_host_test.exs
  - hosts/vanilla/lib/vanilla_web/router.ex
  - hosts/vanilla/test/fixtures/long_names_canon/brand/tokens/long-names.tokens.json
  - hosts/vanilla/test/fixtures/long_names_canon/brand/tokens/scheme.json
  - hosts/vanilla/test/fixtures/long_names_canon/product/jobs/job-driver.md
  - hosts/vanilla/test/fixtures/long_names_canon/product/journeys/long-names.md
  - hosts/vanilla/test/fixtures/long_names_canon/product/personas/persona-driver.md
  - hosts/vanilla/test/fixtures/long_names_canon/provenance.json
  - hosts/vanilla/test/support/long_names.ex
  - hosts/vanilla/test/vanilla_web/host_consumption_browser_test.exs
  - hosts/vanilla/test/vanilla_web/long_names_canon_test.exs
  - hosts/vanilla/test/vanilla_web/ui_contract_backstops_browser_test.exs
  - lib/fablebook/book_live.ex
  - lib/fablebook/canon/entry.ex
  - lib/fablebook/catalog.ex
  - priv/static/fablebook.css
  - test/fablebook/book_live_cardinality_test.exs
  - test/fablebook/canon/catalog_integration_test.exs
  - test/fablebook/canon/entry_test.exs
  - test/fablebook/catalog_test.exs
  - test/support/fablebook/canon_fixtures.ex
findings:
  critical: 0
  warning: 2
  info: 3
  total: 5
  necessity: 0
status: issues_found
---

# Phase 31: Code Review Report

**Reviewed:** 2026-12-23T01:56:59Z
**Depth:** standard
**Files Reviewed:** 36
**Status:** issues_found

## Summary

Phase 31 moves the Journey from a session-supplied preview to canon-backed
knowledge: `Fablebook.Catalog` now resolves `kind: journey` entries into
`catalog.journeys` against the built Scenarios, `BookLive` renders a Journeys
listing, a canon Journey detail with step frames, and links the sidebar and
Foundations view to it. The operator canon gains a five-step journey and the
vanilla host gains a long-names canon fixture. The `priv/static/fablebook.css`
mirror matches `assets/css/fablebook.css` byte for byte.

The implementation is coherent and the new resolution is well covered. The
canon resolver validates `title`, `job`, `provenance`, `scenario`, and duplicate
steps, and the new tests exercise the happy path plus the malformed-journey
errors. Two correctness gaps remain in the resolver/renderer boundary: journey
step `description`/`action` values are copied without type validation, and a
declared action on the final step renders a dead anchor. Three lower-severity
consistency and hygiene items are listed below.

Verification performed in this review: `mix compile --warnings-as-errors`
passed; the changed library tests (`catalog_test.exs`,
`canon/catalog_integration_test.exs`, `canon/entry_test.exs`,
`book_live_cardinality_test.exs`) passed (68 tests); the two new operator
journey tests (`journey_action_test.exs`, `journey_catalog_test.exs`) passed
(8 tests). The browser/e2e legs and the full host suites were not run in this
review.

## Warnings

### WR-01: Journey step `description` and `action` are not type-validated before rendering

**File:** `lib/fablebook/catalog.ex:1332-1340`; `lib/fablebook/book_live.ex:740,763-769`
**Issue:** `resolve_step/5` validates the step title, the scenario reference, and duplicate scenarios, but `step_map/4` copies `description` and `action` with `Map.get/2` and no type check. `BookLive.render/1` then interpolates them directly into HEEx (`<p ...>{step.description}</p>` and `<.link ...>{step.action}</.link>`). The `journey_step` type declares `description: String.t() | nil` and `action: String.t() | nil`, but nothing enforces it. A canon step whose `action` or `description` is a nested mapping passes `Catalog.build/1` and raises `Protocol.UndefinedError` during render, taking down the whole catalog page; an empty string is truthy in Elixir and renders an empty `<p>` or an empty action link. This breaks the project's fail-closed build contract (a malformed canon should be a `:canon_invalid` build error, not a runtime crash).
**Fix:** Validate both fields in `resolve_step/5` and thread the validated values into `step_map/4`:

```elixir
defp step_text(entry, step, number, title, key) do
  case Map.get(step, key) do
    nil ->
      {:ok, nil}

    value when is_binary(value) and value != "" ->
      {:ok, value}

    value ->
      {:error,
       step_error(:canon_invalid, entry, number, title, key, value,
         "Write #{key} as a nonempty string.")}
  end
end
```

### WR-02: A declared action on the final Journey step renders a dead in-page link

**File:** `lib/fablebook/catalog.ex:1226-1263`; `lib/fablebook/book_live.ex:762-769`
**Issue:** `resolve_steps/3` accepts `action` on every step, including the last, but `BookLive.render/1` always renders a non-nil `step.action` as `<a href={"#journey-step-#{step.number + 1}"}>` and only shows "End of journey." when the action is nil. A terminal step that declares an action (valid under the current validation) therefore produces a link to a nonexistent anchor and suppresses the terminal state. `journey_action_test.exs:36-42` pins only the current operator canon, not the code path.
**Fix:** Reject a non-nil action on the last step in `resolve_steps/3` (pass the step count, or check `number == length(steps)`), returning `step_error(:canon_invalid, ...)`; alternatively, render the terminal text whenever `step.number == length(@selected_journey.steps)` regardless of `action`.

## Info

### IN-01: Sidebar Journey order differs from the listing and overview order

**File:** `lib/fablebook/book_live.ex:557` (sidebar) vs `:629` and `:655` (listing/overview)
**Issue:** `Catalog.resolve_journeys/2` sorts by id and the sidebar iterates `@journeys` directly, while the Journeys listing and the overview cards use `sorted_journeys/1` (title, then id). With more than one Journey the same set appears in two different orders. `book_live_cardinality_test.exs:101-120` pins only the listing order.
**Fix:** Use `sorted_journeys(@journeys)` in the sidebar `:for` as well.

### IN-02: The empty-steps Journey UI branch is unreachable

**File:** `lib/fablebook/book_live.ex:727-729`
**Issue:** `Catalog.journey_steps/2` (`lib/fablebook/catalog.ex:1218-1222`) rejects an empty `steps` list with `:canon_invalid`, so no entry in `catalog.journeys` can have `steps == []`. The `@selected_journey.steps == []` paragraph ("This Journey declares no steps.") is dead code.
**Fix:** Remove the branch, or relax the build validation if the UI is intended to support a Journey with no steps.

### IN-03: Formatting drift in the changed vanilla browser test

**File:** `hosts/vanilla/test/vanilla_web/ui_contract_backstops_browser_test.exs:140-142`
**Issue:** `mix format --check-formatted` inside `hosts/vanilla` reports the changed file as unformatted (two long `assert ... <= ...` lines need wrapping). The root CI format gate does not cover `hosts/`, and the host already has pre-existing drift (`canvas_browser_fidelity_test.exs`), so this does not fail a required gate, but it violates the pre-push format check.
**Fix:** Run `mix format` in `hosts/vanilla` (or format this file) before pushing.

---

_Reviewed: 2026-12-23T01:56:59Z_
_Reviewer: Claude (gsd-code-reviewer)_
_Depth: standard_
