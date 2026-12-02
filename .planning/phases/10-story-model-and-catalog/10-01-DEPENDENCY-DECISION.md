# Plan 10-01 dependency decision

**Decision:** Authorized by the owner on 2026-12-01 in this conversation.

**Scope:** Add LazyHTML as an operator-host test-only dependency so the reload tracer can use Phoenix's documented LiveView test client. Update `hosts/operator/mix.exs`, `hosts/operator/mix.lock` (core), and a dedicated `hosts/operator/mix.floor.lock` (floor). Do not update either root library lock or add a runtime dependency to Fablebook.

The approved constraint is `{:lazy_html, "~> 0.1.0", only: :test}` in the shared operator-host dependencies. Resolve `hosts/operator/mix.lock` with the core toolchain. Create `hosts/operator/mix.floor.lock` by resolving the host project against the unchanged root floor pins plus LazyHTML's required test dependency closure, and select it only when `FABLEBOOK_FLOOR=1`. Record exact versions and review each lock diff for changes outside LazyHTML's required closure. The selected package must compile under both the core and floor test toolchains before the reload tracer uses it.

The host-specific floor lock keeps the repository's root `mix.floor.lock` byte-for-byte equal to `origin/main`. This preserves both `bin/verify_operator_host_prod`'s root-lock comparison and the archived floor digest checked by `test/contract/sweep_evidence_lock_test.exs`.

## Evidence and reason

Both locked host lanes returned the signed Book page, then stopped in `Phoenix.LiveViewTest.live(conn)` before returning a connected view because LiveView's test DOM requires the optional LazyHTML package. The previous signed `Phoenix.ChannelTest.join/4` route also failed during socket retrieval. Those bounded attempts are preserved in the [initial stop receipt](10-01-INITIAL-STOP-SUMMARY.md) and [public client probe receipt](10-01-PUBLIC-LIVE-PROBE.md); they remain historical evidence and are not rewritten.

The pinned LiveView 1.2.9 implementation calls `DOM.ensure_loaded!/0` before starting its test client, confirming why the missing optional parser blocked the public route. Its `live/1` contract spawns a connected LiveView, returns a public `%Phoenix.LiveViewTest.View{}` with the running LiveView PID, and its public `render_patch/2` API sends `push_patch` through that held view. LazyHTML v0.1.13 declares Elixir `~> 1.15`, which includes the project's floor and core Elixir lanes. These facts justify trying the documented API after the explicitly authorized test dependency change; actual compatibility still must be demonstrated in both locked environments.

- [Pinned LiveView 1.2.9 test client source](https://github.com/phoenixframework/phoenix_live_view/blob/v1.2.9/lib/phoenix_live_view/test/live_view_test.ex)
- [LazyHTML v0.1.13 project requirements](https://github.com/dashbitco/lazy_html/blob/v0.1.13/mix.exs)
- [Operator host test-client dependency decision](../../../docs/adr/0028-operator-liveview-test-client.md)

## Execution boundary

The existing acceptance criteria stay unchanged: retain the same connected LiveView process and selected URL through real addition, no-op, rejected compile and deletion; publish exactly one refresh only after a changed, fully validated compile; observe none for no-op, failed compile, rejected validation or withheld completion. Run the listener-free floor check against `hosts/operator/mix.floor.lock` and the core check against `hosts/operator/mix.lock`. Keep both root locks and their archived evidence unchanged. Do not edit product source until that gate passes. If dependency resolution or compatibility changes anything beyond this test-only scope, stop and report the concrete diff. If the documented client still cannot reach the reload assertion, stop before Plan 10-01-02 or any dependent plan and record the failed gate for a new owner decision.
