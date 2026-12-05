defmodule Fablebook.Bundle.Bounded do
  @moduledoc false

  @spec run((-> term()), pos_integer()) ::
          {:ok, term()} | {:error, :timeout} | {:error, {:exit, term()}}
  def run(fun, timeout_ms)
      when is_function(fun, 0) and is_integer(timeout_ms) and timeout_ms > 0 do
    parent = self()
    ref = make_ref()

    {pid, monitor} = spawn_monitor(fn -> send(parent, {ref, guarded(fun)}) end)

    receive do
      {^ref, {:ok, _value} = ok} ->
        Process.demonitor(monitor, [:flush])
        ok

      {^ref, {:exit, reason}} ->
        Process.demonitor(monitor, [:flush])
        {:error, {:exit, reason}}

      {:DOWN, ^monitor, :process, ^pid, reason} ->
        {:error, {:exit, reason}}
    after
      timeout_ms ->
        Process.exit(pid, :kill)
        Process.demonitor(monitor, [:flush])
        flush(ref)
        {:error, :timeout}
    end
  end

  defp guarded(fun) do
    {:ok, fun.()}
  rescue
    exception -> {:exit, {:raised, exception.__struct__}}
  catch
    kind, _reason -> {:exit, kind}
  end

  defp flush(ref) do
    receive do
      {^ref, _result} -> :ok
    after
      0 -> :ok
    end
  end
end
