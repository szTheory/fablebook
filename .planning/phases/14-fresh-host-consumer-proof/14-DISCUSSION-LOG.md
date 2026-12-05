# Phase 14: Fresh-Host Consumer Proof - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-12-05
**Phase:** 14-fresh-host-consumer-proof
**Areas discussed:** hosts/vanilla, Smoke proof, Documentation, CI headroom (all four classified as reversible technical; no question was asked)

---

## Classification

No hard-to-reverse or preference question remained after classification. The package is unreleased (Hex holds only the name-reserving placeholder), so documenting the hand-written Book contract is reversible, and the README wording is delegated to Claude's Discretion by the Owner's standing direction (phase structure and equivalent wording are Claude's call). The Owner authorized the autonomous run in INT-20261205-03.

## Cheap check at discuss

`bin/smoke_consumer --path .` on `main` at `0a40930` passed (exit 0). It failed first with exit 126 because asdf shims had no version in the script's temporary directory; setting `ASDF_ELIXIR_VERSION` and `ASDF_ERLANG_VERSION` fixed the local run. That is an environment fact, not a script defect in CI.

## Decided autonomously

[auto] [hosts/vanilla] — Q: "Commit the generated tree or generate it in CI?" → Selected: "Commit the generated tree with a README recording the command" (reversible technical — decided autonomously: deleting the directory undoes it)
[auto] [hosts/vanilla] — Q: "Which phx.new version?" → Selected: "1.8.16" (reversible technical — decided autonomously: one pin in a script and a README line)
[auto] [hosts/vanilla] — Q: "Which lockfiles and lanes?" → Selected: "One lockfile, core lane only" (reversible technical — decided autonomously: a floor lockfile is additive)
[auto] [hosts/vanilla] — Q: "Which component does the sample Story render?" → Selected: "The generated CoreComponents.button, two Scenarios" (reversible technical — decided autonomously: one small file)
[auto] [Smoke proof] — Q: "How is rendering proven without a browser?" → Selected: "The bundle task renders through the render seam; mounted-page checks report not-run" (reversible technical — decided autonomously: no dependency, strengthenable later)
[auto] [Smoke proof] — Q: "Where does the smoke run?" → Selected: "Stay in nightly and release PRs, plus a workflow_dispatch receipt" (reversible technical — decided autonomously: a one-line job edit)
[auto] [Documentation] — Q: "How are README snippets kept honest?" → Selected: "A non-contract ExUnit test compares fenced snippets to hosts/vanilla files" (reversible technical — decided autonomously: a test file can be removed or reshaped)
[auto] [CI headroom] — Q: "How does ci.yml gain lines?" → Selected: "Move the repeated operator-host steps into one bin script" (reversible technical — decided autonomously: the steps can be inlined again)

## Claude's Discretion

README placement and wording, Scenario titles and descriptions, the folded-CI script name, drift-test mechanics.

## Deferred Ideas

A Book macro or generator, a floor lockfile for vanilla, browser evidence for the mounted page, a `--hex` smoke in the release path, Igniter and the doctor.
