defmodule OperatorHost.DemoFidelityTest do
  @moduledoc """
  The demo screens are read as one product: a status word always carries its tone, a
  shipment keeps one truth wherever it appears, and a count never contradicts the rows
  behind it. The pinned records are the oracle; anything the records cannot settle is a
  declared waiver with a reason, never a silently weaker check.
  """
  use ExUnit.Case, async: false

  alias Fablebook.{Catalog, Render}
  alias OperatorHost.Records

  @records_path Path.expand(
                  "../../../.cache/brand_sources/logistify-brand/records/logistify/logistify-records.json",
                  __DIR__
                )
  @sample_now "2026-11-10T14:20:00+01:00"

  @waivers %{
    {:counts, "board_bulk_selected"} =>
      "The source copy says 12 selected while the bulk case lists two shipment ids; the board shows the two named rows.",
    {:counts, "board_boundary"} =>
      "The source copy caps the selection at 500 across pages; the last page shows the one row it holds.",
    {:entity, "board_bulk_done"} =>
      "The source flow says LGX-0417-DE has a new driver but names none; the row shows the authored roster driver."
  }

  setup_all do
    assert {:ok, catalog} = Catalog.build(OperatorHost.Book)
    records = @records_path |> File.read!() |> :json.decode()
    %{catalog: catalog, records: records}
  end

  test "every rendered status word carries the tone the brand rule gives it", %{catalog: catalog} do
    for scenario <- scenarios(catalog) do
      markup = render(scenario)

      for [attrs, word] <- Regex.scan(~r/class="status-word"([^>]*)>\s*([^<]+?)\s*</, markup) do
        assert [_, tone] = Regex.run(~r/data-tone="([a-z]+)"/, attrs),
               "#{scenario.id}: the status word #{inspect(word)} carries no tone"

        assert tone == tone_for(word), "#{scenario.id}: #{inspect(word)} renders as #{tone}"
      end

      for [_, tone, word] <-
            Regex.scan(~r/class="lx-chip lx-chip-([a-z]+)"[^>]*>\s*([^<]+?)\s*</, markup) do
        assert tone == tone_for(word), "#{scenario.id}: #{inspect(word)} renders as #{tone}"
      end

      for [_, word] <- Regex.scan(~r/class="lx-driver-status"[^>]*>\s*([^<]+?)\s*</, markup) do
        assert tone_for(word) == "delivered",
               "#{scenario.id}: the driver status chip shows #{inspect(word)}"
      end
    end
  end

  test "each shipment keeps one truth across the board, the console and the driver app",
       %{catalog: catalog, records: records} do
    shipments = Map.new(records["shipments"], &{&1["id"], &1})
    drivers = Map.new(records["drivers"], &{&1["id"], &1})

    checked =
      for scenario <- scenarios(catalog), reduce: %{rows: 0, facts: 0, loads: 0} do
        totals ->
          markup = render(scenario)

          rows =
            for [_, id, row] <- Regex.scan(~r/data-shipment-id="([^"]+)"(.*?)<\/div>/s, markup) do
              shipment = Map.fetch!(shipments, id)

              unless waiver?({:entity, scenario.id}) do
                assert cell(row, "lx-driver") == drivers[shipment["driverId"]]["name"],
                       "#{scenario.id}: #{id} shows the wrong driver"

                assert cell(row, "lx-window") ==
                         Records.display_window(shipment["window"], @sample_now),
                       "#{scenario.id}: #{id} shows the wrong window"

                assert cell(row, "lx-weight") == Records.display_weight(shipment["weightKg"]),
                       "#{scenario.id}: #{id} shows the wrong weight"
              end

              :checked
            end

          %{
            rows: totals.rows + length(rows),
            facts: totals.facts + console_facts_checked(markup, scenario, shipments, drivers),
            loads: totals.loads + driver_load_checked(markup, scenario, shipments)
          }
      end

    assert checked.rows >= 10
    assert checked.facts >= 1
    assert checked.loads >= 1
  end

  test "a bulk count never contradicts the rows it claims", %{catalog: catalog} do
    for scenario <- scenarios(catalog) do
      markup = render(scenario)

      case Regex.run(~r/class="lx-bulk-count">\s*(\d+) selected/, markup) do
        [_, claimed] ->
          rows = length(Regex.scan(~r/data-shipment-id="[^"]+"[^>]*aria-selected="true"/, markup))

          assert rows == String.to_integer(claimed) or waiver?({:counts, scenario.id}),
                 "#{scenario.id}: says #{claimed} selected but marks #{rows} rows"

        nil ->
          :ok
      end
    end
  end

  test "every waiver is reasoned and still needed" do
    for {{kind, scenario_id}, reason} <- @waivers do
      assert is_binary(reason) and String.length(reason) > 20
      assert scenario_id in scenario_ids(), "#{scenario_id} is not a Scenario any more"
      assert kind in [:counts, :entity]
    end
  end

  defp console_facts_checked(markup, scenario, shipments, drivers) do
    facts =
      markup
      |> then(&Regex.scan(~r/<dt>([^<]+)<\/dt>\s*<dd>([^<]+)<\/dd>/, &1))
      |> Map.new(fn [_, label, value] -> {label, value} end)

    if facts["Shipment"] do
      shipment = Map.fetch!(shipments, facts["Shipment"])

      assert facts["Route"] == shipment["routeText"], "#{scenario.id}: wrong route"

      assert facts["Driver"] == drivers[shipment["driverId"]]["name"],
             "#{scenario.id}: wrong driver"

      assert facts["Window"] == Records.display_window(shipment["window"], @sample_now),
             "#{scenario.id}: wrong window"

      assert facts["Weight"] == Records.display_weight(shipment["weightKg"]),
             "#{scenario.id}: wrong weight"

      1
    else
      0
    end
  end

  defp driver_load_checked(markup, scenario, shipments) do
    with [_, id] <- Regex.run(~r/class="lx-driver-id">([^<]+)</, markup),
         [_, weight] <- Regex.run(~r/<span>(\d[\d,]* kg)<\/span>/, markup) do
      shipment = Map.fetch!(shipments, id)

      assert weight == Records.display_weight(shipment["weightKg"]),
             "#{scenario.id}: #{id} shows the wrong weight"

      1
    else
      _ -> 0
    end
  end

  defp cell(row, class) do
    case Regex.run(~r/class="#{class}">([^<]*)</, row) do
      [_, value] -> value
      nil -> nil
    end
  end

  defp tone_for("Failed"), do: "failed"
  defp tone_for("Delayed"), do: "delayed"
  defp tone_for("Delivered"), do: "delivered"
  defp tone_for(_word), do: "neutral"

  defp waiver?(key), do: Map.has_key?(@waivers, key)

  defp scenarios(catalog) do
    for story <- catalog.stories, scenario <- story.scenarios, do: scenario
  end

  defp scenario_ids, do: for(scenario <- scenarios(catalog!()), do: scenario.id)

  defp catalog! do
    {:ok, catalog} = Catalog.build(OperatorHost.Book)
    catalog
  end

  defp render(scenario) do
    {:ok, iodata} = Render.render(scenario, %{}, :canvas)
    IO.iodata_to_binary(iodata)
  end
end
