# Project Retrospective

## Milestone: v0.4 — Guard Aggregate Reconciliation

**Shipped:** 2026-11-19 local (bounded development milestone)
**Phases:** 3 | **Plans:** 9 | **Implementation tasks:** 14

### What Was Built

- Rejoined 226 original identities per pinned lane and preserved exact live, historical, delivered and pending MFA partitions.
- Produced lane-pinned provenance or keyed gaps across the 9,716-row source/caller set, then selected four EX-177 rows with the other 9,712 preserved as a hash-bound complement.
- Delivered through PRs #90–#92 with exact-head hosted CI. The aggregate gate remains open, candidate remains null, and implementation remains unauthorized.
- A separately authorized discovery recorded the exact EX-177 helper span and one direct caller on each lane; broader caller closure remains open. See the [closeout](milestones/v0.4-CLOSEOUT.md) and [discovery report](research/2026-11-19-ex177-source-discovery.md).

### What Worked

- Cheap byte equality, hash, JSON-schema and planning preflight checks found actionable mismatches before any long suite. The current Phase 4 stable payload equals ENV06, and its current validation receipt passes; no suite was needed to answer that question.
- Keeping one primary checkout avoided handoff and merge overhead while the work was sequential. No extra worktree was needed.
- Reviewing exact-head hosted CI and the merged receipt at closeout prevented unnecessary reruns. The old Phase 3 result and append-sensitive Phase 5 validator were preserved instead of rewritten.
- The owner decision was captured once in an intent record; the stale historical Phase 3 report was not used to restart a completed phase.

### What Was Inefficient

- An assistant-side cumulative output ceiling was mistakenly set to the same size as the project execution budget. It caused repeated ceiling increases and a run that stopped before useful work. INT-20261117-11 removed that assistant-side ceiling; do not restore it or keep extending it. Keep only the scoped source, provenance, count, context-fit and one-use gates that protect evidence.
- Some long test work happened before cheap checks established that the requested suite could answer the blocker. Future work should first verify exact input identity, hash, span, lane, schema and the specific question a suite will answer; skip the suite when it cannot resolve that question.
- The closeout CLI left active phase fields after moving phase directories. The post-archive preflight caught the transition mismatch; canonical STATE.md was reset to a supported between-milestones state and `state.json` refreshed. Run the appropriate start preflight after completing the archive transition.
- The generic audit writer cannot acknowledge a table-shaped deferred item. Follow the existing immutable-archive exception, record the carry in a closeout receipt, and keep the original bytes unchanged.

### Patterns Established

- Run the cheapest relevant check first: exact file/hash/span and schema consistency before source counts, focused checks before broad suites, and a clear decision about whether a full suite can change the answer.
- Separate immutable phase evidence from append-only delivery receipts; never rerun an old validator if a receipt append would rewrite its historical result.
- Close a bounded milestone against its own requirements while carrying wider gates and safety stops forward unchanged.
- Keep one workspace for sequential work. Add parallel workspaces only when work is truly independent and concurrent.

### Key Lessons

1. Diagnose the actual bottleneck before changing any budget or limit. A context limit, source-size cap and project execution allowance serve different purposes; never make one a copy of another.
2. Check whether the expensive operation can answer the open question. If a test cannot establish missing source identity or caller coverage, stop before running it.
3. After a milestone archive moves files, refresh the generated state projection and check the explicit between-milestone route before starting the next scope.
4. A closeout override records a decision; it does not change the report verdict, fix a gap, close the aggregate gate or authorize implementation.

### Cost Observations

- v0.4 contains three phases, nine plans and 14 tasks. Model usage, session count and billed token cost were not recorded, so no cost estimate is available.
- PR #92 hosted CI took about 9.5 minutes; the core lane was the critical path. One sample did not justify a cache, concurrency, dependency or coverage change. Keep measuring each hosted CI receipt and optimize only repeatable, safe bottlenecks.
- The local `act` compatibility limitation remains documented. Hosted exact-head receipts passed; closeout did not rerun suites or add dependencies.

## Milestone: v0.3 — Bounded ASN.1 RTT Guard Evidence

**Shipped:** 2026-11-13 local (bounded development milestone)
**Phases:** 1 | **Plans:** 5 | **Implementation tasks:** 10

### What Was Built

