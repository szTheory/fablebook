---
phase: 14-fresh-host-consumer-proof
verified: 2026-12-05T00:00:00Z
status: passed
score: 5/5 must-haves verified
covered_files:
  - .github/workflows/ci.yml
  - .planning/phases/14-fresh-host-consumer-proof/14-01-PLAN.md
  - .planning/phases/14-fresh-host-consumer-proof/14-01-SUMMARY.md
  - .planning/phases/14-fresh-host-consumer-proof/14-02-PLAN.md
  - .planning/phases/14-fresh-host-consumer-proof/14-02-SUMMARY.md
  - .planning/phases/14-fresh-host-consumer-proof/14-03-PLAN.md
  - .planning/phases/14-fresh-host-consumer-proof/14-03-SUMMARY.md
  - .planning/phases/14-fresh-host-consumer-proof/14-04-PLAN.md
  - .planning/phases/14-fresh-host-consumer-proof/14-04-SUMMARY.md
  - README.md
  - bin/smoke_consumer
  - bin/verify_operator_host
  - bin/verify_vanilla_host
  - hosts/vanilla/mix.exs
  - test/fablebook/install_docs_test.exs
  - usage-rules.md
covered_digest: "v4:sha256:be7ebbec2482e1ed431cde8a2b5341ebd8c500fec1ef2c25e1809a9b2d468321"
behavior_unverified: 0
overrides_applied: 0
re_verification: false
---

# Phase 14: Fresh-Host Consumer Proof Verification Report

**Phase Goal:** A Phoenix developer can follow the documented hand-wired path in a fresh `phx.new` host to author a Book and Story, render its Scenario and run `mix fablebook.bundle`, and CI proves it without a browser lane.
**Verified:** 2026-12-05
**Status:** passed
**Re-verification:** No, initial verification

## Observable Truths (ROADMAP success criteria)

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 1 | `hosts/vanilla` is `phx.new` output with the hand wiring, a Book and `header` and `icon` Stories, compiles warning-free in dev and test with its own lock, and prod has no Fablebook route | VERIFIED | Tracked tree is 44 files, no gitlink (`git ls-files -s` mode 160000 count 0), `_build` and `deps` are git-ignored. `hosts/vanilla/mix.exs` has `compilers(env) when env in [:dev, :test]` returning `[:phoenix_live_view] ++ Mix.compilers() ++ [:fablebook]` and a prod clause without it. `elixirc_paths` adds `storybook` in dev and test only. The router imports `Fablebook.Router` and mounts `fablebook "/fablebook"`. `{:fablebook, path: "../.."}` is declared. `storybook/` holds `book.ex`, `header.ex` and `icon.ex`. My local `bin/smoke_consumer --path .` printed `committed-host: pass`, which includes the prod no-route check (see 2). The dev and test warning-free compile is evidenced by the hosted `Check the vanilla host` step (E3, PR B run 47559711502, success), not re-run here. "Literal `phx.new` output" for the non-wired files is attested, not automated (G3, non-blocking). |
| 2 | `bin/smoke_consumer` generates a fresh host, bundles a Scenario and asserts a non-empty `bundle.json` labelled "no-browser"; the same check passes against `hosts/vanilla`; a step that cannot run reports `not-run` | VERIFIED | Local run at HEAD (`ASDF_ELIXIR_VERSION=1.20.4-otp-29`, `ASDF_ERLANG_VERSION=29.1.2`, no other mix process in this checkout) exited 0 with `generated-host: pass`, `committed-host: pass`, `mounted page render: not-run (no browser lane; dev_routes is off in test)`, `igniter install: not-run (installer phase)`, and one final line `smoke_consumer: pass (path .): ... not-run: mounted page render, igniter install`. The verdict now lists its not-run steps. Hosted: nightly dispatch run 47557318178 on `53f6185`, job `nightly` success, with the same lines. A first local attempt without the ASDF pins failed at the asdf shim (exit 126), which is an environment issue, not a script defect. |
| 3 | `README.md` and `usage-rules.md` document install and authoring, a check fails on drift from `hosts/vanilla`, "unreleased" wording unchanged | VERIFIED | `mix test test/fablebook/install_docs_test.exs --warnings-as-errors` at HEAD: 7 passed (the review fix added controls for an all-elision fence and an elision across a block edge). The test lives outside `test/contract/`. `git diff 0a40930 HEAD` over `test/contract`, `test/fixtures`, `lib`, `mix.exs`, `mix.lock` and `mix.floor.lock` is empty. The README opening sentence now says "UI catalog" instead of "workbench" (glossary vocabulary), but the "reserves the name" and "unreleased" phrases are kept and the drift test asserts both in README and usage-rules, plus the headings. |
| 4 | `ci.yml` at or below 250 lines with more headroom, every gate, lane and job present, operator steps shared via one `bin/` script, mutation label correct, `ci_shape_test` unedited | VERIFIED | `wc -l` is 230 (246 at `0a40930`). Jobs present: core, floor, dialyzer, security, nightly, ci-gate, ci-health. Exactly 3 workflow files and 0 `paths:` lines. `bin/verify_operator_host` is called once in `core` and once in `floor`; `bin/verify_vanilla_host` runs in `core` only. `core` timeout is 20, `nightly` is 30. The mutation step is named `Run the mutation floors`, and the old "Cast and URLState" label is gone. The only `.github` change since `0a40930` is `ci.yml` (7 insertions, 23 deletions) and `test/contract` is untouched. Hosted PR B run 47559711502 passed on `26b10e7`, so `ci_shape_test` passes unedited. |
| 5 | No dependency, workflow, browser lane, release, tag push or Hex publish; exact-head required hosted checks green on every merged PR | VERIFIED | No change to `mix.exs`, `mix.lock`, `mix.floor.lock` or `lib/` since `0a40930`. PR #133 MERGED as `7549ae9`; PR #134 MERGED as `bd5c577`. Run 47557316300 (PR A, `53f6185`): core, floor, dialyzer, security and ci-gate success. Run 47559711502 (PR B, `26b10e7`): same set success. Main push run 47561062261 on `bd5c577` was in progress at the start of verification and completed with conclusion success when I re-queried it. No release or tag step appears in the diff. |

