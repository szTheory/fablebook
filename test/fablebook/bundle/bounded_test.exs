defmodule Fablebook.Bundle.BoundedTest do
  use ExUnit.Case, async: false

  alias Fablebook.Bundle.Bounded

  defp snapshot do
    %{
      processes: :erlang.system_info(:process_count),
      registered: Enum.sort(Process.registered()),
      links: Process.info(self(), :links),
      monitors: Process.info(self(), :monitors),
      messages: Process.info(self(), :messages)
    }
  end

  defp settle(%{processes: processes} = before) do
    wait_for_processes(processes, 100)
    assert snapshot() == before
  end

  defp wait_for_processes(_processes, 0), do: :ok

  defp wait_for_processes(processes, attempts) do
    if :erlang.system_info(:process_count) > processes do
      Process.sleep(10)
      wait_for_processes(processes, attempts - 1)
    end
  end

  defp parent_child(fun) do
    test = self()

    fn ->
      send(test, {:child, self()})
      fun.()
    end
  end

  test "a result is returned as ok" do
    before = snapshot()
    assert {:ok, 3} = Bounded.run(fn -> 1 + 2 end, 500)
    settle(before)
  end

  test "a raise is reported without the exception message" do
    before = snapshot()

    assert {:error, {:exit, {:raised, RuntimeError}}} =
             Bounded.run(fn -> raise "secret detail" end, 500)

    settle(before)
  end

  test "a throw is reported as an exit" do
    before = snapshot()
    assert {:error, {:exit, :throw}} = Bounded.run(fn -> throw(:value) end, 500)
    settle(before)
  end

  test "an exit is reported as an exit" do
    before = snapshot()
    assert {:error, {:exit, :exit}} = Bounded.run(fn -> exit(:gone) end, 500)
    settle(before)
  end

  test "a killed child is reported through the monitor" do
    before = snapshot()
    assert {:error, {:exit, :killed}} = Bounded.run(fn -> Process.exit(self(), :kill) end, 500)
    settle(before)
  end

  test "a child that never returns is killed on timeout and leaves nothing behind" do
    before = snapshot()

    assert {:error, :timeout} = Bounded.run(parent_child(fn -> Process.sleep(:infinity) end), 50)

    assert_received {:child, pid}
    refute Process.alive?(pid)
    settle(before)
  end

  test "a child that links, registers a name and then hangs is still cleaned up" do
    before = snapshot()

    hang = fn ->
      Process.register(self(), :fablebook_bounded_test_probe)
      Process.sleep(:infinity)
    end

    assert {:error, :timeout} = Bounded.run(hang, 50)
    settle(before)
  end

  test "the caller is not linked to the child and survives a child exit" do
    {:links, links} = Process.info(self(), :links)
    assert {:error, {:exit, _}} = Bounded.run(fn -> exit(:boom) end, 500)
    assert {:links, ^links} = Process.info(self(), :links)
  end

  test "a late result after the timeout does not reach the mailbox" do
    assert {:error, :timeout} = Bounded.run(fn -> Process.sleep(200) end, 20)
    Process.sleep(300)
    assert {:messages, []} = Process.info(self(), :messages)
  end

  test "a non-positive timeout is rejected" do
    assert_raise FunctionClauseError, fn -> Bounded.run(fn -> :ok end, 0) end
  end
end