- Source-backed static evidence for `asn1ct_rtt:assert_defined/1`, `code/0` and `dependencies/1` on both pinned lanes, including direct callers and independent positive and negative controls.
- An integration contract that checks exact EX-107 membership, the selected 3 / remaining 174 partition, the historical 13 / 164 / 161 partition, and six lane-specific controls.
- Reviewed and merged delivery through PR #88 with passing final-head and main CI. The bounded audit satisfied all three requirements and recorded six nonblocking debt items; details and boundaries are in the [closeout](milestones/v0.3-CLOSEOUT.md) and [audit](milestones/v0.3-MILESTONE-AUDIT.md).

### What Worked

- Independent core and floor evidence, followed by a separate integration contract, made lane identity and selected-versus-remaining coverage reviewable.
- Existing verification, UAT, security review and hosted CI receipts were reconciled and reused at milestone close; the closeout did not rerun suites.
- The source-only boundary and wider manual stop, aggregate, Walking Skeleton and SEC-01 gates stayed explicit in the archived requirements and receipt.

### What Was Inefficient

- Initial core/floor evidence failures and lane-selection corrections required follow-up work before the reviewed candidate was ready; the original failures and their fixes remain in the phase history.
- The installed local `act` could not parse the existing `concurrency.queue` setting, so it could not supply a local CI receipt. The exact-head and merged-main hosted receipts remain the delivery evidence.
- The archive writer retained active-phase fields after moving the phase directory. The lifecycle check caught the inconsistent state; STATE.md was corrected to the supported between-milestones form and the generated projection was refreshed.

### Patterns Established

- Bind source evidence independently to each pinned lane, then verify exact membership and partitions in a separate integration contract.
- Treat green static checks as evidence for the selected source slice only; they do not establish runtime behavior, dynamic-caller coverage or native safety.
- Preserve owner decisions about unresolved findings in a new closeout receipt when immutable historical files cannot be edited.

### Key Lessons

1. Keep lane identity, source citations, caller paths and controls independently reviewable before integration.
2. Close a bounded milestone against its own requirements while carrying wider blockers and safety stops forward unchanged.
3. Treat archive commands as one step in the lifecycle: run the health checks after moving files and reconcile canonical state before committing.

### Cost Observations

- Recorded plan intervals total 160 minutes; these exclude separate review, verification, audit and closeout work.
- Approved scope and merged delivery span 2026-11-12 to 2026-11-13. Model usage, session count and billed cost were not recorded, so no cost estimate is available.
- The local `act` limitation was recorded without a retry during closeout. No repeatable workflow, cache, concurrency or dependency optimization was established.

## Milestone: v0.2 — Guard coverage recovery

**Shipped:** 2026-11-11 local (bounded development milestone)
**Phases:** 1 | **Plans:** 3 | **Implementation tasks:** 6

### What Was Built

- Independent, exact-archive core and floor findings for the selected tracing front.
- Integrated retained dispositions, individual matcher witnesses and adverse static controls.
- Symmetric core/floor selection and reviewed green actual delivery through PR #85.

### What Worked

- Small sequential phases made the selected increment finish independently of the wider aggregate.
- Source identity and membership checks supported semantic review without pretending to prove runtime safety.
- Existing approvals, implementation summaries and hosted receipts were reconciled chronologically and reused.
- Historical phase files, delivery facts and old archive hashes were preserved at close.

### What Was Inefficient

- Broad suites initially exposed lane selection errors late; cheap CI-shape and strict lint should run first.
- Shared archive extraction made broad controls expensive. No repeatable safe cache, concurrency or dependency change was established.
- The intent contract assumed an active requirements file even between milestones; separate PR #86 preserves validation against the canonical current-version archive.
- The generic closeout writer assumes historical deferred files are editable; this project's frozen archive requires a new acknowledgement receipt instead.

### Patterns Established

- Key source authority by lane plus source path; check full matcher membership and individual removal witnesses.
- Close a bounded milestone against its own requirements while retaining aggregate blockers and future owners.
- Distinguish chronological implementation summaries from subsequent acceptance and actual delivery.

### Key Lessons

1. Validate lane-selection wiring before expensive suites and spend the final focused review after local green.
2. An archive approval carries existing obligations forward; it does not imply runtime proof or next-scope approval.
3. Preserve original archived bytes and record later decisions in a new receipt.

### Cost Observations

