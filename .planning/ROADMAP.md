# Roadmap: Fablebook

## Milestones

- 🚧 **v0.12 Library Scenario Bundle** — Phase 13 active. [Requirements](REQUIREMENTS.md) · [milestone-start recommendation](research/2026-12-04-next-milestone-recommendation.md) · [selection intent](intent/sources/2026-12-04-09-approve-library-scenario-bundle.md)
- ✅ **v0.11 Controls and URL State** — Phase 12 delivered and archived. [Closeout](milestones/v0.11-CLOSEOUT.md) · [audit](milestones/v0.11-MILESTONE-AUDIT.md) · [requirements](milestones/v0.11-REQUIREMENTS.md) · [roadmap archive](milestones/v0.11-ROADMAP.md)
- ✅ **v0.10 Render Seam, Rules and Generated Tests** — Phase 11 delivered and archived. [Closeout](milestones/v0.10-CLOSEOUT.md) · [audit](milestones/v0.10-MILESTONE-AUDIT.md)
- ✅ **v0.9 Story Model and Catalog** — Phase 10 delivered and archived. [Closeout](milestones/v0.9-CLOSEOUT.md) · [audit](milestones/v0.9-MILESTONE-AUDIT.md)
- ✅ **v0.8 Fixed Logistify Scenario Bundle** — Phase 9 delivered and archived. [Closeout](milestones/v0.8-CLOSEOUT.md) · [audit](milestones/v0.8-MILESTONE-AUDIT.md)
- ✅ **v0.7 First Inspectable Book** — Phase 8 delivered and archived. [Archive](milestones/v0.7-ROADMAP.md) · [closeout](milestones/v0.7-CLOSEOUT.md)
- ✅ **v0.6 Guard Scope Reconciliation** — Phase 7 delivered and archived. [Archive](milestones/v0.6-ROADMAP.md) · [closeout](milestones/v0.6-CLOSEOUT.md)
- ✅ **v0.5 Bounded EX-177 Provenance Follow-through** — Phase 6 delivered and archived. [Archive](milestones/v0.5-ROADMAP.md) · [closeout](milestones/v0.5-CLOSEOUT.md)
- ✅ **v0.4 Guard Aggregate Reconciliation** — Phases 3–5 delivered and archived. [Archive](milestones/v0.4-ROADMAP.md) · [closeout](milestones/v0.4-CLOSEOUT.md)
- ✅ **v0.3 Bounded ASN.1 RTT Guard Evidence** — Phase 2 delivered and archived. [Archive](milestones/v0.3-ROADMAP.md) · [closeout](milestones/v0.3-CLOSEOUT.md)
- ✅ **v0.2 Guard coverage recovery** — Phase 1 delivered and archived. [Archive](milestones/v0.2-ROADMAP.md) · [closeout](milestones/v0.2-CLOSEOUT.md)
- ⚠️ **v0.1 Legacy planning cycle** — superseded and incomplete; not a whole-product ship claim. [Historical archive](milestones/v0.1-ROADMAP.md)

## Current Direction

## v0.12 — Library Scenario Bundle

**Milestone key:** controls-bundle

The Owner selected v0.12 Library Scenario Bundle on 2026-12-04 in [INT-20261204-09](intent/sources/2026-12-04-09-approve-library-scenario-bundle.md), after the [milestone-start recommendation](research/2026-12-04-next-milestone-recommendation.md). It is one bounded phase, global Phase 13: the Thin Bundle slot (legacy `controls-bundle:2`, now `controls-bundle:13`) reshaped to its real delta over v0.8. The v0.8 bundle is host-private and fixed to one operator Scenario; this milestone promotes it into the library so any compiled Scenario selected by id yields a redacted, deterministic, "no-browser" context bundle, without weakening any v0.8 guarantee.

Both typed prerequisites are delivered: `story-model:11` (v0.10 Phase 11) and `controls-bundle:12` (v0.11 Phase 12). Wider product work stays directional in the [rolling product roadmap](references/PRODUCT-ROADMAP.md).

Inherited stops are unchanged: the guard aggregate stays open, Walking Skeleton stays blocked, R9 stays denied and unconsumed, SEC-01 is not claimed for bundles, the local `act` no-retry stop stays in force, and no release, tag publication or deployment is authorized.

## Phases

- [x] **Phase 13: Library Scenario Bundle** - Any host app that mounts Fablebook can run one command to get a redacted, deterministic, "no-browser" context bundle for one compiled Scenario selected by id. (completed 2026-12-05)

## Phase Details

### Phase 13: Library Scenario Bundle

Legacy Phase 6 (Thin bundle slice), activated as `controls-bundle:13` for v0.12 after the delivered `story-model:11` and `controls-bundle:12` prerequisites. Q20 is answered yes within this phase.

