defmodule Fablebook.Contract.MutationFloorDiscoveryTest do
  use ExUnit.Case, async: true

  @tag :prod_guard
  test "the standalone mutation runner is ignored by normal ExUnit discovery" do
    filters = Mix.Project.config() |> Keyword.fetch!(:test_ignore_filters)

    assert Enum.any?(filters, fn filter ->
             filter.("test/mutation_floor.exs")
           end)
  end
end
