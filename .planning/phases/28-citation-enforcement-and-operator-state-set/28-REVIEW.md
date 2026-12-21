---
phase: 28-citation-enforcement-and-operator-state-set
reviewed: 2026-12-21T14:49:35Z
depth: standard
files_reviewed: 34
files_reviewed_list:
  - .github/workflows/ci.yml
  - bin/pre_push
  - bin/verify_canon
  - bin/verify_operator_host_prod
  - hosts/operator/design/product/jobs/job-dispatcher.md
  - hosts/operator/design/product/jobs/job-driver.md
  - hosts/operator/design/product/personas/persona-dispatcher.md
  - hosts/operator/design/product/personas/persona-driver.md
  - hosts/operator/design/product/sections/driver-app.md
  - hosts/operator/design/provenance.json
  - hosts/operator/priv/static/assets/app.css
  - hosts/operator/storybook/dispatch_board.ex
  - hosts/operator/storybook/operator_book.ex
  - hosts/operator/storybook/phase12_controls_demo.ex
  - hosts/operator/test/canon_test.exs
  - hosts/operator/test/catalog_reload_test.exs
  - hosts/operator/test/catalog_ui_test.exs
  - hosts/operator/test/dispatch_board_test.exs
  - hosts/operator/test/fixtures/bundles/bulk_reassignment.json
  - hosts/operator/test/fixtures/bundles/bulk_reassignment.md
  - hosts/operator/test/fixtures/manifest/components.json
  - hosts/operator/test/fixtures/manifest/index.json
  - lib/fablebook/canon.ex
  - lib/fablebook/canon/entry.ex
  - lib/fablebook/catalog.ex
  - lib/fablebook/catalog_components.ex
  - lib/fablebook/story.ex
  - test/fablebook/canon/catalog_integration_test.exs
  - test/fablebook/canon/entry_test.exs
  - test/fablebook/catalog_citations_test.exs
  - test/fablebook/catalog_coverage_test.exs
  - test/fablebook/catalog_test.exs
  - test/fablebook/story_test.exs
  - test/support/fablebook/catalog_citation_fixtures.ex
findings:
  critical: 0
  warning: 3
  info: 3
  total: 6
  necessity: 1
status: issues_found
---

# Phase 28: Code Review Report

**Reviewed:** 2026-12-21T14:49:35Z
**Depth:** standard
**Files Reviewed:** 34
**Status:** issues_found

## Summary

Phase 28 adds three distinct pieces: Story `section:`/`state_classes:`/Scenario `waiver:` metadata with section-grouping precedence, catalog-boundary citation enforcement plus a computed `coverage` map, and the nine remaining operator dispatch-board states with their CSS and the `bin/verify_canon` notice/section/provenance checks.

The implementation is careful and well-tested: HEEx escaping is intact (no `raw/1`), no atoms are created from input, `Rules.resolve_citations/2` is called with both maps and a `:gap` is mapped to an error (never a pass), the coverage lists are sorted/`MapSet`-backed and order-independent, the recorded outputs carry the `Recorded-Output-Change:` trailer, no contract test was edited in the implementation set, and no PII or absolute home paths were introduced. The `gaps = (applicable -- covered) -- waived` grouping and the pairwise identity-stripped render hash are correct.

I found no Critical defect. The three Warnings concern (1) a citation-enforcement gap that is weaker than the code's own error contract, (2) a canon-less Book reporting empty orphan/uncovered lists instead of the decided `:not_run`, and (3) `bin/verify_canon` preferring a possibly-stale `_build/dev` over the freshly compiled `_build/test` in the pre-push lane. Three Info items cover a redundant duplicate-title check, a dead status branch, and a latent duplicate-id semantics change in the merged canon validation.

