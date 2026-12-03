# 0028. Isolate the operator host's LiveView test client dependency

**Status:** Accepted for Phase 10 Plan 10-01 · 2026-12-01 · **Cites:** ADR 0018, owner authorization in `.planning/phases/10-story-model-and-catalog/10-01-DEPENDENCY-DECISION.md`

## Context

The Phase 10 reload regression must keep one real LiveView connected while compiled Story modules are added and removed. The pinned Phoenix LiveView test client is the supported way to establish that connection from `Phoenix.ConnTest` and exercise public patches. Its DOM parser checks for the optional LazyHTML package before returning the connected view. The existing root library lockfiles are independently guarded: the operator production verifier requires them to match `origin/main`, and the archived floor-evidence contract checks the root floor lock's exact digest.

The owner authorized adding LazyHTML as a test-only dependency for `hosts/operator` and updating the host's core and floor locks for this client. This is a host test concern; the Fablebook library does not need a runtime parser dependency.

## Decision

- Add `{:lazy_html, "~> 0.1.0", only: :test}` to the shared dependencies of `hosts/operator`.
- Keep `hosts/operator/mix.lock` as the core host lock and add `hosts/operator/mix.floor.lock` as the host-specific floor lock. Seed the floor resolution from the root floor pins and add only the dependency closure needed for this test client.
- When `FABLEBOOK_FLOOR=1`, select `hosts/operator/mix.floor.lock`; otherwise select `hosts/operator/mix.lock`.
- Keep root `mix.lock` and `mix.floor.lock` byte-for-byte unchanged. Do not change Fablebook runtime dependencies or use the DOM parser from product code.
- Compile and exercise the test client under both locked toolchains before relying on it for the reload gate. Preserve the Phoenix and LiveView lane versions.

## Alternatives considered

- **Use the documented `Phoenix.ChannelTest.join/4` helper without LazyHTML:** rejected because the pinned helper's socket lookup calls a handler the LiveView channel does not implement and terminates the joined process.
- **Change the root floor lock:** rejected because it invalidates the archived exact floor identity and makes the production verifier fail. A host-specific floor lock gives the operator test its needed package while retaining the delivered root evidence.
- **Add LazyHTML to Fablebook runtime dependencies:** rejected because only the test client needs the parser; the library's runtime closure stays unchanged.

## Reversal trigger

Remove the operator-only test dependency and its host floor lock if the reload test stops using Phoenix's DOM-based LiveView test client or if a supported dependency-free client becomes available. Revisit this ADR before adding LazyHTML to any adopter or runtime dependency set.

## Evidence

- [Pinned Phoenix LiveView 1.2.9 test client](https://github.com/phoenixframework/phoenix_live_view/blob/v1.2.9/lib/phoenix_live_view/test/live_view_test.ex)
- [LazyHTML v0.1.13 project metadata](https://github.com/dashbitco/lazy_html/blob/v0.1.13/mix.exs)
- [Operator production lock verifier](../../bin/verify_operator_host_prod)
- [Archived floor lock identity contract](../../test/contract/sweep_evidence_lock_test.exs)
