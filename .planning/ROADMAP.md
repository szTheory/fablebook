# Roadmap: Fablebook

## Milestones

- 🚧 **v0.13 Fresh-Host Consumer Proof** — Phase 14 active. [Requirements](REQUIREMENTS.md) · [milestone-start recommendation](research/2026-12-05-next-milestone-recommendation.md) · [selection intent](intent/sources/2026-12-05-02-approve-fresh-host-consumer-proof.md)
- ✅ **v0.12 Library Scenario Bundle** — Phase 13 delivered and archived. [Closeout](milestones/v0.12-CLOSEOUT.md) · [audit](milestones/v0.12-MILESTONE-AUDIT.md) · [requirements](milestones/v0.12-REQUIREMENTS.md) · [roadmap archive](milestones/v0.12-ROADMAP.md)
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

## v0.13 — Fresh-Host Consumer Proof

**Milestone key:** fresh-host

The Owner selected v0.13 Fresh-Host Consumer Proof on 2026-12-05 in [INT-20261205-02](intent/sources/2026-12-05-02-approve-fresh-host-consumer-proof.md), after the [milestone-start recommendation](research/2026-12-05-next-milestone-recommendation.md). It is one bounded phase, global Phase 14. v0.12 proved the bundle task only on `hosts/operator` and root fixtures (audit W4); nothing yet shows that a Phoenix developer can install Fablebook by hand into a fresh `phx.new` host, author a Book and Story, render it and bundle it. This milestone supplies that evidence and the documentation for the path, and gives Canvas containment an adopter-shaped target. It pulls `hosts/vanilla` ahead of the Canvas slots (OPEN-QUESTIONS Q40, resolved).

The only typed prerequisite, `controls-bundle:13` (v0.12 Phase 13), is delivered. Wider product work stays directional in the [rolling product roadmap](references/PRODUCT-ROADMAP.md).

Inherited stops are unchanged: the guard aggregate stays open, Walking Skeleton stays blocked, R9 stays denied and unconsumed, SEC-04 stays limited to the one-Scenario bundle, the local `act` no-retry stop stays in force, and no release, tag push, Hex publish, version bump or deployment is authorized.

## Phases

- [x] **Phase 14: Fresh-Host Consumer Proof** - A Phoenix developer can follow the documented hand-wired path in a fresh `phx.new` host to author a Book and Story, render its Scenario and run `mix fablebook.bundle`, and CI proves it without a browser lane. (completed 2026-12-05)

## Phase Details

### Phase 14: Fresh-Host Consumer Proof

Activated as `fresh-host:14`, ahead of the `canvas-fidelity` slots, by INT-20261205-02.

**Goal**: A Phoenix developer can follow the documented hand-wired path in a fresh `phx.new` host to author a Book and Story, render its Scenario and run `mix fablebook.bundle`, and CI proves it without a browser lane.
**Mode:** mvp
**Depends on**: Phase 13
**Requirements**: QA-04, LLM-01, DOCS-01, CI-01
**Success Criteria** (what must be TRUE):
  1. `hosts/vanilla` is literal `phx.new --no-ecto --no-mailer` output with the hand-wired mount, `compilers` entry and `storybook/` compile path, one small Book and a small set of Stories (a `header` Story and an `icon` Story, after research showed the generated `button` cannot be bundled, Q41); it compiles warning-free in development and test with its own lockfile, and its production build contains no Fablebook route.
  2. `bin/smoke_consumer` creates a fresh `phx.new` host, defines a Book and Story, renders the Scenario and runs `mix fablebook.bundle`, asserting a non-empty `bundle.json` labelled "no-browser"; the same check passes against `hosts/vanilla`, and a step that cannot run reports `not-run`, never `pass`.
  3. `README.md` and `usage-rules.md` document the install and authoring path, and a check fails if their snippets drift from `hosts/vanilla`; the "unreleased" wording is unchanged.
  4. `ci.yml` stays at or below 250 lines with more headroom than today, with every gate, lane and job still present; the operator-host steps are shared through one `bin/` script, the mutation step label is correct, and `test/contract/ci_shape_test.exs` passes unedited.
  5. No dependency, workflow, browser lane, release, tag push or Hex publish was added; the exact-head required hosted checks are green on every merged PR.

**Plans**: 4/4 plans complete

Plans:
- [x] 14-01-PLAN.md — Tracer and `hosts/vanilla` (generated host, hand wiring, Book, two Stories, lockfile, `bin/verify_vanilla_host`); PR A
- [x] 14-02-PLAN.md — Rendering, bundling `bin/smoke_consumer` against a fresh host and `hosts/vanilla`; PR A
- [x] 14-03-PLAN.md — Install and Authoring docs, drift test and the hosted nightly receipt; PR A
- [x] 14-04-PLAN.md — `bin/verify_operator_host`, `ci.yml` headroom, vanilla step and mutation label; PR B (`.github/**`, ships alone)

Directional plan outline from the [recommendation](research/2026-12-05-next-milestone-recommendation.md#bounded-scope); plan-phase owns the final breakdown:

1. `hosts/vanilla` with its Book, Story, lockfile and compile check.
2. A rendering, bundling `bin/smoke_consumer`, kept out of the PR lane.
3. The Install and Authoring documentation and its drift check.
4. `ci.yml` headroom and the vanilla compile step, in a PR separate from any contract-test change.

**Delivery rule (ADR 0021):** no `test/contract/**` file changes in a PR that also changes `lib/**` or `.github/**`. The CI headroom PR changes `.github/**` and `bin/`; any contract-test adjustment ships separately.

**Out of scope:** Igniter and `mix igniter.install`, the doctor, generators and the migrator; Canvas containment and the canvas route; any browser or Playwright lane; real-host fidelity and CSP end-to-end checks; selectors beyond one Scenario; a new Hex dependency; adopter dogfood in other repositories; release PR #21, tag publication, Hex publish, version bump and deployment; closing the guard aggregate or unblocking Walking Skeleton.

| Requirement | Phase | Status |
|-------------|-------|--------|
| QA-04 | Phase 14 | Pending |
| LLM-01 | Phase 14 | Pending |
| DOCS-01 | Phase 14 | Pending |
| CI-01 | Phase 14 | Pending |

**Coverage:** 4/4 selected requirements mapped; none unmapped.

## Progress

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 14. Fresh-Host Consumer Proof | 4/4 | Complete    | 2026-12-05 |
