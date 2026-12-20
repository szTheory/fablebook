# Phase 26: Host consumption and browser proof - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-12-20
**Phase:** 26-host-consumption-and-browser-proof
**Areas discussed:** Host consumption, Divergent-copy drift test, Browser proof, Docs and decisions

---

## Host consumption

| Option | Description | Selected |
|--------|-------------|----------|
| Hosts merge `window.FablebookHooks`; `BookLive` emits the shipped tags | One-line host change, no local hook copy, nonce and digest URL already correct | ✓ |
| Hosts add their own `<link>`/`<script>` tags | Duplicates the render path and risks a second nonce/digest source | |
| Hosts import the bundle at build time | Couples the host to a deep dep path and a build step | |

**User's choice:** Decided under the owner's standing fan-out-and-auto-follow direction (INT-20261028-17) and the milestone selection (INT-20261219-04); no separate prompt.
**Notes:** The operator keeps its host-only parent status watcher and mobile disclosures, and keeps its hand-wired routes, adding only the two asset `get` routes and the session keys.

---

## Divergent-copy drift test

| Option | Description | Selected |
|--------|-------------|----------|
| New contract test scanning both hosts for the merge and the absence of local hook definitions | Directly proves ASSET-07 and fails on a reintroduced copy | ✓ |
| Rely on code review only | No recurring guard | |
| Compare host JS bytes to the bundle | Hosts legitimately differ in their own hooks and helpers | |

**User's choice:** Decided under INT-20261028-17; no separate prompt.
**Notes:** The test is a new `test/contract/**` addition, so ADR 0021 permits it with the host changes.

---

## Browser proof

| Option | Description | Selected |
|--------|-------------|----------|
| One `@moduletag :browser` file in the existing `e2e` lane | Computed chrome styles, all three mounts and zero console/page errors on a fresh vanilla host | ✓ |
| Separate browser files per assertion | More navigation paths and runtime for the same proof | |
| Server-side asset presence only | Not a browser proof; rejected by ASSET-08 and ADR 0010 | |

**User's choice:** Decided under INT-20261028-17; no separate prompt.
**Notes:** The hosted exact-head `e2e` run is the receipt; anything not observed is `not-run`. The operator is proved by the drift test and host suite, not a browser claim.

---

## Docs and decisions

| Option | Description | Selected |
|--------|-------------|----------|
| Update README and `usage-rules.md`, keep the ADRs as amended in Phase 25 | Docs match the shipped path and options; the delivery decision is already recorded | ✓ |
| Add a new ADR for host consumption | Duplicates the Phase 25 decision record | |
| Leave docs unchanged | ASSET-09 fails | |

**User's choice:** Decided under INT-20261028-17; no separate prompt.
**Notes:** The README router fence must match the vanilla router so `install_docs_test` stays green; a docs drift test guards the path and options.

---

## Claude's Discretion

- The exact chrome element and computed-style assertion, the workbench navigation path used to mount all three hooks, the console/pageerror collector shape, and the exact docs drift-test assertions.

## Deferred Ideas

- Moving the operator onto the router macro (loses its custom session and reloader).
- Shipping the mobile Browse/Attrs disclosure JS from the package (separate install/DX decision).
- Hardening the tarball test's expected-set derivation (test-only follow-up under ADR 0021).
