defmodule Fablebook.Bundle.Bounded do
  @moduledoc false

  @doc """
  Runs `fun` in a monitored child that is killed after `timeout_ms`.

  With `max_heap_words:` the child also carries a heap cap, and a kill by that
  cap is reported as `{:error, :heap_exceeded}`. Off-heap refc binaries are not
  counted by the cap, so a huge binary is bounded by the timeout alone.
  """
  @spec run((-> term()), pos_integer(), keyword()) ::
          {:ok, term()}
          | {:error, :timeout}
          | {:error, :heap_exceeded}
          | {:error, {:exit, term()}}
  def run(fun, timeout_ms, opts \\ [])
      when is_function(fun, 0) and is_integer(timeout_ms) and timeout_ms > 0 do
    parent = self()
    ref = make_ref()
    heap = Keyword.get(opts, :max_heap_words)

    {pid, monitor} = spawn_child(fn -> send(parent, {ref, guarded(fun)}) end, heap)

    receive do
      {^ref, {:ok, _value} = ok} ->
        Process.demonitor(monitor, [:flush])
        ok

      {^ref, {:exit, reason}} ->
        Process.demonitor(monitor, [:flush])
        {:error, {:exit, reason}}

      {:DOWN, ^monitor, :process, ^pid, :killed} when is_integer(heap) ->
        {:error, :heap_exceeded}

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

  defp spawn_child(fun, nil), do: spawn_monitor(fun)

  defp spawn_child(fun, heap) when is_integer(heap) and heap > 0 do
    :erlang.spawn_opt(fun, [
      :monitor,
      {:max_heap_size, %{size: heap, kill: true, error_logger: false}}
    ])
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
