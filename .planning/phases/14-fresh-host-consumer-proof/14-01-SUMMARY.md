---
phase: 14-fresh-host-consumer-proof
plan: 01
subsystem: testing
tags: [phoenix, host-app, bundle, consumer-proof]
requires: []
provides:
  - hosts/vanilla committed fresh phx.new 1.8.16 host with hand wiring, own mix.lock
  - Header (two Scenarios) and Icon (one Scenario) Stories
  - bin/verify_vanilla_host core-lane check
affects: [14-02, 14-03, 14-04]
status: complete
actuals:
  tokens: 60000
  tasks: 3
  commits: 3
plan_head_before: 80470748770daf20c477a5b7a981627cbe142e33
plan_head_after: 329db12
tech-stack:
  added: []
  patterns: ["host app wired by path dependency; :fablebook compiler appended in dev and test only"]
key-files:
  created: [hosts/vanilla/**, bin/verify_vanilla_host]
  modified: []
key-decisions:
  - "Keep generator output literal; hand wiring limited to mix.exs, router.ex and storybook/"
  - "Stories avoid the generated button (assign_new) per Q41"
requirements-completed: [QA-04, LLM-01]
---

# Phase 14 Plan 01: Fresh vanilla host Summary

A committed `hosts/vanilla` (literal `phx.new 1.8.16 --no-ecto --no-mailer --no-install` output plus documented hand wiring) where `mix fablebook.bundle vanilla/header/with_subtitle` writes a no-browser bundle, with `bin/verify_vanilla_host` as the cheap check.

## Tasks

| Task | Commit | Notes |
|------|--------|-------|
| 1 Tracer: generate, wire, bundle `vanilla/header/title_only` | 8287ff0 | Proven end to end in dev |
| 2 Second Scenario, Icon Story, README, test/prod checks, hygiene | 491f0cf | |
| 3 bin/verify_vanilla_host | 329db12 | |

## Verification

- Dev compile `--warnings-as-errors`: exit 0; test compile and `mix test --warnings-as-errors`: 5 passed.
- Bundles written for `vanilla/header/title_only`, `vanilla/header/with_subtitle` (contains "Everything you wrote"; BUNDLE.md has "Capture: no-browser") and `vanilla/icon/check`.
- Prod: `mix compile` ok; `phx.routes VanillaWeb.Router | grep -ci fablebook` printed 0; prod `fablebook.bundle` failed with `could not be found`.
- `bin/verify_vanilla_host` printed `vanilla host verification passed` (lock check, hex.audit clean, dev and test compile).
- Hygiene: `git grep --untracked` for home paths and email-shaped text found nothing (exit 1). Guard mutation: a scratch file with `/Users/x` matched the pattern once; a scratch repo with a nested `.git` produced a `160000` gitlink line on `git add`, while the committed tree has 0 such lines.
- `mix format --check-formatted` at the root passes.

## Deviations from roadmap wording

- The sample is the Story pair Header (two Scenarios) plus Icon (one Scenario), not a single Story, because the generated button component calls `assign_new` and the render seam cannot bundle it (Q41, `:render_failed`).
- The `compilers` entry keeps the generated `:phoenix_live_view` compiler and appends `:fablebook` for dev and test only.

## Deviations from Plan

None in behavior. One execution note: the plan's verify command begins with `rm -rf _build/fablebook/bundles` inside `bash -c`; the harness safety check blocked that removal, so I ran the same checks without it (bundles are overwritten on each run, so the evidence is equivalent).

## Decisions and scope notes

- Phoenix resolved in `hosts/vanilla/mix.lock` is 1.8.17 (LiveView 1.2.15), equal to the root floor `1.8.17` in `mix.exs`.
- Q42 departures from ADR 0020: the floor lockfile and the installer for `hosts/vanilla` are deferred (CONTEXT deferred ideas), not dropped.
- Host-app dependencies such as `jason` and `telemetry_metrics` are outside the dependency budget's scope; the budget governs only the library's production closure (ADR 0018).

## Known Stubs

None.

## Threat Flags

None. T-14-01 to T-14-03 mitigated as verified above; the prod route table has no Fablebook route.

## Self-Check: PASSED
