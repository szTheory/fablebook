defmodule Fablebook.Test.Work do
  @moduledoc false

  import ExUnit.Assertions

  @default_floor 1_000

  def reductions(fun) when is_function(fun, 0) do
    before = count()
    result = fun.()
    {result, count() - before}
  end

  def assert_work_within(fun, budget, opts \\ [])
      when is_function(fun, 0) and is_integer(budget) do
    floor = Keyword.get(opts, :floor, @default_floor)
    {_result, spent} = reductions(fun)

    assert spent <= budget,
           "spent #{spent} reductions, over the budget of #{budget} (floor #{floor})"

    assert spent >= floor,
           "spent #{spent} reductions, under the floor of #{floor} (budget #{budget}): no counted work happened"

    spent
  end

  def assert_work_scaling(small, large, max_ratio)
      when is_function(small, 0) and is_function(large, 0) and is_number(max_ratio) do
    small_median = median_reductions(small)
    large_median = median_reductions(large)
    ratio = large_median / max(small_median, 1)

    assert small_median > 0 and large_median > 0,
           "median reductions were #{small_median} and #{large_median}: no counted work happened"

    assert ratio < max_ratio,
           "median reductions #{small_median} (small) and #{large_median} (large) give ratio #{Float.round(ratio, 2)}, not below #{max_ratio}"

    ratio
  end

  def burn(n) when is_integer(n) and n >= 0 do
    spin(count() + n)
  end

  defp median_reductions(fun) do
    fun.()

    1..5
    |> Enum.map(fn _run -> fun |> reductions() |> elem(1) end)
    |> Enum.sort()
    |> Enum.at(2)
  end

  defp spin(target) do
    if count() >= target, do: :ok, else: spin(target)
  end

  defp count do
    {:reductions, reductions} = Process.info(self(), :reductions)
    reductions
  end
end
