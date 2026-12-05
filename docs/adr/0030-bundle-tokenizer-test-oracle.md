# 0030. Test-only HTML oracle for the library bundle tokenizer

**Status:** Accepted for Phase 13 Plan 13-01 · 2026-12-04 · **Cites:** ADR 0004, ADR 0005, ADR 0010, ADR 0018, ADR 0028, ADR 0029, INT-20261204-09, LLM-04, SEC-04

## Context

Phase 13 moves the Scenario bundle into the library. The bundle sanitizer needs an HTML tokenizer that works in an adopter's development environment, where no HTML parser is loaded and Floki is banned. ADR 0018 already lists a vendored tokenizer as the answer (Q20). A hand-written tokenizer needs a trusted reference to check it against, and `lazy_html` is the parser Phoenix LiveView itself uses in tests.

The `lazy_html` package is already locked and built for `hosts/operator` (ADR 0028). The root project does not lock it, so the oracle property cannot run in root `mix test` today.

## Decision

- Add `lazy_html` to the root project as `only: :test, runtime: false` and lock the four packages it needs (`cc_precompiler`, `elixir_make`, `fine`, `lazy_html`) in both root lockfiles. It is oracle use only: never a runtime, adopter or dev dependency, and never called from `lib/`.
- This supersedes the ADR 0028 sentence that kept the root lockfiles byte-for-byte unchanged. The ADR 0028 clause about revisiting before adding LazyHTML to any adopter or runtime dependency set stays in force and is not triggered, because this addition is root test-only.
- Q20 is answered yes: `Fablebook.HTML.Tokenizer` is original vendored code (`@moduledoc false`, no licence notice needed), policy-free, and replaces the v0.8 regular-expression splitter rather than coexisting with it.
- Reading of ADR 0005 "Processes: zero": a transient, unlinked, monitored process started inside a development and test only Mix task to bound render and hook time is not a host process. It is never started in a production build and leaves no registered name.
- The public surfaces fixed by the owner-approved decisions in `13-CONTEXT.md` are one-way and are not re-opened here: under "Redaction and containment", the `redact:` hook signature, context shape and `[redacted:<rule>]` marker; under "Library architecture", the `Fablebook.Bundle` behaviour with optional callbacks `enrich/1` and `root/0`, and the `fablebook.bundle/1` frozen fields. Redaction is carried by the Book `redact:` option as a `{Module, :function}`, which `13-CONTEXT.md` also decides.

### Departures from the discuss output

Both are recorded in `13-CONTEXT.md` under "Planning-time amendments" and in `13-RESEARCH.md` Planning-Time Resolutions 1 and 2.

- **No `redact/1` behaviour callback.** The optional `redact/1` callback listed under Library architecture is dropped. Redaction is carried only by the Book option `bundle: [redact: {Module, :function}]` with the locked 2-arity hook. A callback with an undefined input and a second configuration path for one capability would be a second one-way public surface. The behaviour keeps `enrich/1` and `root/0` only.
- **Selector is at least three segments.** The first segment is the Book id, the last is the Scenario id, and the middle segments rejoined with `/` are the Story id. Story ids can contain a slash, so an exactly-three rule would make those Scenarios unselectable. Every exactly-three selector behaves as first decided.

## Alternatives considered

- **A hand-written second reference parser:** rejected. A second parser needs its own oracle.
- **Run the oracle only from `hosts/operator/test`:** kept as the fallback, rejected as primary because the oracle property would not run in root `mix test`.
- **An optional `lazy_html` gateway in `lib/`:** rejected by Q20 and ADR 0018, because it silently degrades where the package is absent.

## Reversal trigger

If lock churn proves unacceptable or the oracle is no longer used, remove the dependency and its lock lines, and move the oracle property to `hosts/operator/test`.

## Evidence

- [ADR 0010: LLM context bundle](0010-llm-context-bundle.md)
- [ADR 0018: Dependency budget](0018-dependency-budget.md)
- [ADR 0028: Operator LiveView test client](0028-operator-liveview-test-client.md)
- [ADR 0029: Security property and mutation test dependencies](0029-security-property-and-mutation-test-dependencies.md)
- [lazy_html on Hex](https://hex.pm/packages/lazy_html)
- `.planning/phases/13-library-scenario-bundle/13-CONTEXT.md`
