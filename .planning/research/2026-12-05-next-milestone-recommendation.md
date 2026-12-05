# Next milestone recommendation after v0.12

**Date:** 2026-12-05
**Status:** Selected by the owner for v0.13 on 2026-12-05 ([INT-20261205-02](../intent/sources/2026-12-05-02-approve-fresh-host-consumer-proof.md)).
**Checkout:** `~/projects/fablebook`, `main` synchronized with `origin/main` at `3ab4148`; milestone work is on `gsd/v0.13-fresh-host-consumer-proof`.

## Recommendation

Activate **Fresh-Host Consumer Proof** as v0.13, global Phase 14. Build `hosts/vanilla` (the literal `phx.new` host of ADR 0020, hand-wired because no installer exists), make `bin/smoke_consumer` define a real Book and Story, render through the library and run `mix fablebook.bundle` with an assertion on `bundle.json`, document the install and authoring path in `README.md` and `usage-rules.md`, and fold the duplicated operator-host steps in `ci.yml` into one `bin/` script. It needs no browser lane, adds no CI job, and releases nothing.

Two independent lenses (adopter path, adversarial) ranked it first. It is the only candidate that turns the claim "host-agnostic library" from a statement about `hosts/operator` into evidence from a fresh host, and it tests the next candidate (Canvas containment) against an adopter-shaped target before that work starts.

## Evidence reconciliation

| Finding | Status | Evidence |
|---|---|---|
| v0.12 is archived; no milestone was active | Changed from the 2026-12-04 "Active" row | [v0.12 closeout](../milestones/v0.12-CLOSEOUT.md) |
| Q38 and Q39 resolved; allowlist widened; rejected tag named | New | [INT-20261205-01](../intent/sources/2026-12-05-01-follow-recommendations-on-bundle-questions.md), PRs #129 and #130 |
| Hex holds only the 0.1.0 name-reserving placeholder; the README says the workbench is unreleased | Still valid | `mix.exs:12`, `README.md:3`, hex.pm package API |
| `bin/smoke_consumer` mounts `SmokeHostWeb.Storybook` but never defines it, renders nothing and prints `igniter install: not-run` | New (audit W4) | `bin/smoke_consumer:77`, v0.12 audit |
| `hosts/` holds only `operator`; ADR 0020 specifies `hosts/vanilla` | Still valid | `hosts/`, ADR 0020 |
| The router macro `fablebook/2` defines only the catalog route; no canvas route, no `canvas_pipeline` option | New | `lib/fablebook/router.ex` |
| Canvas containment is ready after Q8 and Q23 are answered; its first slice can be no-browser in about 3 plans | New | Canvas lens report |
| The bundle task renders without starting the app, so a fresh host with endpoint-dependent components yields `:render_failed` | New | `lib/mix/tasks/fablebook.bundle.ex` moduledoc |
| 0 of the 10 clearance rows (C1 to C10) can be evidenced today; the adopter hosts run LiveView 1.1.34, below the 1.2.9 floor | New (inferred) | `CLEARANCE.md`, 2026-12-04 recommendation |
| `ci.yml` is 246 of 250 lines, enforced by `test/contract/ci_shape_test.exs:298`; the operator-host steps repeat in `core` and `floor` | Still valid | `.github/workflows/ci.yml` |
| Floor lane hosted runs take 10m52s to 13m11s against a 15-minute limit | New | `CI-PERFORMANCE.md` |
| The Muex floors have never run on hosted CI; the first weekly run that includes them is Mon 2026-12-07 | New | `ci.yml`, run history |
| Release PR #21 (0.1.1) is red on `core`, `floor` and `nightly` while quality-regression issue #89 is open | New | PR #21, issue #89 |
| The guard aggregate is open and Walking Skeleton is blocked | Still valid | [planning gates](../references/PLANNING-GATES.json) |
| The earlier lens report called Storybook MCP "preview and React-only"; the current page lists React, Vue, Angular and Web Components and does not say preview | Corrected | [Storybook MCP overview](https://storybook.js.org/docs/ai/mcp/overview) |

## Bounded scope

- **Plan 1:** `hosts/vanilla`: literal `phx.new --no-ecto --no-mailer` output with the hand-wired mount, the `compilers: Mix.compilers() ++ [:fablebook]` entry, `storybook/` in dev and test `elixirc_paths`, a small Book and a Story built from simple function components, a lockfile, and a compile check.
- **Plan 2:** extend `bin/smoke_consumer` to define a Book and Story in the fresh host, boot the mount, run `mix fablebook.bundle <book>/<story>/<scenario>` and assert `bundle.json`; keep it out of the PR lane.
- **Plan 3:** an Install and Authoring section in `README.md` and `usage-rules.md` (the Book contract, compilers and `elixirc_paths` snippets, a Story and Scenario, the bundle command). The "reserves the name" wording stays until a release is authorized.
- **Plan 4:** `ci.yml` headroom: fold the repeated operator-host steps in `core` and `floor` into one `bin/` script, fix the stale "Cast and URLState" mutation label, and add the vanilla compile check without a new job or any line of `ci_shape_test.exs` changing in the same PR.

**Requirements:** the `hosts/vanilla` half of QA-04, the fresh-host level of LLM-01, the install and authoring slice of DOCS-01, and a CI headroom requirement.

**Keep out:** Igniter and `mix igniter.install` (INST-01, provisional on Q17), the doctor, the migrator, Canvas containment, any browser or Playwright lane, real-host fidelity and CSP end-to-end checks, mailglass and accrue dogfood, selectors beyond one Scenario, and every release, tag, Hex-publish or deployment step.

## Rolling direction (directional, not authorization)

- **Near:** v0.13 Fresh-Host Consumer Proof.
- **Mid:** Canvas containment core as about 3 no-browser plans (canvas route in `fablebook/2` with `canvas_pipeline` and `canvas_root_layout`, containment and "Event recorded" logging, signed topic and Placement), after Q8 and Q23 are answered and tested against `hosts/vanilla`. Then wider bundle selectors and a Manifest-driven `llms.txt`; then the Doctor core, installer core and real-host fidelity as their prerequisites pass.
- **Later:** Globals and hot reload, Workbench UX, canon, Checks and visual regression, adopter dogfood after the adopter hosts clear the LiveView floor, and the C1 to C10 clearance.

## Owner gates recorded, not acted on

- Merging release PR #21, any tag push, a Hex publish or a version bump.
- Clearing quality-regression issue #89 or re-budgeting CI timing.
- Q2 and Q22 (adopter LiveView upgrades), Q17 (installer and the Tailwind config), and Q8 and Q23 (Canvas shape and sandbox wording).

## Sources

Four lens reports from this milestone start (Canvas readiness, adopter path, bundle successor, adversarial) cited: [MDN iframe](https://developer.mozilla.org/en-US/docs/Web/HTML/Reference/Elements/iframe), the [phoenix_storybook sandboxing guide](https://phoenix-storybook.hexdocs.pm/sandboxing.html), [Storybook MCP](https://storybook.js.org/docs/ai/mcp/overview), [llms.txt](https://llmstxt.org/), and the hex.pm package API. Claims marked inferred in those reports are marked inferred here. Not run: `bin/smoke_consumer --path .` on current `main`, the hosted Muex floors, and a real LiveView-in-iframe browser pass.
