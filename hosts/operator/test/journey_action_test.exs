defmodule OperatorHost.JourneyActionTest do
  use ExUnit.Case, async: false

  alias Fablebook.{Catalog, Render}

  setup_all do
    assert {:ok, catalog} = Catalog.build(OperatorHost.Book)
    %{catalog: catalog}
  end

  test "every declared action is an interactive element on the step's Scenario", %{
    catalog: catalog
  } do
    for journey <- catalog.journeys,
        step <- journey.steps,
        is_binary(step.action) do
      names = interactive_names(step.scenario)

      assert normalize(step.action) in names,
             "step #{inspect(step.title)} declares #{inspect(step.action)}; " <>
               "the screen offers #{inspect(names)}"
    end
  end

  test "the action check cannot pass vacuously", %{catalog: catalog} do
    action_steps =
      for journey <- catalog.journeys, step <- journey.steps, is_binary(step.action), do: step

    assert action_steps != []

    for step <- action_steps do
      refute normalize("A label no screen declares") in interactive_names(step.scenario)
    end
  end

  test "the terminal step declares no action", %{catalog: catalog} do
    assert [journey] = catalog.journeys
    terminal = List.last(journey.steps)

    assert terminal.number == 5
    assert terminal.action == nil
  end

  defp interactive_names(scenario) do
    {:ok, iodata} = Render.render(scenario, %{}, :canvas)
    doc = iodata |> IO.iodata_to_binary() |> LazyHTML.from_fragment()

    doc
    |> LazyHTML.query(~s{button, a, [role="button"]})
    |> Enum.map(&(&1 |> LazyHTML.text() |> normalize()))
  end

  defp normalize(value) do
    value
    |> String.replace(~r/\s+/u, " ")
    |> String.trim()
  end
end
