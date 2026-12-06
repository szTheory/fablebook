defmodule Fablebook.Test.DebuggerPendingOwnership do
  @moduledoc false

  alias Fablebook.Test.DebuggerSettings

  @baseline_modules [
    :dbg_wx_mon,
    :dbg_wx_mon_win,
    :dbg_wx_filedialog_win,
    :dbg_wx_win,
    :dbg_iload,
    :dbg_ieval
  ]

  def baseline_modules, do: @baseline_modules

  def owners do
    current = DebuggerSettings.pending_owners()
    Map.new(@baseline_modules, &{&1, Map.fetch!(current, Atom.to_string(&1))})
  end

  def validation_error(owners) when is_map(owners) do
    expected = MapSet.new(@baseline_modules)
    assigned = MapSet.new(Map.keys(owners))
    missing = MapSet.difference(expected, assigned)
    unexpected = MapSet.difference(assigned, expected)
    current_owners = owners()

    wrong_owner =
      Enum.filter(@baseline_modules, &(Map.get(owners, &1) != Map.get(current_owners, &1)))

    if MapSet.size(missing) == 0 and MapSet.size(unexpected) == 0 and wrong_owner == [] do
      nil
    else
      "missing owner entries=#{format_owners(missing, owners)}; " <>
        "unexpected owner entries=#{format_owners(unexpected, owners)}; " <>
        "wrong owner entries=#{format_owners(wrong_owner, owners)}"
    end
  end

  def assert_valid!(owners) do
    case validation_error(owners) do
      nil ->
        :ok

      message ->
        raise ExUnit.AssertionError,
          message: "pending debugger ownership map differs; " <> message
    end
  end

  defp format_owners(modules, owners) do
    modules
    |> Enum.sort()
    |> Enum.map_join("; ", fn module ->
      expected = Map.fetch!(owners(), module)
      "#{module} expected=#{expected} actual=#{Map.get(owners, module, "<missing>")}"
    end)
  end
end
