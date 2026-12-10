# Next milestone recommendation after v0.16

Selected by the owner in [INT-20261210-01](../intent/sources/2026-12-10-01-select-v017-canvas-browser-fidelity.md). Evidence is from three read-only lenses run 2026-12-10; claims marked *inferred* were not run.

## Recommendation

**v0.17 Canvas Browser Fidelity**, global Phases 23 and 24. It is the roadmap's "Mid" step, closes the eight v0.16 `not-run` rows, and retires the largest open risk (the Playwright runner, Q1 and Q9) before Placement or dogfood depend on it.

## Evidence

- **No typed gate blocks it.** `PLANNING-GATES.json` has one open gate, `guard-aggregate`, which blocks only `walking-skeleton`. The prose gate is "a rendered-iframe claim still needs a proven browser route and `ci.yml` room" (PRODUCT-ROADMAP.md, Mid row).
- **CI room is the constraint.** `ci.yml` is 247 of 250 lines. ADR 0017 plans an `e2e` job in `ci-gate`'s `needs`; `ci_shape_test.exs` already allows Node in `e2e` and `nightly`, and rejects a separate `workflows/e2e.yml`. A job needs about 25 lines (*inferred*). Keeping every gate means compressing existing steps into the setup composite or `bin/` scripts in a separate PR (ADR 0021), not raising the cap without an owner-signed INT.
- **Runner risk.** PlaywrightEx 0.15 has no media emulation or per-page viewport; byte-identical screenshots across Apple Silicon and Linux are unproven; a missing baseline is written and passes. None is needed for containment, so reduced motion, forced colors, visual baselines and Firefox/WebKit stay out. ADR 0011's reversal path (a generated `@playwright/test` spec, Node already allowed in `e2e`) is the fallback, so assertions stay runner-agnostic.
- **Dependencies.** `phoenix_test_playwright` is optional and dev/test only (ADR 0018); no host references it yet. An exact pin needs an ADR-level record.
- **Local `act`** cannot run the pinned container on this machine (ARM64 against amd64); hosted CI is the only receipt.

## Alternatives considered

- **Placement and Static Render (CTAIN-05):** greenfield, 3 to 4 plans, no browser, but every fidelity row stays `not-run`. Next milestone. Failure modes: grid creep past five plans, Placement CSS injected as script (ADR 0003), a `phx-*` check that only warns.
- **Real-host Doctor core:** needs owner re-typing and Q10, Q11, Q13 answers.
- **Debt and release cleanup:** no product-reality advance. Issue #89 reports p50 631 s against about 320 s in the v0.14 and v0.15 receipts, so it may be stale; re-measure before acting.
- **Journey review and adopter dogfood:** prerequisite slots undelivered; directional.

## Product reality

Runnable demo, plus a fidelity receipt on `hosts/vanilla` if the lane proves it. Not dogfood, not applied canon.