Recorded implementation intervals total 219 minutes; source summaries use diff-size token proxies, not measured context or billed cost. Owner waits, independent audit and archive work are not separately instrumented. Actual main CI took 676 seconds; floor was the critical job at 668 seconds, mainly tests. No extra hosted run was started to manufacture a receipt.

## Milestone: v0.5 — Bounded EX-177 Provenance Follow-through

**Shipped:** 2026-11-19 (bounded development milestone)
**Phases:** 1 | **Plans:** 1 | **Implementation tasks:** 1

### What Was Built

- A machine-readable supplement records exactly four reviewed EX-177 source/caller observations across the core and floor lanes and binds the unchanged 9,712-row complement.
- A standard-library checker validates the saved evidence, exact key set, complement digest, and preserved stop states without reading the recorded Phoenix source paths.
- Phase 6 shipped through PR #93 with green exact-head CI. A separate compatibility PR #94 repaired the archived-evidence path expectation in existing tests and also passed hosted CI.

### What Worked

- Keeping the four-row scope and the complement digest explicit made the acceptance check small and independently reviewable.
- The saved discovery and archived Phase 5 records supplied the facts without repeating source reads or consuming R9.
- Separating the compatibility repair from the phase delivery made the test-support change visible and independently reviewable.
- The audit reused the phase verification, Nyquist validation, integration check, delivery receipt, and hosted CI instead of rerunning them at closeout.

### What Was Inefficient

- The first exact-head CI run found existing tests that expected a Phase 4 evidence helper at its old active-phase path. The compatibility support needed a separate PR, and Phase 6 needed a small test adjustment to keep the recorded provenance path separate from the archived storage path.
- Local `act` could not parse the repository's existing `concurrency.queue` syntax, so hosted exact-head CI remained the authoritative delivery evidence.

### Patterns Established

- Keep a recorded provenance path distinct from the physical archive path used to read the saved file.
- Keep test compatibility changes separately reviewable when they support a bounded evidence delivery.
- Close a bounded evidence milestone against its own requirement while carrying wider gates and inherited deferred records forward.

### Key Lessons

1. Preserve historical provenance values even when files move; add an explicit storage-path mapping in test support instead of rewriting historical evidence.
2. Run focused static consistency checks before broader tests, then rely on the exact reviewed hosted CI receipt for delivery.
3. A passed scoped audit does not authorize the next milestone or close caller, runtime, security, or aggregate gates.

### Cost Observations

- The phase contains one plan and one implementation task. Model usage and billed cost were not recorded.
- Exact-head CI 44589600030 took about 11 minutes 25 seconds at its longest required lane; one run is insufficient evidence for a CI optimization.
- The phase added no dependency, product code, runtime invocation, or recurring CI lane.

## Milestone: v0.8 — Fixed Logistify Scenario Bundle

**Shipped:** 2026-12-01 (bounded development milestone)

**Phases:** 1 | **Plans:** 3 | **Implementation tasks:** 7

### What Was Built

- A fixed, source-pinned Logistify Scenario now produces deterministic sanitized Markdown and JSON context artifacts through the compiled catalog.
- The Canvas and bundle share the presentational renderer; the approved required `:scenario` map attr supplies the Contract declaration without slots.
- The operator Book and bundle task are confined to development/test, and both existing core and floor host lanes cover the bundle.

### What Worked

- Reusing the shipped Book, source pins and Canvas renderer kept the phase scoped to one fixed Scenario and avoided parallel render behavior.
- Plan-level acceptance and focused host checks supplied local evidence; final exact-head and post-merge CI receipts established delivery without a second release run.
- The integration audit reused the phase verification, delivery registry, security report and CI measurements instead of repeating the expensive suites during closeout.

### What Was Inefficient

- The initial PR #110 CI run exposed a planning-contract constraint: its ownership test change had to be delivered separately from the requirements edit. PR #111 carried the test-only serialization repair, then PR #110 rebased and passed without weakening the guard.
- The floor dependency set was not materialized in the checkout, and Hex first tried writing its cache outside the workspace. A task-owned temporary cache resolved the environment issue without changing dependency pins.
- Core and floor test lanes remain the longest part of CI. The exact-head and main timings did not support removing checks, changing coverage, or restructuring jobs.

### Patterns Established

