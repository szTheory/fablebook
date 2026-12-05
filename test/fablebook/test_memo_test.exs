defmodule Fablebook.TestMemoTest do
  use ExUnit.Case, async: false

  alias Fablebook.Test.Memo

  defp counted(counter, value) do
    fn ->
      :counters.add(counter, 1, 1)
      value
    end
  end

  test "an equal key returns the stored value and runs the derivation once" do
    counter = :counters.new(1, [])
    key = {:memo_test, :hit, Memo.fingerprint("core", %{a: 1}, %{b: 2}, %{c: 3}, "d")}

    first = Memo.fetch(key, counted(counter, :result))
    second = Memo.fetch(key, counted(counter, :other))

    assert first == :result
    assert second == :result
    assert :counters.get(counter, 1) == 1
  end
end
