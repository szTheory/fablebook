# Public connected-mount probe — December 1, 2026

**Halted before connected mount.** The documented `Phoenix.LiveViewTest.live(conn)` raised the same missing test dependency error on both pinned lanes. The signed initial GET worked. Neither call returned a view handle, so a route patch, Story edit, recompile and connected refresh could not be observed. Plan 10-01 and its dependents remain blocked at the time of this receipt. [Original channel probe](10-01-INITIAL-STOP-SUMMARY.md)

## Evidence

The one approved transport candidate ran once per lane. Each temporary project had its own copy of the operator host, Fablebook library, existing locked dependency sources and build output. The test checked the loaded versions, lock filename and `server: false`, then made the real in-process endpoint request:

```elixir
conn = get(build_conn(), "/admin/dev/fablebook/book/operator")
html = html_response(conn, 200)
assert html =~ ~r/data-phx-session="[^"]+"/
assert html =~ ~r/data-phx-static="[^"]+"/
assert html =~ "A failed shipment"
{:ok, view, _html} = live(conn)
```

| Lane | Elixir / OTP | Phoenix / LiveView | Lock | Result |
| --- | --- | --- | --- | --- |
| Core | 1.20.4 / 29 | 1.8.17 / 1.2.14 | Operator `mix.lock` | Signed HTTP 200, LazyHTML absent, `live(conn)` raised, exit 2 |
| Floor | 1.18.5 / 27 | 1.8.17 / 1.2.9 | `mix.floor.lock` | Signed HTTP 200, LazyHTML absent, `live(conn)` raised, exit 2 |

Both ExUnit processes emitted this exception at `live(conn)`:

```text
** (RuntimeError) Phoenix LiveView requires lazy_html as a test dependency.
Please add to your mix.exs:

{:lazy_html, ">= 0.1.0", only: :test}
```

Both stack traces identified `Phoenix.LiveViewTest.DOM.ensure_loaded!/0` at `test/dom.ex:15` and `Phoenix.LiveViewTest.connect_from_static_token/3` at `test/live_view_test.ex:374` inside the loaded LiveView library. Each command ran `asdf exec mix test test/public_mount_test.exs --warnings-as-errors` from its isolated host with `MIX_ENV=test` and the existing Hex installation. Core used the root toolchain pins with `FABLEBOOK_FLOOR` unset. Floor used `FABLEBOOK_FLOOR=1`, Elixir `1.18.5-otp-27` and Erlang `27.3.4.9`.

The experiment used `phase/10-story-model-and-catalog` at `86871722d2a308d15939a19cf44d0560cc9ba1b2`. Remote main was `4c4222648c8eb3e74ce35111cefcd205d00445d5`, an ancestor with identical operator and library source. Both test VMs exited, the temporary parent directory was removed, and each copied lock matched the original. No HTTP listener, dependency install, private API, product edit or second transport was used.

The owner decides whether a separately scoped test-only dependency and associated lock changes are acceptable before another connected-mount attempt. That decision would enable testing the public transport. A successful reload would still need its own evidence.