- Render the same fixed Scenario through Canvas and bundle consumers so both products observe the identical presentational component.
- Project the bundle Contract from Phoenix's documented attrs, and represent an absent declaration as JSON null rather than a string value.
- Keep generated bundle files inside the local build boundary and mark browser checks `not-run` when no browser run occurred.

### Key Lessons

1. Confirm component attrs before implementation when they define the bundle Contract; the Owner-approved required `:scenario` map attr became the reviewed source of truth.
2. Preserve planning-contract separation even when it requires a small test-only prerequisite PR; resolve the exact CI failure before retrying the phase candidate.
3. Treat dependency advisories and source-only UI observations as explicit follow-up debt, not as reasons to widen this local development milestone or imply a browser pass.
4. Completing one bounded milestone does not close the guard aggregate, resolve SEC-01/SEC-04, unblock Walking Skeleton, or select the next milestone.

### Cost Observations

- The three plan intervals total about 79 minutes across seven tasks. Cost and billed-token usage were not recorded.
- Exact-head CI reached the gate in 10m22s; post-merge main CI reached it in 10m15s. The test lanes dominated, and both runs support keeping the current gate structure.
- Local isolated root CI passed 468 tests with 10 configured exclusions. No tests were rerun during this documentation-only closeout.

## Milestone: v0.10 — Render Seam, Rules and Generated Tests

**Shipped:** 2026-12-04 (bounded development milestone)
**Phases:** 1 | **Plans:** 5 | **Implementation tasks:** 14

### What Was Built

- Compiled Scenario identity now flows through the host Canvas, detached renderer, generated tests, strict rules, deterministic local Manifest, and fixed Bundle.
- An independent Phoenix fixture covers both supported Scenario forms; unavailable rendering and source evidence remain typed, visible non-passing outcomes.
- The Dispatcher Screen and Journey remain inspectable, with both real Canvas states checked inside the iframe and unauthored Journey states kept explicit.

### What Worked

- Fixing the typed Phase 10 prerequisite before activating the render work made the dependency edge traceable to a merged receipt.
- Focused tests, production-boundary checks, plan reviews, phase verification, security review, and owner UAT supplied distinct evidence without weakening the wider gates.
- Playwright checked the actual Canvas iframe, while the Bundle's browser-only result stayed honestly `not-run`.
- Exact-head PR CI and full CI on the merged main commit were reconciled and reused during closeout; no duplicate phase suite was needed.

### What Was Inefficient

- The initial PR CI run found two unreachable wildcard branches in `testing.ex`; the narrow correction passed focused tests and Dialyzer before the exact-head retry.
- The squash commit's `[ci skip]` marker suppressed automatic main CI, so the required merged-main receipt needed a manual workflow dispatch. The existing CI structure and measured timings did not justify a pipeline change.
- The archive CLI moved phase evidence but retained the old active phase pointer in `STATE.md`. The lifecycle preflight exposed the mismatch; the canonical state and projection are being repaired before delivery.

### Patterns Established

- Keep consumer evidence joined by compiled identity and relative provenance while preserving each consumer's distinct evidence type.
- Make every strict-rule exception visible and scoped; missing proof and unsupported rendering never pass.
- Treat a milestone archive as one lifecycle transition: move evidence, compact the active roadmap, reconcile canonical state, refresh its projection, then validate the between-milestone route.

### Key Lessons

1. Bind cross-version prerequisites to immutable delivery receipts before planning the dependent phase.
2. Fix the exact static-analysis failure before retrying hosted checks; a timeout or failed lane alone does not justify changing the CI pipeline.
3. Preserve historical verification text and add later delivery receipts instead of rewriting point-in-time reports.
4. Close a bounded milestone against its own acceptance while leaving broader gates, denied requests, and pending security decisions unchanged.

### Cost Observations

- Model mix, session count, and billed token cost were not recorded.
- Exact-head CI took 12m48s with the floor lane at 12m37s on the critical path. Full merged-main CI took 12m45s with the floor lane at 12m34s. These single-run timings do not justify a coverage or pipeline change.
- `act` was not retried. No local suite was rerun during this documentation-only closeout; the required closeout PR CI ran on its exact head. Its floor job initially reached the existing 15-minute cap, then the cancelled job alone was rerun successfully without widening that limit. Full merged-main CI also passed.

## Milestone: v0.11 — Controls and URL State

