defmodule Fablebook.Contract.AssetJsContentTest do
  use ExUnit.Case, async: true

  @path "priv/static/fablebook.js"

  @required [
    "FablebookCanvas",
    "FablebookCopyScenario",
    "FablebookJourneySteps",
    "window.FablebookHooks",
    "fablebook_navigate",
    "fablebook:canvas",
    "fablebook:canvas-status-request",
    "scenario_copy_result",
    "dataset.copySource"
  ]

  @eval_patterns [
    ~r/\beval\s*\(/,
    ~r/\bnew\s+Function\b/,
    ~r/\bFunction\s*\(/
  ]

  test "the shipped bundle defines the three hooks and the interception" do
    js = File.read!(@path)

    assert byte_size(js) > 0

    for needle <- @required do
      assert js =~ needle, "#{@path} is missing #{needle}"
    end

    assert dynamic_evaluation(js) == []
  end

  test "the dynamic-evaluation checker flags a seeded call" do
    seeded = ~S|const make = new Function("return 1"); eval("1");|
    assert dynamic_evaluation(seeded) != []
  end

  defp dynamic_evaluation(js) do
    for {pattern, index} <- Enum.with_index(@eval_patterns),
        Regex.match?(pattern, js),
        do: index
  end
end
