# Requirements: Fablebook

**Milestone:** v0.13 Fresh-Host Consumer Proof — global Phase 14 (`fresh-host:14`)
**Defined:** 2026-12-05
**Core Value:** Every real state of a Phoenix LiveView UI, from primitive to full screen, visible, verified and explainable to humans and LLMs, built to a quality bar that is never lowered.

The Owner selected this bounded scope in [INT-20261205-02](intent/sources/2026-12-05-02-approve-fresh-host-consumer-proof.md), following the [milestone-start recommendation](research/2026-12-05-next-milestone-recommendation.md). It pulls `hosts/vanilla` ahead of the Canvas slots (OPEN-QUESTIONS Q40, resolved). The delivered v0.12 Phase 13 satisfies its only typed prerequisite, `controls-bundle:13`. v0.12 proved the bundle task on `hosts/operator` and root fixtures only (audit W4); this milestone proves a fresh `phx.new` host and documents the path an adopter follows by hand, because no installer exists. Keep the open guard aggregate, blocked Walking Skeleton and existing safety stops unchanged; this milestone does not claim aggregate closure and grants no release authority.

## v0.13 Requirements

### Fresh host

- [x] **QA-04**: `hosts/vanilla` exists as literal `phx.new --no-ecto --no-mailer` output at the version pinned by ADR 0020, hand-wired with the Fablebook mount, the `compilers` entry with `:fablebook` appended to the generated list (`[:phoenix_live_view] ++ Mix.compilers() ++ [:fablebook]`), `storybook/` in dev and test `elixirc_paths`, one small Book and a small set of Stories (`header` and `icon`) built from simple function components. It depends on Fablebook through `{:fablebook, path: "../.."}`, has its own lockfile and compiles warning-free in development and test, and the production build contains no Fablebook route. This delivers the `hosts/vanilla` half of QA-04 only; the adversarial `hosts/operator` fidelity receipt stays with Canvas fidelity. ([ADR 0020](../docs/adr/0020-host-apps-dogfood.md), [INT-20261028-01](intent/sources/2026-10-28-01-founding-brief.md), [INT-20261205-02](intent/sources/2026-12-05-02-approve-fresh-host-consumer-proof.md))
- [x] **LLM-01**: `bin/smoke_consumer` creates a fresh `phx.new` host, defines a Book and Story, renders its Scenario through the library, and runs `mix fablebook.bundle <book>/<story>/<scenario>`, asserting a non-empty `bundle.json` labelled "no-browser" and a clean exit. The same check runs against `hosts/vanilla`. A failing render or bundle fails the smoke run; a step that cannot run reports `not-run`, never `pass`. This is fresh-host evidence for the existing one-Scenario selector; other selectors stay out. ([ADR 0010](../docs/adr/0010-llm-context-bundle.md), [ADR 0020](../docs/adr/0020-host-apps-dogfood.md), [INT-20261205-02](intent/sources/2026-12-05-02-approve-fresh-host-consumer-proof.md))

### Adopter documentation

- [x] **DOCS-01**: `README.md` and `usage-rules.md` carry an Install and Authoring section covering the hand-wired mount, the `compilers` and `elixirc_paths` entries, the Book module contract, a Story with a Scenario, and `mix fablebook.bundle` with its default destination. Snippets are checked against `hosts/vanilla` so they cannot drift. The "reserves the name" and "unreleased" wording stays until a release is authorized. This is the install and authoring slice of DOCS-01 only; the twelve ExDoc guides, cheatsheets and `llms.txt` stay with Installer and DX. ([ADR 0019](../docs/adr/0019-dx-install-upgrade.md), [INT-20261028-01](intent/sources/2026-10-28-01-founding-brief.md), [INT-20261205-02](intent/sources/2026-12-05-02-approve-fresh-host-consumer-proof.md))

### CI headroom

- [x] **CI-01**: `ci.yml` regains headroom under its 250-line cap without removing a gate, a lane or a job: the repeated operator-host steps in `core` and `floor` become one `bin/` script, the stale "Cast and URLState" mutation step label is corrected, and the `hosts/vanilla` compile check is added without a new job. `test/contract/ci_shape_test.exs` is not edited in the same PR as the workflow change (ADR 0021), still passes unchanged, and the exact-head required checks stay green. ([ADR 0017](../docs/adr/0017-ci-cd-layout.md), [ADR 0021](../docs/adr/0021-delivery-rules.md), [INT-20261028-02](intent/sources/2026-10-28-02-velocity-and-lessons.md))

## Future Requirements

- Igniter and `mix igniter.install` (INST-01, provisional on Q17), the doctor (INST-03), the migrator (INST-04), generators (INST-02) and the twelve ExDoc guides (DOCS-01 remainder) stay with Installer and DX.
- Canvas containment (CANVAS-01, CANVAS-03, CANVAS-04, CANVAS-07, SEC-03), the grid and diagnostics stay with Canvas fidelity; Q8 and Q23 remain open for that milestone.
- Story, tier and tag selectors, a Manifest-driven `llms.txt` and the token-budget allocator stay with LLM context bundles.
- Adopter dogfood in mailglass and accrue_admin stays with Dogfood setup, after those hosts clear the LiveView floor (Q2, Q22).

## Out of Scope

| Feature | Reason |
|---------|--------|
| Igniter, `mix igniter.install`, the doctor, generators and the migrator | The installer has its own owner and Q17 is open; this milestone proves the hand-wired path that an installer would later automate. |
| Canvas containment, a canvas route in `fablebook/2`, the grid and diagnostics | The next candidate milestone; Q8 and Q23 are unanswered, and it is tested against `hosts/vanilla` afterwards. |
| Any browser or Playwright lane, CSP end-to-end checks and real-host fidelity | The browser route is unproven and `ci.yml` has no room for an `e2e` job; reported as `not-run`, never `pass`. |
| A new Hex dependency | ADR 0018 forbids it without an ADR; `hosts/vanilla` is a host app, not a runtime dependency. |
| Adopter dogfood in other repositories | Those hosts run LiveView 1.1.x below the floor, and editing them is not authorized. |
| Package release, tag publication, Hex publish, release PR #21, version bump or deployment | Owner gates; nothing here grants release authority. |
| Closing the guard aggregate or unblocking Walking Skeleton | This milestone owns the four scoped requirements only. |

## Traceability

Each selected requirement maps to exactly one roadmap phase.

| Requirement | Phase | Status |
|-------------|-------|--------|
| QA-04 | Phase 14 | Complete |
| LLM-01 | Phase 14 | Complete |
| DOCS-01 | Phase 14 | Complete |
| CI-01 | Phase 14 | Complete |

**Coverage:** 4 requirements; 4 mapped; 0 unmapped.

---
*Requirements defined: 2026-12-05*
*Last updated: 2026-12-05 after v0.13 requirements definition.*