**Score:** 5/5 truths verified, 0 behavior-unverified.

## Required Artifacts and Key Links

| Artifact | Status | Details |
|----------|--------|---------|
| `hosts/vanilla/{mix.exs,mix.lock,storybook/*,README.md}` | VERIFIED | Present, substantive and wired (router mount, compilers, path dependency) |
| `bin/verify_vanilla_host`, `bin/verify_operator_host`, `bin/smoke_consumer` | VERIFIED | Executable (`100755` for smoke), wired from `ci.yml`, and `smoke_consumer` ran green locally |
| `test/fablebook/install_docs_test.exs` | VERIFIED | 7 tests pass and cite `hosts/vanilla` files |
| `README.md`, `usage-rules.md` | VERIFIED | Cited by the drift test |
| `.github/workflows/ci.yml` | VERIFIED | Wired to the three scripts |

## Behavioral Spot-Checks

| Behavior | Command | Result | Status |
|----------|---------|--------|--------|
| Fresh host and committed host bundle, prod has no route | `bin/smoke_consumer --path .` | exit 0, final pass line lists two not-run steps | PASS |
| Docs drift test | `mix test test/fablebook/install_docs_test.exs` | 7 passed | PASS |

## Requirements Coverage

| Requirement | Source Plan | Status | Evidence |
|-------------|-------------|--------|----------|
| QA-04 | 14-01, 14-02, 14-04 | SATISFIED | Truth 1; vanilla compile on hosted `core` |
| LLM-01 | 14-01, 14-02 | SATISFIED | Truth 2 |
| DOCS-01 (install and authoring slice) | 14-03 | SATISFIED | Truth 3 |
| CI-01 | 14-04 | SATISFIED | Truth 4 |

All four IDs appear in plan frontmatter and in `REQUIREMENTS.md` (marked Complete) with no orphaned Phase 14 requirement. The `ROADMAP.md` traceability table still says Pending and the progress row says In Progress. That is bookkeeping for the closeout commit, not a goal gap.

## Anti-Patterns and Residual Findings

No TBD, FIXME or XXX debt markers were found as blockers. `14-SECURITY.md` is SECURED (15 of 15 threats closed). `14-VALIDATION.md` is Nyquist compliant with warnings G1 to G4:

- G1 (loose drift matching), G2 (no durable `not-run` assertion, final line hid not-run steps) and G4 (weak icon assertion) were addressed by review-fix commits `71cfbce`, `ea23cb9`, `314d24b` and `2162b9d`. I confirmed the verdict line and the 7-test drift file at HEAD. Review-2 residuals (all-elision fence, elision across a block edge) are addressed by `2162b9d`. A repeatable self-test of the `not-run` failure direction is still absent, which is a recorded follow-up, not a gap.
- G3 (the "literal `phx.new` output" claim is attested, not diffed against a fresh generation) stays a recorded non-blocking follow-up, sequenced with the Installer phase.
- Recorded boundaries: the bundle and prod-route proof runs only in `nightly` and release PRs (B1), the mounted page render, Igniter install and `--hex` and `--path unpacked` smoke are `not-run` by design (B2), and third-party dependency compile warnings appear in the smoke log (B4).
- The review-fix commits on `gsd/v0.13-phase-14-closeout` (after `bd5c577`) have no hosted CI run yet, so hosted status of those changes is `not-run`. They change only `bin/smoke_consumer`, the drift test and README excerpts, and I verified them locally as above.

## Human Verification Required

None.

## Gaps Summary

No gaps. Every ROADMAP success criterion is backed by code and by a hosted run or a local run I performed. The remaining open items (G3, a `not-run` self-test, planning bookkeeping, first hosted run of the post-merge review-fix commits) are non-blocking follow-ups.

---

_Verified: 2026-12-05_
_Verifier: Claude (gsd-verifier)_
