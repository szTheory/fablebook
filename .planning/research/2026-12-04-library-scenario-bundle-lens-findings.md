# Library Scenario Bundle: lens findings for Phase 13 discussion

**Date:** 2026-12-04
**Feeds:** `/gsd-discuss-phase 13`, then `/gsd-plan-phase 13`. Upstream evidence only; the roadmap and requirements own scope. See the [recommendation](2026-12-04-next-milestone-recommendation.md).
**Evidence labels:** V = verified in repository files by a read-only lens; I = inference.

## What v0.8 built and what is missing (V)

- The generator is host-private: `hosts/operator/storybook/operator_bundle.ex` (866 lines), `hosts/operator/storybook/mix/tasks/fablebook.bundle.ex`, `hosts/operator/test/bundle_test.exs` (652 lines), goldens `hosts/operator/test/fixtures/bundles/failed_shipment.md` and `.../manifest`. `lib/` has no bundle code, no `redact` and no HTML parsing.
- The task hard-codes `operator/dispatcher_recovery/failed_shipment` and rejects the sibling `bulk_reassignment` Scenario. The generator hard-codes 8 JSON pointers, `records/logistify/...`, a `bin/verify_logistify_source` shell-out, claim validation against shipment/driver/event fields and the `brand_sources.lock.json` pin.
- The render path is operator-specific: `Render.render(scenario_map, %{}, :bundle)` takes an operator clause and `Render.operator_contract/0`. The generic subject path from v0.10 (`Render.fragment/prepare/render_prepared`, modes `:attrs_slots` and `:heex`) is unused by the bundle. The `:bundle` render purpose may still be operator-coupled (I).
- Reusable as-is: path containment (`lexical_path_safe?`, lstat chain, staged write, identical-rerun no-op, `:path_rejected`), markdown helpers `longest_backtick_run` and `table_cell`, runtime-attribute stripping (`id`, `data-phx-*`, csrf/session). Containment root today is `_build/operator_host/bundles`, stricter than the "project root" requirement; re-parameterize rather than rewrite.
- Weakest link: a 10-tag, 4-attribute allowlist on `Regex.split(~r/(<[^>]*>)/)`, which mishandles `>` inside attribute values. Redaction regexes (absolute paths, `secret=`, `*_TOKEN=`) apply only to authored text fields, not the whole output.

## Hazards and cheap early checks

| Hazard | Cheap check |
|---|---|
| Redaction false negatives in attributes, text nodes, citation claims, Contract text, error details, `user:pass@` URLs, Bearer/JWT/AWS-shaped strings, Windows paths, `file://` | StreamData property: embed a synthetic secret at a random position, assert absence from both files; mutation check that removing a rule fails the suite |
| Markdown structure injection (fences, pipes in table cells, hostile titles) | Property over the existing helpers |
| Path traversal and symlinks (`..`, absolute, NUL, symlinked parent, existing file or symlink at destination, lstat-to-write race) | Table of cases in a tmp dir with `File.ln_s`; staged write plus rename already exists |
| Non-determinism (map order, timestamps, absolute paths) | Permutation property plus rerun-bytes assertion; canonical encoder (STACK F7) |
| Selector as atom vector (ADR 0004) | Resolve only against catalog string ids; keep the existing `existing_atom?` assertion |
| Hostile Scenario raising or hanging at render | Typed `:render_failed` or `:render_timeout`, no partial output |
| Refactor disturbs v0.8 Canvas/bundle parity | Parity test on the existing golden first; ADR 0021: never edit the v0.8 golden or contract tests in the same PR as the implementation they guard |
| Moving the task into `lib/` adds a public module and a prod-reachable Mix task | Q24(b) counts `Mix.Tasks.*` toward the 25-module cap; re-run SEC-02 production-exclusion proofs (ADRs 0006, 0027) |
| Generalizing citations beyond one JSON record file | Emit only the Scenario's declared `citations:` metadata; keep the Logistify pin as an optional layer so the operator golden still reproduces |
| Schema creep | Freeze only fields v0.8 already emits; do not commit to the `context/` layout |
| Duplicating a second HTML parser | Q20 tokenizer replaces v0.8's regex splitter rather than coexisting |

## Dependency and decision notes

- No new Hex dependency is needed; `JSON`/`:crypto` are already used. Q20 is answered yes in [INT-20261204-09](../intent/sources/2026-12-04-09-approve-library-scenario-bundle.md); ADR 0018's vendored list needs the amendment. Original code needs no licence note.
- Roadmap text conflict, corrected here: slot 6 said SEC-04 "already complete" while requirements said Pending. SEC-04 is Pending until Phase 13 verifies it.
- Do not cite SEC-01 as covering bundles. Controls overrides and Draft text stay out of bundle input.

## Prior art (primary sources)

- [Storybook MCP](https://storybook.js.org/docs/ai/mcp/overview) is in preview and React-only; it serves live in-memory docs and documents no redaction or output controls. [llms.txt](https://llmstxt.org/) is a context-window index format with no security guidance. ADR 0009 and ADR 0010 deliberately choose a deterministic file bundle over MCP, so redaction and containment are Fablebook's own design burden.

## Inherited facts the plan should respect

- `ci.yml` is 246 of 250 lines (ADR 0017): add no job; fit new tests into existing lanes.
- Floor is the CI critical path (about 9 to 13 minutes, above the 420/600 s objectives, non-blocking per VERIFICATION.md). Dialyzer rose from about 30 s to about 2m50s in Phase 12, cause unverified; check before adding modules.
- Do not use `[ci skip]` on ship commits; Phase 12's PR merge started no main CI.
- Local tags `v0.10` and `v0.11` are unpushed and stay so without owner authorization.
- Estimated plan outline (directional; plan-phase owns the breakdown): tokenizer and ADR amendment; whole-bundle redaction, hook and containment lift; generic builder over the render seam; host-agnostic task, second golden, parity and production-exclusion proof. Plan 1 could be a small separate phase if the owner wants Q20 closed first.