**Shipped:** 2026-12-04 (bounded development milestone)
**Phases:** 1 | **Plans:** 4 | **Implementation tasks:** 9

### What Was Built

- Typed Inspector controls derive from compiled Scenario declarations and keep invalid drafts separate from the last valid Canvas and URL values.
- Canonical URL state restores the selected Scenario and view through reload and browser history; malformed or oversized override sets are rejected atomically.
- The fixed Draft Scenario serializer produces copyable Elixir from accepted values without evaluating input or writing files.
- Real callback security properties, escaped-output coverage, Credo negative controls, and Cast/URLState mutation floors protect the bounded input boundary.

### What Worked

- Four reviewed plans covered all four scoped requirements, and the connected integration audit found all six expected wiring paths and four end-to-end flows.
- Twelve UAT checks ran automatically. The responsive Inspector/Canvas/media and long-content check remained unobserved after the available browser launch paths failed; the Owner accepted that precise residual. No visual pass is claimed and no repeat human check is pending.
- Exact-head hosted CI for PR #120 was reused after merge because the merge tree is identical to the reviewed tree; no duplicate full workflow was dispatched.
- The scoped verification and security evidence closed v0.11 acceptance while leaving the wider guard aggregate and other safety stops unchanged.

### What Was Inefficient

- The available browser automation could not capture the responsive viewport. Retrying the same unavailable browser paths would not produce useful evidence; the residual and accepted risk are explicit in UAT and the audit.
- No safe CI reduction was supported by this run: core and floor were already concurrent, full suites dominated the 11m39s workflow, and the new dependency-boundary check completed in one second per lane.

### Patterns Established

- Keep invalid user drafts visible while applying only typed, accepted values to the URL and rendered Scenario.
- Reject malformed override sets as a unit and preserve the selected Scenario's base values.
- Record browser evidence according to what the runner actually observed; rendered source or route responses do not establish responsive layout.
- Reconcile the exact reviewed tree with the merged tree before deciding whether another full CI run adds evidence.

### Key Lessons

1. Shift repeatable behavior checks into existing local and CI boundaries; keep one-off visual observations in UAT when no compatible renderer is available.
2. An Owner-accepted visual gap remains unobserved evidence, not a visual pass, and does not require another handoff after acceptance.
3. Review measured CI critical paths after each run. A single sample with concurrent lanes and full suites does not justify removing coverage or adding pipeline machinery.
4. Close a bounded milestone against its own acceptance while carrying wider gates and prior acknowledgements forward unchanged.

### Cost Observations

- Model mix, session count, and billed-token cost were not recorded.
- Exact-head hosted CI took 11m39s; floor was the 11m30s critical path, core took 10m25s, Dialyzer 2m49s, and security 1m04s. The one-second early boundary check provides fast failure feedback but does not shorten successful full-suite runs. No safe recurring CI optimization was established.
- No local `act` retry or extra suite was run during closeout. The existing no-retry stop remains in force; exact-head hosted CI supplies the required delivery receipt.

## Milestone: v0.12 — Library Scenario Bundle

**Shipped:** 2026-12-05
**Phases:** 1 | **Plans:** 5

### What Was Built

- A host-agnostic `mix fablebook.bundle` over the shared render seam, a vendored pure-Elixir HTML tokenizer, whole-bundle redaction with a `redact:` hook, and staged, contained publishing.

### What Worked

- Splitting the work into three PRs by what ADR 0021 forbids (definitions, additive code, implementation) kept every PR green and every contract test untouched in the PR that changed the code it guards.
- Running a deep code review and then a security audit before closing the phase found real bypasses that 1000 passing tests and 100% mutation scores on the rules had not.

### What Was Inefficient

- Property tests generated only the secret shapes the rules were written for, so the first review found common shapes (Basic auth, `secret_key_base`) the tests could not see. A random compile-time fixture draw also made one lane fail only sometimes.
- The audit found the character-reference bypass in two rounds; a spec-driven list of what a browser decodes at the start would have found both at once.
- Executors left `requirements-completed` empty and one summary's frontmatter was invalid YAML; both only surfaced at milestone close.

### Patterns Established

