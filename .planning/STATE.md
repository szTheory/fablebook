---
gsd_state_version: "1.0"
milestone: v0.18
milestone_name: Chrome Asset Delivery
status: Awaiting next milestone
stopped_at: Phase 26 complete — all phases complete
last_updated: "2026-12-20T16:11:42.721Z"
last_activity: 2026-12-20
last_activity_desc: Milestone v0.18 completed and archived
state_head: 222ed43a09440c63d8ae91887585e237d4f2f3fd
progress:
  total_phases: 2
  completed_phases: 2
  total_plans: 9
  completed_plans: 9
  percent: 100
current_phase: 26
---

# Project State

## Project Reference

See [PROJECT.md](PROJECT.md) (updated 2026-12-19), [ROADMAP.md](ROADMAP.md), and [REQUIREMENTS.md](REQUIREMENTS.md).

**Core value:** Every real state of a Phoenix LiveView UI, from primitive to full screen, visible, verified and explainable to humans and LLMs, built to a quality bar that is never lowered.
**Current focus:** Phase 26 — Host consumption and browser proof

## Current Position

Phase: Milestone v0.18 complete
Plan: —
Status: Awaiting next milestone
Last activity: 2026-12-20 — Milestone v0.18 completed and archived

## Performance Metrics

Phase 25 delivered 5/5 plans across 4 waves in three PRs (#177 test-only, #178 implementation, #179 review fixes), each with a green hosted exact-head CI run. Per-plan durations below; prior milestone velocity remains in [MILESTONES.md](MILESTONES.md).
**Per-Plan Metrics:**

| Plan | Duration | Tasks | Files |
|------|----------|-------|-------|
| Phase 25 P01 | 3 | 2 tasks | 3 files |
| Phase 25 P02 | 3min | 2 tasks | 2 files |
| Phase 25 P03 | 3min | 2 tasks | 5 files |
| Phase 25 P04 | 15 | 3 tasks | 10 files |
| Phase 25 P05 | 8min | 2 tasks | 3 files |
| Phase 26 P01 | 19min | 3 tasks | 14 files |
| Phase 26 P02 | 13min | 3 tasks | 8 files |
| Phase 26 P03 | 9min | 3 tasks | 5 files |
| Phase 26 P04 | 12min | 3 tasks | 7 files |

## Accumulated Context

### Decisions

- v0.18 is bounded to two phases and about five plans each; v0.19 is fixed by owner direction as the Logistify Showcase and Design Canon (INT-20261219-05).
- No new runtime dependency: the operator's chrome CSS is hand-authored plain CSS, so the first cut commits authored CSS/JS with a source/committed drift check and amends ADR 0005's build clause instead of adding `tailwind`/`esbuild` (ADR 0018, `bin/verify_root_dependency_boundary`, `dependency_budget_test.exs`).
- The `tarball_test` change is its own test-only PR; the asset and package implementation lands in separate PRs (ADR 0021).
- The stylesheet is served from a digest-addressed route/link, not an inline `<style>`, so `test/contract/style_attr_test.exs` stays unchanged and is not evaded.
- The existing `e2e` lane carries the browser proof; no new CI job is added, `ci.yml` stays at 239/250 lines, and the setup action stays at its 60-line cap.
- ASSET-08 is `pass` only with a real browser capture of computed chrome styles, mounted hooks and empty console/page errors; server-side asset presence alone is not that claim (ADR 0010).
- [Phase 25]: ADR 0005 records authored assets/ copied byte-for-byte to priv/static with a drift test and no build tool; ADR 0003 records the digest-addressed placement-CSS link; ADR 0019 records the window.FablebookHooks notice.
- [Phase 25]: The tarball allowlist is gated on mix.exs package files:, not file existence, so the sequencing test is green before the shipped assets exist and strict once listed.
- [Phase 25]: ASSET-01 and ASSET-04 stay Pending in REQUIREMENTS.md: plan 25-02 prepares their contract tests and plan 25-04 ships the assets, digest routes and nonce tags that satisfy them.
- [Phase 25]: Scope the focus-visible re-expression under .ui-catalog only so .canvas-document's first occurrence stays in the chrome block and rule order is preserved
- [Phase 25]: Use :where() for the scoped base re-expressions so their specificity stays at or below the existing chrome selectors
- [Phase 25]: Fablebook.Assets compares the path digest to the compile-time MD5 and returns 404 on mismatch; an immutable URL never serves different bytes
- [Phase 25]: The configured nonce assign key travels in the live_session session and render reads assigns[assigns.csp_nonce_assign_key], so a host key such as :my_nonce works end to end
- [Phase 25]: The shipped script stays classic (no defer, async or module type) so window.FablebookHooks exists before the host's deferred app.js; Phase 26 owns the browser proof
- [Phase 25]: Validate csp_nonce_assign_key as a literal atom rejecting nil/true/false before NimbleOptions, then thread the configured key into both catalog and canvas session MFAs
- [Phase 26]: Restore search on the shipped fablebook:canvas message; the four canvas recorders derive it from event.source.location.search with a data.search fallback
- [Phase 26]: Prove the Journey hook through an env-gated Plug session fixture plus a hand-wired live_session, not a new library router option or Book key
- [Phase 26]: Fablebook.Assets opts the public JS bundle out of Plug.CSRFProtection's cross-origin-JS guard so the browser's own <script src> loads
- [Phase 26]: Operator keeps its hand-wired live_session and duplicates the four session keys rather than calling the @doc false Fablebook.Router.__session__/4.
- [Phase 26]: The shipped stylesheet serves the operator chrome; the host stylesheet keeps only base, preview, error-page and reduced-motion rules.
- [Phase 26]: The ASSET-07 drift guard is a new test/contract file with a seeded negative control; no existing contract test is edited.
- [Phase 26]: README documents the shipped path with prose plus one javascript fence; no new elixir fence, so install_docs_test's fence/citation contract stays valid.
- [Phase 26]: The docs drift test compares the README javascript-fence merge line to the vanilla app.js line and leaves the router-fence comparison to install_docs_test.
- [Phase 26]: ADR 0005 splits the option list into implemented and deferred sets; ADR 0020 records a dated Phase 26 amendment; no new ADR and no gate change.
- [Phase 26]: Mount the long-name fixture through a test-gated VanillaWeb.LongNamesRouter forwarded at /; the fablebook macro hardcodes live_session names and cannot be mounted twice in one router.
- [Phase 26]: The four Phase 26 backstops are proved by computed-geometry browser assertions and direct BookLive/Canvas renders, with no screenshot, sleep or new CI job.

### Pending Todos

None yet.

### Blockers and concerns

- `hosts/vanilla` and `hosts/operator` still carry hand-written hook copies and their own chrome CSS; Phase 26 must remove the copies, load the shipped stylesheet and register `window.FablebookHooks`.
- The operator hook copy lacks Phase 24's navigation interception; the shipped bundle is now the source of truth and Phase 26 must consume it.
- The mobile Browse/Attrs disclosure JS is host-only today; the UI review records it as the highest-priority Phase 26 warning because a package-only host cannot open the mobile inspector.
- The tarball test derives its expected asset set from `mix.exs` `files:`; hardening it to assert the two paths unconditionally is a test-only follow-up under ADR 0021, currently backstopped by `bin/verify_root_dependency_boundary`.

## Deferred Items

Items acknowledged at earlier closes and carried forward; full records are in the milestone archives.

| Category | Item | Status | Deferred At | Milestone |
|----------|------|--------|-------------|-----------|
| verification_gaps | Phase 04 / 04-VERIFICATION-GAPS-FOUND.md | stale historical report; verdict preserved | 2026-11-19 | v0.4 |
| deferred_items | floor lock advisories (`phoenix_live_view` 1.2.9; `plug` 1.20.3) | open; acknowledged | 2026-12-01 | v0.8 |
| deferred_items | local `act` concurrency limitation | deferred; no-retry stop | 2026-11-13 | v0.3 |
| seeds | SEED-261125-rga | dormant; acknowledged | 2026-11-26 | v0.7 |

## Session Continuity

Last session: 2026-12-20T15:49:15.563Z
Stopped at: Phase 26 complete — all phases complete
Resume file: None

## Operator Next Steps

- Start the next milestone with /gsd-new-milestone