**Goal**: Any host app that mounts Fablebook can run one command to get a redacted, deterministic, "no-browser" context bundle for one compiled Scenario selected by id.
**Mode:** mvp
**Depends on**: Phase 11, Phase 12
**Requirements**: LLM-01, LLM-02, LLM-04, SEC-04
**Success Criteria** (what must be TRUE):
  1. In a host app that mounts Fablebook, `mix fablebook.bundle <book>/<story>/<scenario>` resolves one compiled Scenario by its string catalog id and writes `BUNDLE.md` and `bundle.json` (schema `fablebook.bundle/1`) containing the situation, a generic Contract, sanitized markup and citations as data; an unknown, ambiguous or non-Scenario selector returns a typed error and writes nothing.
  2. Two runs on unchanged input produce byte-identical files, and two committed goldens reproduce: the existing operator "A failed shipment" golden, whose v0.8 fields are unchanged, and a second Scenario golden (`bulk_reassignment`).
  3. The bundle labels itself "no-browser" and reports browser-only evidence as `not-run`. Rendered markup is parsed by the vendored `Fablebook.HTML.Tokenizer`, which agrees with the test-only `lazy_html` oracle across generated markup, including `>` inside attribute values. Q20 is answered and ADR 0018's vendored list is amended, with no new package in the prod closure.
  4. Synthetic paths, env values, hosts, secret-shaped strings and session/CSRF tokens embedded at random positions in text nodes, attributes, citations, Contract text and error details never appear in either output file. A `redact:` hook adds custom redaction, and mutation-proven tests fail when any redaction rule is removed.
  5. An `--out` outside the project root, a symlink escape or a non-identical existing destination is refused with `:path_rejected` and leaves no partial output; mutation-proven tests fail when a containment check is removed; the command and its Books are absent from a production build.
**Plans**: 5/5 plans complete

Plans:
- [x] 13-01-PLAN.md — PR-A definition: ADR 0030, ADR 0018 amendment, test-only `lazy_html` oracle with its lock and boundary guards, v0.8 sibling-rejection deletion, prod-absence refutation
- [x] 13-02-PLAN.md — PR-B: vendored `Fablebook.HTML.Tokenizer`, `Bundle.Markup` policy, `Bundle.Entities`, oracle property and golden-markup parity
- [x] 13-03-PLAN.md — PR-B: `Bundle.Redact` (Layer A rules, hook, Layer B verify), `Bundle.Bounded`, `Bundle.Publish` containment, mutant-recording tests
- [x] 13-04-PLAN.md — PR-C: generic builder, Contract, Markdown and JSON, selector, `Fablebook.Bundle` behaviour, Book `bundle:` option
- [x] 13-05-PLAN.md — PR-C: `mix fablebook.bundle` task, operator host layering, second golden, CI list edits, mutation floors

Directional plan outline from the [recommendation](research/2026-12-04-next-milestone-recommendation.md#bounded-scope); plan-phase owns the final breakdown:

1. Answer Q20 yes, amend the ADR 0018 vendored list, and add the vendored `Fablebook.HTML.Tokenizer` with a `lazy_html` test-only oracle property.
2. Lift redaction and output containment from the operator host into `lib/`: whole-bundle redaction, the `redact:` hook, `:path_rejected` containment and hostile-input properties.
3. A generic Scenario bundle builder over the v0.10 render seam, with a generic Contract and a scenario-id selector.
4. A host-agnostic `mix fablebook.bundle` task, the second golden, operator golden parity and a production-exclusion proof.

**Delivery rule (ADR 0021):** the existing v0.8 bundle contract and golden tests (`hosts/operator/test/bundle_test.exs`, `hosts/operator/test/fixtures/bundles/failed_shipment.md`) are never edited in the same PR as the implementation they guard. Any change to them ships separately, ahead of or after the implementation PR.

**Out of scope:** story, section, tier, tag and all selectors; Copy for LLM and Download context; `--browser` capture; the token-budget allocator and focus modes; `context/` and `scenarios/<id>/` layouts and zip download; JSON Schema validation; Controls overrides or Draft text in a bundle; a new Hex dependency; applied canon and adopter dogfood; closing the guard aggregate or unblocking Walking Skeleton; persistence outside the validated `--out` root, publication, package release, tag publication and deployment.

| Requirement | Phase | Status |
|-------------|-------|--------|
| LLM-01 | Phase 13 | Pending |
| LLM-02 | Phase 13 | Pending |
| LLM-04 | Phase 13 | Pending |
| SEC-04 | Phase 13 | Pending |

**Coverage:** 4/4 selected requirements mapped; none unmapped.

## Progress

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 13. Library Scenario Bundle | 5/5 | Complete    | 2026-12-05 |