1. Treat every decoder in a sanitizer as security-critical: decode the way a browser does, and fail closed on anything it cannot resolve.
2. Run the mutation floor script alone; concurrent load times out mutants.
3. Re-run the narrow security audit after each fix until it finds nothing, and record unresolved owner decisions as open questions instead of changing locked layouts.
4. When widening a markup allowlist, check each new tag against how a browser parses its content: `textarea` content is plain text up to the next `</textarea>`, so a tag-shaped attribute value inside it can close the element early. Any tag inside a `textarea` is refused (quick 261205-cph).
5. Muex selects tests by their aliases and skips the grouped form `alias Fablebook.Bundle.{Markup, Redact}`; use one alias per line in tests that mutation floors depend on.
6. Test settle helpers must poll the whole compared snapshot, not one field of it; the Bounded test failed once on the floor lane because only the process count was awaited.

### Key Lessons

1. Derive redaction tests from an independent list of real-world secret shapes, not from the rules under test.
2. A passing mutation floor measures the tests against the code, not the code against the threat.
3. Validate summary frontmatter at plan close, not at milestone close.

### Cost Observations

- Model mix, session count and billed-token cost were not recorded.
- Exact-head hosted CI stayed near 10 to 13 minutes per PR; floor was usually the critical path.

## Milestone: v0.13 — Fresh-Host Consumer Proof

**Shipped:** 2026-12-05
**Phases:** 1 | **Plans:** 4

### What Was Built

- `hosts/vanilla`, a rendering and bundling `bin/smoke_consumer`, drift-tested Install and Authoring docs, and `ci.yml` headroom through a shared `bin/verify_operator_host`.

### What Worked

- A pre-merge `workflow_dispatch` of the nightly on the exact head found two hosted-only defects before the Monday cron would have filed a release-blocking regression.
- Splitting delivery into a `bin/`-and-docs PR and a `.github`-only PR kept ADR 0021 intact without a workaround.
- A five-lens CI fan-out with a governance lens ruled out gate-lowering ideas early and ranked the one real bottleneck.

### What Was Inefficient

- The first push reused a stale remote branch name, and the force push was correctly denied; the work moved to a new branch name and a draft PR was closed.
- The drift test needed three rounds (anywhere-in-order, contiguous, elision-bounded) because each matcher was reviewed after it was written, not driven by a negative control first.
- Local timings under-predicted hosted timings by about 2.5x for the mutation floors.

### Patterns Established

- Dispatch a scheduled-only lane on the PR head before merging and record per-step durations.
- Every new checker ships with an in-memory negative control.
- A verdict line names every `not-run` step.

### Key Lessons

1. A lane that has never run on hosted CI is untested, however green the PR lane is.
2. Profile before optimizing CI: one 20,000-line contract module is about half of a serial run.
3. A failed dispatch can write to an owner-gated issue; check what a failure step files before dispatching.

### Cost Observations

- Model mix, session count and billed-token cost were not recorded.
- Exact-head hosted CI stayed near 10 to 13 minutes per PR; the floor lane was the critical path with about 2 minutes of headroom at its worst.

## Milestone: v0.14 — CI Critical Path

**Shipped:** 2026-12-06
**Phases:** 3 | **Plans:** 10

### What Was Built

- A recorded baseline, memoized tier-sweep derivations, a four-module `TierSweepTest` and a pinned 4-leg `--partitions` matrix on `core` and `floor`; median hosted critical path 4:33 against 11:21.

### What Worked

- ADR 0021 ordering (test-only, test-only, `.github`-only) let the CI shape pin accept the partition form before the workflow changed, with no contract edit beside its implementation.
- Measuring before changing: eleven exact-head baselines showed the floor had 5 s of headroom and ruled out a timeout bump as the fix.
- Re-running attempts on the same head gave three after-samples without a code change.

### What Was Inefficient

- Two hosted wall-clock assertions flaked during Phase 15 and were left alone, so a green final head still depended on luck.
- Per-leg logs of 50 to 70 MB made evidence collection slow.
- Phases 16 and 17 shipped without a VALIDATION or SECURITY artifact.

### Patterns Established

- Partition legs are pinned to `1..N` and a matrix job reports one aggregate result to `ci-gate`.
- Record the next bottleneck with its headroom ratio when a stop rule is not triggered.

### Key Lessons

1. A test suite with one dominant module cannot be partitioned until it is split.
2. Wall-clock assertions in tests contradict the deterministic-proxy rule and surface as flakes once load changes.
3. Parallel legs repeat shared setup, so each leg pays the graph build once.

### Cost Observations

