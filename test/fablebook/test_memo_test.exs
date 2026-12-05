defmodule Fablebook.TestMemoTest do
  use ExUnit.Case, async: false

  alias Fablebook.Test.Memo

  defmodule Boxed do
    defstruct [:a]
  end

  defp counted(counter, value) do
    fn ->
      :counters.add(counter, 1, 1)
      value
    end
  end

  defp runs(counter), do: :counters.get(counter, 1)

  defp graph do
    %{
      inspected: [{A, :f, 1}, {A, :g, 1}],
      exported: [{A, :f, 1}, {A, :g, 1}],
      receipt_lines: ["one", "two"],
      lock_sha256: "lock"
    }
  end

  defp evidence do
    %{
      lane: %{name: "core"},
      lock_sha256: "lock",
      installed: %{phoenix: "1.8.16"},
      otp_inventory: %{otp: "29"},
      archive_root: "/tmp/one"
    }
  end

  defp records, do: %{delegation_records: [{A, :f, 1}, {A, :g, 1}, {B, :h, 0}]}

  defp baseline_args, do: {"core", graph(), evidence(), records(), "delegation"}

  defp key({lane, graph, evidence, records, extra}),
    do: {:memo_test, Memo.fingerprint(lane, graph, evidence, records, extra)}

  defp derive(counter, args, value), do: Memo.fetch(key(args), counted(counter, value))

  test "an equal key returns the stored value and runs the derivation once" do
    counter = :counters.new(1, [])
    key = {:memo_test, :hit, Memo.fingerprint("core", %{a: 1}, %{b: 2}, %{c: 3}, "d")}

    first = Memo.fetch(key, counted(counter, :result))
    second = Memo.fetch(key, counted(counter, :other))

    assert first == :result
    assert second == :result
    assert runs(counter) == 1
  end

  test "every altered key dimension recomputes instead of reusing the baseline" do
    counter = :counters.new(1, [])
    {lane, graph, evidence, records, extra} = baseline_args()

    assert derive(counter, baseline_args(), :baseline) == :baseline
    assert derive(counter, baseline_args(), :unused) == :baseline
    assert runs(counter) == 1

    altered = [
      {lane, Map.update!(graph, :inspected, &tl/1), evidence, records, extra},
      {lane, Map.update!(graph, :exported, &tl/1), evidence, records, extra},
      {"floor", graph, evidence, records, extra},
      {lane, graph, evidence, Map.update!(records, :delegation_records, &tl/1), extra},
      {lane, graph, evidence, Map.update!(records, :delegation_records, &[hd(&1) | &1]), extra},
      {lane, Map.put(graph, :receipt_lines, ["one"]), evidence, records, extra},
      {lane, graph, evidence, records, "other delegation"},
      {lane, graph, put_in(evidence, [:installed, :phoenix], "1.8.9"), records, extra},
      {lane, graph, put_in(evidence, [:otp_inventory, :otp], "27"), records, extra}
    ]

    for {args, index} <- Enum.with_index(altered, 1) do
      assert derive(counter, args, {:altered, index}) == {:altered, index}
      assert derive(counter, baseline_args(), :unused) == :baseline
    end

    assert runs(counter) == 1 + length(altered)
  end

  test "evidence differing only in archive_root shares a key and no other field is dropped" do
    {lane, graph, evidence, records, extra} = baseline_args()
    moved = %{evidence | archive_root: "/tmp/two"}

    assert Memo.fingerprint(lane, graph, evidence, records, extra) ==
             Memo.fingerprint(lane, graph, moved, records, extra)

    assert Map.keys(Map.delete(evidence, :archive_root)) ==
             Map.keys(evidence) -- [:archive_root]

    refute Memo.fingerprint(lane, graph, evidence, records, extra) ==
             Memo.fingerprint(lane, graph, %{evidence | lock_sha256: "other"}, records, extra)
  end

  test "a derivation that raises stores nothing and raises again" do
    counter = :counters.new(1, [])
    key = {:memo_test, :raise}

    failing = fn ->
      :counters.add(counter, 1, 1)
      raise "boom"
    end

    assert_raise RuntimeError, "boom", fn -> Memo.fetch(key, failing) end
    assert_raise RuntimeError, "boom", fn -> Memo.fetch(key, failing) end
    assert runs(counter) == 2

    assert Memo.fetch(key, counted(counter, :recovered)) == :recovered
    assert Memo.fetch(key, counted(counter, :unused)) == :recovered
    assert runs(counter) == 3
  end

  test "with the table absent the derivation runs uncached" do
    counter = :counters.new(1, [])
    key = {:memo_test, :absent}
    :ets.rename(Memo, :fablebook_test_memo_parked)
    on_exit(fn -> :ets.rename(:fablebook_test_memo_parked, Memo) end)

    assert Memo.fetch(key, counted(counter, :value)) == :value
    assert Memo.fetch(key, counted(counter, :value)) == :value
    assert runs(counter) == 2
    assert :ets.whereis(Memo) == :undefined
    assert_raise RuntimeError, "boom", fn -> Memo.fetch(key, fn -> raise "boom" end) end
  end

  test "a caller modifying a returned value does not change the stored one" do
    key = {:memo_test, :immutable}
    stored = Memo.fetch(key, fn -> %{rows: [1, 2, 3]} end)
    _modified = Map.put(stored, :rows, [])

    assert Memo.fetch(key, fn -> flunk("derivation must not rerun") end) == %{rows: [1, 2, 3]}
  end

  test "digest ignores insertion order, sees value changes and hashes structs whole" do
    one = Map.new([{:a, 1}, {:b, 2}, {:c, 3}])
    two = Map.new([{:c, 3}, {:b, 2}, {:a, 1}])

    assert Memo.digest(one) == Memo.digest(two)
    refute Memo.digest(one) == Memo.digest(%{one | a: 9})
    assert byte_size(Memo.digest(one)) == 32

    struct = %Boxed{a: 1}

    assert Memo.digest(struct) ==
             :crypto.hash(:sha256, :erlang.term_to_binary(struct, [:deterministic]))

    refute Memo.digest(struct) == Memo.digest(%{a: 1})
  end
end
