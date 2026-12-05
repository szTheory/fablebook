defmodule Fablebook.DebuggerSettingsMemoTest do
  use ExUnit.Case, async: false

  alias Fablebook.Test.{DebuggerSettings, Memo}

  @evidence %{lane: %{name: "core"}, lock_sha256: "lock"}

  defp table_size, do: :ets.info(Memo, :size)

  defp records_without_core_roots do
    loaded = DebuggerSettings.load_delegation!()

    rows = Enum.reject(loaded.records, &(&1["t"] == "root" and &1["lane"] == "core"))
    assert length(rows) < length(loaded.records)

    %{delegation_records: rows, delegation_metadata: loaded.metadata}
  end

  defp assert_rejected_every_time(call, message) do
    before = table_size()
    assert is_integer(before)

    for _ <- 1..2 do
      error = assert_raise ExUnit.AssertionError, call
      assert Exception.message(error) =~ message
    end

    assert table_size() == before
  end

  test "a graph from the wrong lane is rejected on every call and never cached" do
    wrong_lane = %{lane: %{name: "floor"}}

    assert_rejected_every_time(
      fn -> DebuggerSettings.assert_remainder_inventory!(wrong_lane, @evidence, %{}) end,
      "use matching exact lane evidence"
    )

    assert_rejected_every_time(
      fn ->
        DebuggerSettings.assert_function_dispositions!(wrong_lane, @evidence, %{}, :callbacks)
      end,
      "use matching exact lane evidence"
    )
  end

  test "records with omitted roots are rejected on every call and never cached" do
    records = records_without_core_roots()
    wrong_lane = %{lane: %{name: "floor"}}

    assert_rejected_every_time(
      fn -> DebuggerSettings.assert_remainder_inventory!(wrong_lane, @evidence, records) end,
      "effective delegation counts differ from adopted metadata"
    )

    assert_rejected_every_time(
      fn -> DebuggerSettings.assert_ownership!(wrong_lane, @evidence, records) end,
      "effective delegation omitted or added typed identities"
    )
  end

  test "omitting a root row from the real delegation records changes the cache key" do
    loaded = DebuggerSettings.load_delegation!()
    altered = records_without_core_roots()
    graph = %{lane: %{name: "core"}}

    baseline =
      Memo.fingerprint(
        "core",
        graph,
        @evidence,
        %{delegation_records: loaded.records, delegation_metadata: loaded.metadata},
        loaded.sha256
      )

    refute baseline == Memo.fingerprint("core", graph, @evidence, altered, loaded.sha256)
  end
end