Note: the `test/contract/canon_verify_wiring_test.exs` guard lives on its own test-only branch (PR #187) and is therefore not in this scope; `ci_shape_test.exs`/`ci_scripts_test.exs` are untouched, as required by ADR 0021.

## Warnings

### WR-01: Missing-citation check requires zero persona/job citations, but the error says "must cite a persona and a job"

**File:** `lib/fablebook/catalog.ex:1047-1063` (dispatch), `lib/fablebook/catalog.ex:1094-1105` (error)
**Issue:** `scenario_citation_findings/4` only produces a `:missing_citation` finding when the filtered persona/job citation list is empty (`case citations do [] -> missing_or_exempt(...)`). A `:screen` or `:area` Scenario that cites only a persona **or** only a job is resolved as a normal pass and never triggers the missing-citation finding. Yet `missing_citation_error/2` says *"An Area or Screen Scenario must cite a persona and a job"* and its `fix` says *"Cite the persona and job this Scenario serves"*. The plan's truth ("no persona **or** job citation fails") and the operator rule ("Every operator Screen Scenario cites the dispatcher persona **and** job") both read as "both required", but the library gate accepts one. A product Screen Scenario that ships with only `job: "job-dispatcher"` passes `Catalog.build` silently. The `NoPersonaBook` fixture cites only a job but its canon has no persona, so it only exercises the `:warning` path; nothing tests "cites one of two under a persona-bearing canon".
**Fix:** Either enforce both kinds, or reword the message to match "at least one":
```elixir
# Enforce both (aligns with the error text and the operator rule)
defp scenario_citation_findings(story, %{tier: tier} = scenario, personas, jobs)
     when tier in [:area, :screen] do
  present = scenario.citations |> Enum.filter(&(&1.kind in [:persona, :job]))
  resolved = if present == [], do: [], else: resolve(present, personas, jobs)
  missing = for kind <- [:persona, :job], not Enum.any?(present, &(&1.kind == kind)) do
    missing_citation_finding(story, scenario, kind, personas)
  end
  resolved ++ missing
end
```
If the intended rule really is "at least one", change the message to "must cite a persona or a job" and add a test for the one-of-two case so the contract is pinned.

### WR-02: A canon-less Book reports `orphan_personas: []` / `uncovered_jobs: []`, which reads as "checked, none" rather than `:not_run`

**File:** `lib/fablebook/catalog.ex:983-1002`, `lib/fablebook/catalog.ex:1177`
**Issue:** The decided behavior is `:not_run for citation, orphan and uncovered checks` when a Book has no canon (28-CONTEXT "Decided autonomously"). The implementation only marks `citations.status: :not_run`; `orphan_personas` and `uncovered_jobs` fall out of `uncovered_ids(%{}, …)` as `[]`. An empty list is indistinguishable from "checked and found no orphans", so a consumer cannot tell "not run" from "clean", which is exactly the honesty distinction the project enforces elsewhere (`not-run` never `pass`, ADR 0010). The `CanonlessBook` test asserts `citations.status` and `findings` but never asserts the orphan/uncovered verdict, so the gap is unguarded.
**Fix:** Represent the not-run verdict for the two lists, e.g. return `nil` for `orphan_personas`/`uncovered_jobs` when `canon == nil` (and widen the type to `[String.t()] | :not_run`/`nil`), or add an explicit `status` field. At minimum, add a test asserting the canon-less orphan/uncovered values are the not-run sentinel, not `[]`.

### WR-03: `bin/verify_canon` prefers a stale `_build/dev` over the freshly compiled `_build/test`; `bin/pre_push` compiles test only

**File:** `bin/verify_canon:5-11`, `bin/pre_push:6,12`
**Issue:** `bin/verify_canon` collects `_build/dev` and `_build/test` and then `Enum.reverse(paths) |> Enum.each(&Code.prepend_path/1)`, which leaves `_build/dev` first whenever it exists. `bin/pre_push` does `export MIX_ENV=test`, so its `mix compile` refreshes `_build/test` only; a developer with an older `_build/dev` from a prior branch will run `bin/verify_canon --check-canon` (line 12) against stale library beams and print `pass` for checks that did not actually run against the new code. This matters for this phase because `--check-canon` now depends on new library behavior (`Canon.load/1` calling `Entry.validate_set(merged.entries)` at `lib/fablebook/canon.ex:67`) and `--self-test` depends on the new `Entry.validate_set/1` title check. The 28-05 SUMMARY note ("The pre-push hook compiles `MIX_ENV=test`, and CI has no `_build/dev`, so both lanes load a current build") is inaccurate: exporting `MIX_ENV=test` is precisely why `_build/dev` is *not* refreshed. (Current `_build/dev` was verified fresh — `--self-test` prints 6/6 — so this is latent, not a current failure.)
**Fix:** Select the build directory from `System.get_env("MIX_ENV")` (prefer `test` when set), or make `bin/pre_push` compile the env the script will load (`MIX_ENV=dev mix compile`), or have the script refuse to run when `_build/dev` is older than `lib/`/`_build/test`.

## Info

### IN-01: Necessity — `section_reference_check`'s duplicate-title scan is already defended by `Canon.load/1`

**File:** `bin/verify_canon:217-268`, `lib/fablebook/canon.ex:67`
**Category:** necessity
**Issue:** `section_reference_check/1` computes `duplicate_titles(sections)`, but it only runs on `canon.entries` returned by `Canon.load/1`, which now calls `Entry.validate_set(merged.entries)` and rejects any two Sections sharing a title with `:canon_invalid`. When `Canon.load/1` succeeds, `duplicate_titles/1` can never be non-empty, so this branch is unreachable defense against a state the loader already rules out. (It only becomes reachable if `bin/verify_canon` loads a stale beam — see WR-03 — which is not a reason to keep it in the healthy path.)
**Fix:** Drop `duplicate_titles/1` from `section_reference_check/1` and rely on the loader's merged-set validation; keep the sixth self-test case, which already exercises `Entry.validate_set/1` directly.

### IN-02: Dead status branch — `citation_status/2` can never see a `:warning` finding when personas exist

**File:** `lib/fablebook/catalog.ex:1238-1245`
**Issue:** `cond` order is: any `:error` → `:error`; `map_size(personas) == 0` → `:warning`; any `:warning` finding → `:warning`; else `:ok`. The only producer of a `:warning` finding is `missing_citation_finding/3`, guarded by `map_size(personas) == 0`, and `coverage_finding/3` only emits `:pass`/`:error`. So once the second branch is false (personas non-empty) no `:warning` finding can exist, making the third branch unreachable.
**Fix:** Remove the third `Enum.any?(findings, &(&1.status == :warning)) -> :warning` clause, or keep it only if a future finding producer can emit `:warning` under a persona-bearing canon (then add a test that drives it).

### IN-03: Merged `Entry.validate_set/1` applies id-only uniqueness to a `{kind, id}`-keyed merge

**File:** `lib/fablebook/canon.ex:67`, `lib/fablebook/canon/entry.ex:56-71`, `lib/fablebook/canon/layers.ex:62-68`
**Issue:** `Layers.merge/2` keys entries by `{kind, id}`, so a brand `term` and a product `persona` with the same id survive the merge as two entries. `Entry.validate_set/1` checks id uniqueness on `entry.id` only, so calling it on `merged.entries` would now reject that pair as a duplicate id even though the merge intentionally kept both. The current canon has no cross-kind id reuse (only the same-kind `orange-not-status` rule, which the merge dedupes), so this is latent; but it is a stricter behavior than the plan's stated intent ("Call `Entry.validate_set/1` on `merged.entries` … so a brand and product Section with the same title are rejected") and could reject a valid future canon.
**Fix:** Either document that ids are globally unique across kinds (and add a test for the cross-kind case), or validate only Section-title uniqueness on the merged set (e.g., a `validate_titles/1` helper) and leave id uniqueness to the per-layer calls.

---

_Reviewed: 2026-12-21T14:49:35Z_
_Reviewer: Claude (gsd-code-reviewer)_
_Depth: standard_
