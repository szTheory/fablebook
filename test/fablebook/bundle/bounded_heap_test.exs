defmodule Fablebook.Bundle.BoundedHeapTest do
  use ExUnit.Case, async: true

  alias Fablebook.Bundle.Bounded

  @cap 100_000
  @timeout 2_000

  test "a small allocation completes under the heap cap" do
    assert {:ok, 10} =
             Bounded.run(fn -> length(Enum.to_list(1..10)) end, @timeout, max_heap_words: @cap)
  end

  test "an allocation past the cap is reported as heap_exceeded and the child is gone" do
    test = self()

    fun = fn ->
      send(test, {:child, self()})
      length(Enum.to_list(1..2_000_000))
    end

    assert {:error, :heap_exceeded} = Bounded.run(fun, @timeout, max_heap_words: @cap)
    assert_received {:child, pid}
    refute Process.alive?(pid)
  end

  test "a sleeper is still reported as a timeout with the cap set" do
    assert {:error, :timeout} =
             Bounded.run(fn -> Process.sleep(5_000) end, 20, max_heap_words: @cap)
  end

  test "raise, throw and exit stay exit results with the cap set" do
    for fun <- [fn -> raise "boom" end, fn -> throw(:boom) end, fn -> exit(:boom) end] do
      assert {:error, {:exit, _}} = Bounded.run(fun, @timeout, max_heap_words: @cap)
    end
  end

  test "without the option a killed child is an exit result, not a memory result" do
    assert {:error, {:exit, :killed}} =
             Bounded.run(fn -> Process.exit(self(), :kill) end, @timeout)
  end
end
