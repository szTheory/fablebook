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

  def burn(n) when is_integer(n) and n >= 0 do
    spin(count() + n)
  end

  defp spin(target) do
    if count() >= target, do: :ok, else: spin(target)
  end

  defp count do
    {:reductions, reductions} = Process.info(self(), :reductions)
    reductions
  end
end