- Model mix, session count and billed-token cost were not recorded.
- Exact-head hosted critical path fell from a median 11:21 to 4:33.

## Milestone: v0.15 — Test-Suite Efficiency

**Shipped:** 2026-12-09
**Phases:** 4 | **Plans:** 16

### What Was Built

- Deterministic reductions budgets with failing controls in place of wall-clock assertions in four test files, a memoized `verify_receipt_lines!` (warm `assert_receipt!` 6.60 s to 1.19 s on core), a ranked cost and blind-spot profile, a lint-ready `ci_shape_test`, and a fast `lint` job (Credo error fails in a median 40 s).

### What Worked

- ADR 0021 ordering held again (test-only, test-only, test-only, `.github`-only), so the CI shape pin accepted the `lint` job before the workflow changed.
- Mutation proofs on the memo (constant digest, key without lock digests, unmemoized verifier, cached rejection) showed the adverse controls still reach the real verifier.
- Recording the critical-path result as "no measurable change" kept the milestone honest instead of crediting lint with a saving it did not produce.

### What Was Inefficient

- Phase 20 and 21 SUMMARY files lack `requirements-completed`, and one verification row still read "hosted pending" after the hosted run was cited, so the audit had to reconcile them.
- `mix ci --partitions 4` still runs the lint commands on every core leg, duplicating the new `lint` job for about 37 s of runner time.
- The memo's focused test costs about what the memo saves, so the per-call win did not become a suite wall-time win.

### Patterns Established

- Replace a wall-clock assertion with a reductions budget plus a control that fails when the guarded property is broken.
- Measure a fast-feedback job by time to first failure on a throwaway, unmerged head, and compare the critical path with same-era baselines, not only the previous milestone median.

### Key Lessons

1. A faster feedback job buys earlier failure signals, not a shorter critical path: the slowest partition leg still sets the time.
2. Per-call savings need a suite-level measurement before they are claimed as saved time.
3. Check that each SUMMARY lists the requirements it completed, because the audit's three-source check depends on it.

### Cost Observations

- Model mix, session count and billed-token cost were not recorded.
- Exact-head hosted critical path median 319 s against 273 s for v0.14, inside the 293 to 321 s baseline range.

## Milestone: v0.17 — Canvas Browser Fidelity

**Shipped:** 2026-12-19
**Phases:** 2 | **Plans:** 9 | **Tasks:** 23

### What Was Built

- `ci.yml` recovered 28 lines of headroom (247 → 219) by moving step bodies into four `bin/` scripts, with every job, pin, timeout and contract test unchanged.
- ADR 0011 amended with the pinned `phoenix_test_playwright == 0.19.0` runner, a missing-baseline guard and the `@playwright/test` fallback.
- One digest-pinned `e2e` job in `ci-gate.needs` runs six real-browser proofs on `hosts/vanilla`: fidelity and nonce CSP, containment and a live sibling, link/form navigation interception, the hook ready message and a signed-topic event, and the one-reload `src` observation.
- A runtime-gated nonce CSP wired through the macro's existing `canvas_pipeline` option and one library line that adopts the host nonce on the dead render.
- v0.16's eight `not-run` rows settled in an honest ledger: six `pass` with hosted links, two `not-run` by recorded scope.

### What Worked

- Fanning out three research lenses plus an adversarial pass before planning caught two scope-defining facts the roadmap assumed away: vanilla has no nonce CSP and no registered canvas hook. The plan started corrected.
- The plan checker's two blockers were real (wrong default Scenario, invalid `Socket` literal); the revision loop fixed them before any code was written.
- Driving the hosted run early surfaced the two container gaps (`ImageOS`, `unzip`) as 56–63 s failures rather than late-phase surprises.
- The phase ledger and the final-head receipt made the "code head vs final head" honesty rule concrete instead of aspirational.

### What Was Inefficient

- Two wasted hosted runs on container bootstrap gaps that a local `act` run could not catch (the recorded ARM64/amd64 stop) and that prose could not settle.
- The verification report went stale twice on cross-phase file changes (`ci.yml`), requiring a re-verification and then an explicit override at milestone close.
- The first e2e lane design omitted `bin/verify_vanilla_host`'s env hardening, so a leaked `FABLEBOOK_E2E` could have made the core lane Node-dependent.

### Patterns Established

