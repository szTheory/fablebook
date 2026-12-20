defmodule Fablebook.Contract.HostAssetConsumptionTest do
  use ExUnit.Case, async: true

  @root Path.expand("../..", __DIR__)
  @vanilla Path.join(@root, "hosts/vanilla/assets/js/app.js")
  @operator Path.join(@root, "hosts/operator/priv/static/assets/app.js")
  @operator_css Path.join(@root, "hosts/operator/priv/static/assets/app.css")

  test "both hosts merge the shipped hook global and define no local hook copy" do
    vanilla = File.read!(@vanilla)
    operator = File.read!(@operator)

    assert vanilla =~ "hooks: {...colocatedHooks,"
    assert vanilla =~ "...(window.FablebookHooks || {})"
    assert operator =~ "{...window.FablebookHooks}"

    assert divergences(vanilla) == []
    assert divergences(operator) == []

    refute vanilla =~ "announceCanvasState"
    refute vanilla =~ ~s(pushEvent("fablebook_navigate")
  end

  test "the divergence check reports a seeded local hook copy" do
    seeded = """
    const FablebookCanvas = { mounted() {} };
    const fablebookHooks = { FablebookCanvas };
    """

    assert divergences(seeded) != []
  end

  test "the operator stylesheet carries no chrome root selectors" do
    css = @operator_css |> File.read!() |> strip_host_only_blocks()

    for selector <- [
          ".ui-catalog",
          ".catalog-sidebar",
          ".catalog-main",
          ".canvas-shell",
          "#book-canvas"
        ] do
      refute css =~ selector, "operator app.css still defines #{selector}"
    end
  end

  defp divergences(body) do
    [
      {~r/const FablebookCanvas\s*=/, "defines FablebookCanvas locally"},
      {~r/const FablebookCopyScenario\s*=/, "defines FablebookCopyScenario locally"},
      {~r/const FablebookJourneySteps\s*=/, "defines FablebookJourneySteps locally"},
      {~r/fablebookHooks\s*=\s*\{/, "defines a local fablebookHooks object"}
    ]
    |> Enum.filter(fn {pattern, _reason} -> Regex.match?(pattern, body) end)
    |> Enum.map(fn {_pattern, reason} -> reason end)
  end

  defp strip_host_only_blocks(css) do
    css
    |> then(&Regex.replace(~r/\.empty-state,\s*\.unavailable-state\s*\{[^}]*\}/s, &1, ""))
    |> then(&Regex.replace(~r/\.unavailable-state\s*\{[^}]*\}/s, &1, ""))
    |> then(&Regex.replace(~r/\.text-link\s*\{[^}]*\}/s, &1, ""))
  end
end
