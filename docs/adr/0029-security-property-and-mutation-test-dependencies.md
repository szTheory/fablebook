# 0029. Keep security property and mutation tooling test-only

**Status:** Accepted for Phase 12 Plan 12-04 · 2026-12-04 · **Cites:** ADR 0014, ADR 0018, Phase 12 SEC-01

## Context

Phase 12 SEC-01 requires generated hostile-input coverage through the real URL and control boundaries, plus mutation evidence that the `Controls.Cast` and `URLState` guards are protected. The repository already names StreamData for property testing and Muex for scoped mutation testing, but neither package is a direct dependency of the core project. The phase plan requires both tools while keeping the production dependency closure unchanged.

## Decision

- Add `stream_data` as `{:stream_data, "~> 1.4", only: :test, runtime: false}` for generated input properties.
- Add Muex as `{:muex, "== 0.13.1", only: :test, runtime: false}` for the independently thresholded Cast and URLState mutation runs.
- Lock each test dependency in both core lockfiles. Do not add direct Jason or any production/runtime dependency.
- Keep Muex execution in the existing weekly schedule, manual dispatch, and release-please nightly paths only. A floor breach fails those runs and does not add work to ordinary pull requests.

## Alternatives considered

- **Handwritten random generators:** rejected because StreamData is already the project's chosen property-testing tool in ADR 0014, and deterministic seeded generation provides broader input coverage with less local generator code.
- **Run mutation tests on every pull request:** rejected because mutation analysis is slower than the focused regression suite and ADR 0014 assigns it to scheduled/manual/release validation.
- **Add either tool to production dependencies:** rejected because both are test tools and the controls feature must not change the adopter runtime closure.

## Reversal trigger

Remove these dependencies and their lock entries if SEC-01 no longer uses generated hostile-input properties or scoped mutation floors, after updating ADR 0014 and the active phase evidence.

## Evidence

- [ADR 0014: Testing strategy](0014-testing-strategy.md)
- [ADR 0018: Dependency budget](0018-dependency-budget.md)
- [StreamData 1.4 package metadata](https://hex.pm/packages/stream_data/versions)
- [Muex documentation](https://hexdocs.pm/muex/readme.html)