- A stale verification caused by another phase's deliberate change to a shared file is a cross-phase supersession, recorded as an override with a precise reason — not a reason to re-run a verifier against a file it no longer describes.
- The `e2e` lane is measured as parallel and off the critical path; the partition legs remain the lever.
- Container jobs need `ImageOS` and `unzip` on top of the Playwright image; record both in the ADR rather than rediscovering them.

### Key Lessons

- Research the fixture's real state before accepting a success criterion at face value; two of Phase 24's criteria needed new host wiring to be honestly provable.
- The cheapest honest evidence for "fonts applied" on a fixture with no font files is the configured stack, recorded as such — not a claim of a font-file load.
- Every CI run is an efficiency review: this milestone added the run-review duty to `.planning/VERIFICATION.md` and a durable seed.

### Cost Observations

- Model mix: predominantly sonnet for research, planning, execution and verification; haiku for plan checking.
- Sessions: one autonomous run spanning discuss → plan → execute → verify → audit → complete.
- Notable: the e2e lane added 101–133 s of parallel wall time and no critical-path time.

---

## Cross-Milestone Trends

| Cycle | Outcome | Process change |
|---|---|---|
| v0.1 legacy | Superseded and incomplete; no whole-product ship claim | Preserve all evidence and unfinished acceptance under the numbering reset |
| v0.2 | Selected increment delivered and archived | Sequential bounded milestone; explicit carry-forward gates and immutable delivery facts |
| v0.3 | Selected increment delivered and archived; scoped audit records nonblocking debt | Per-lane source evidence and integration partitions; explicit between-milestone state validation |
| v0.4 | Aggregate rejoin and three bounded evidence phases delivered; wider gate remains open | Measure the true bottleneck, run exact consistency checks before long suites, preserve stale reports, and transition explicitly to between-milestone state |
| v0.5 | Four-key EX-177 supplement delivered and archived; caller closure and wider guard gate remain open | Keep observed provenance machine-readable, separate test compatibility from phase evidence, and close the bounded milestone without advancing scope |
| v0.8 | Fixed Scenario bundle delivered with 5/5 requirements and green exact-head/main CI; wider guard and product gates remain open | Reuse one renderer across Canvas and bundle; use the documented Phoenix attr Contract; keep the output and production boundary local and explicit |
| v0.10 | Shared render seam, rules, generated tests and local Manifest delivered with 6/6 requirements and green exact-head/main CI; wider gates remain open | Tie consumers to compiled Scenario identity, preserve typed evidence gaps, and validate canonical state after archive movement |
| v0.11 | Typed controls and canonical URL state delivered with 4/4 requirements and green exact-head CI; accepted responsive viewport evidence remains unobserved | Automate observable behavior, state visual evidence limits plainly, and reuse exact-tree CI receipts |
| v0.12 | Library bundle task, tokenizer and redaction delivered with 4/4 requirements and green exact-head CI on five PRs; wider selectors and browser capture remain open | Review and security audit before close; fail closed on decoder differentials; measure mutation floors without concurrent load |
| v0.13 | Fresh-host consumer proof delivered with 4/4 requirements and green exact-head CI on three PRs; release-lane smoke and browser render remain `not-run` | Dispatch scheduled-only lanes pre-merge; negative controls for every checker; verdict lines list `not-run` steps |
| v0.14 | Critical path cut from a median 11:21 to 4:33 with 5/5 requirements and every gate kept; two wall-clock test flakes and floor leg 3 headroom remain | Measure before changing, split before partitioning, name the next bottleneck |
| v0.15 | Wall-clock assertions replaced, receipt verification memoized, `lint` job added with 8/8 requirements and every gate kept; critical path unchanged (median 319 s against 273 s, in the baseline range) | Reductions budgets with controls, measure time to first failure on a throwaway head, and claim a saving only from suite-level numbers |
| v0.17 | Canvas browser fidelity proved on hosted CI with one pinned `e2e` lane and v0.16's eight `not-run` rows settled; the lane is parallel and off the critical path, and the install/DX hook follow-up remains | Research the fixture's real state before trusting a criterion, drive the hosted lane early to settle container facts, and record cross-phase verification supersession as an explicit override |

The shared lesson is to keep scope, delivery evidence and unresolved gates explicit. The available CI timings are useful for per-run bottleneck decisions but do not establish a statistically meaningful performance trend.
