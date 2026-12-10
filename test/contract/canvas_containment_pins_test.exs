defmodule Fablebook.Contract.CanvasContainmentPinsTest do
  @moduledoc """
  CTAIN-01: hosts/operator keeps its hand-written canvas routes untouched, and
  hosts/vanilla gets its canvas route from the macro.
  """
  use ExUnit.Case, async: true

  @operator "hosts/operator/lib/operator_host.ex"
  @vanilla "hosts/vanilla/lib/vanilla_web/router.ex"

  @operator_routes [
    ~s|live("/fablebook/canvas", Fablebook.BookLive, :unavailable)|,
    ~s|live("/fablebook/canvas/:book_id/:story_id/:scenario_id", Fablebook.BookLive, :canvas)|,
    ~s|live("/fablebook/canvas/*rest", Fablebook.BookLive, :unavailable)|
  ]

  test "the operator host keeps its three hand-written canvas routes" do
    source = File.read!(@operator)

    assert operator_violations(source) == []
  end

  test "the vanilla host mounts Fablebook once and has no hand-written canvas route" do
    assert vanilla_violations(File.read!(@vanilla)) == []
  end

  test "control: the scanners flag doctored sources" do
    operator = File.read!(@operator) |> String.replace(hd(@operator_routes), "")

    vanilla =
      File.read!(@vanilla) <> ~s|\nlive "/fablebook/canvas", Fablebook.BookLive, :canvas\n|

    assert {:missing, hd(@operator_routes)} in operator_violations(operator)
    assert vanilla_violations(vanilla) != []
    assert {:imports_router, true} in operator_violations("import Fablebook.Router\n")
  end

  defp operator_violations(source) do
    missing =
      for route <- @operator_routes, not String.contains?(source, route), do: {:missing, route}

    imports = if source =~ "import Fablebook.Router", do: [{:imports_router, true}], else: []
    missing ++ imports
  end

  defp vanilla_violations(source) do
    mounts = length(Regex.scan(~r/^\s*fablebook "\/fablebook", VanillaWeb\.Storybook/m, source))
    canvas = Regex.scan(~r/^\s*live\(?\s*"[^"]*canvas/m, source)

    mount_errors = if mounts == 1, do: [], else: [{:mounts, mounts}]
    mount_errors ++ for(c <- canvas, do: {:canvas_route, c})
  end
end
