defmodule OperatorHost.CanonCopyTest do
  use ExUnit.Case, async: false

  alias Fablebook.{Catalog, Render}

  @operator_section "Dispatcher console"
  @accessible_names ~w(aria-label title placeholder alt value)

  setup_all do
    assert {:ok, catalog} = Catalog.build(OperatorHost.Book)
    %{catalog: catalog}
  end

  describe "retired wording" do
    test "the rejected set is derived from term avoid lists and the voice Not this: phrases",
         %{catalog: catalog} do
      avoid = term_avoid_words(catalog)
      exceptions = term_avoid_exceptions(catalog)

      assert "order" in avoid
      assert "package" in avoid
      assert "load" in avoid
      assert "load" in exceptions
      refute "load" in retired_words(catalog)

      phrases = this_not_that_phrases(catalog)
      assert length(phrases) == 8
      assert "Arriving soon!" in phrases
      assert "Nothing to see here!" in phrases
    end

    test "one Dispatcher console Scenario scans clean over text nodes and accessible names",
         %{catalog: catalog} do
      scenario = find_scenario(catalog, "board_error")
      assert {checked, []} = scan_scenarios([scenario], forbidden_terms(catalog))
      assert checked > 0
    end

    test "the shipment avoid word load is excepted, and the board's error and loading copy pass",
         %{catalog: catalog} do
      error_strings = scenario_strings(find_scenario(catalog, "board_error"))
      loading_strings = scenario_strings(find_scenario(catalog, "board_loading"))

      assert Enum.any?(error_strings, &String.contains?(&1, "could not load shipments."))
      assert Enum.any?(loading_strings, &String.contains?(&1, "loading"))

      assert [%{scenario: "board_error", phrase: "load"}] =
               find_violations([{"board_error", error_strings}], forbidden(:avoid, ["load"]))

      assert {_checked, []} =
               scan_scenarios(
                 [find_scenario(catalog, "board_error"), find_scenario(catalog, "board_loading")],
                 forbidden_terms(catalog)
               )
    end

    test "a seeded retired phrase fails with the phrase and Scenario id", %{catalog: catalog} do
      phrases = forbidden(:phrase, this_not_that_phrases(catalog))
      rendered = [{"board_empty", [normalize("Arriving soon!")]}]

      assert [%{scenario: "board_empty", kind: :phrase, phrase: "Arriving soon!"}] =
               find_violations(rendered, phrases)
    end
  end

  describe "full board and edges" do
    test "all 12 Dispatcher console Scenarios scan clean over text and accessible names",
         %{catalog: catalog} do
      scenarios = operator_scenarios(catalog)

      assert length(scenarios) == 12
      assert {checked, []} = scan_scenarios(scenarios, forbidden_terms(catalog))
      assert checked > 0
    end

    test "the thisNotThat phrases are absent and the check stays on the Dispatcher console scope",
         %{catalog: catalog} do
      scenarios = operator_scenarios(catalog)
      phrases = forbidden(:phrase, this_not_that_phrases(catalog))

      assert {_checked, []} = scan_scenarios(scenarios, phrases)
      assert Enum.all?(scenarios, &(&1.story_id in ["dispatch_board", "dispatcher_recovery"]))

      strings = Enum.flat_map(scenarios, &scenario_strings/1)
      refute Enum.any?(strings, &String.contains?(&1, "foundations"))
      refute Enum.any?(strings, &String.contains?(&1, "package"))
      refute Enum.any?(strings, &String.contains?(&1, "consignment"))
    end

    test "a surface that renders zero strings passes vacuously and says so", %{catalog: catalog} do
      result = scan_scenarios([], forbidden_terms(catalog))

      assert {0, []} = result
      assert vacuous?(result)
      refute vacuous?({1, []})
    end

    test "accented German and French copy matches under NFC, case-insensitive word boundaries",
         %{catalog: catalog} do
      strings = scenario_strings(find_scenario(catalog, "board_long"))

      assert matches_any?(strings, "überschritten")
      assert matches_any?(strings, "ÜBERSCHRITTEN")
      assert matches_any?(strings, :unicode.characters_to_nfd_binary("überschritten"))
      assert matches_any?(strings, "reportée")
      refute matches_any?(strings, "überschritt")
      refute matches_any?(strings, "report")
    end
  end

  describe "Driver app scope" do
    test "all ten Driver app Scenarios scan clean over text and accessible names",
         %{catalog: catalog} do
      scenarios = driver_scenarios(catalog)

      assert length(scenarios) == 10
      assert {checked, []} = scan_scenarios(scenarios, forbidden_terms(catalog))
      assert checked > 0
    end

    test "the rendered driver fragments use Delivered as the only status word",
         %{catalog: catalog} do
      strings = catalog |> driver_scenarios() |> Enum.flat_map(&scenario_strings/1)

      refute Enum.any?(strings, &Regex.match?(~r/(?<![\p{L}\p{N}])completed(?![\p{L}\p{N}])/u, &1))
      refute Enum.any?(strings, &Regex.match?(~r/(?<![\p{L}\p{N}])fulfilled(?![\p{L}\p{N}])/u, &1))
      assert Enum.any?(strings, &Regex.match?(~r/(?<![\p{L}\p{N}])delivered(?![\p{L}\p{N}])/u, &1))
    end
  end

  defp vacuous?({0, []}), do: true
  defp vacuous?(_result), do: false

  defp matches_any?(strings, phrase) do
    [{_kind, _phrase, regex}] = forbidden(:phrase, [phrase])
    Enum.any?(strings, &Regex.match?(regex, &1))
  end

  defp operator_scenarios(catalog) do
    for story <- catalog.stories,
        story.section == @operator_section,
        scenario <- story.scenarios,
        do: scenario
  end

  defp driver_scenarios(catalog) do
    for story <- catalog.stories,
        story.section == "Driver app",
        scenario <- story.scenarios,
        do: scenario
  end

  defp find_scenario(catalog, id) do
    Enum.find(operator_scenarios(catalog), &(&1.id == id)) ||
      flunk("no Dispatcher console Scenario #{id}")
  end

  defp term_entries(catalog), do: Enum.filter(catalog.canon.entries, &(&1.kind == "term"))

  defp term_avoid_words(catalog) do
    catalog |> term_entries() |> Enum.flat_map(&(&1.data["avoid"] || [])) |> Enum.uniq()
  end

  defp term_avoid_exceptions(catalog) do
    catalog
    |> term_entries()
    |> Enum.flat_map(&(&1.data["avoid_exceptions"] || []))
    |> Enum.uniq()
  end

  defp retired_words(catalog), do: term_avoid_words(catalog) -- term_avoid_exceptions(catalog)

  defp this_not_that_phrases(catalog) do
    voice = Enum.find(catalog.canon.entries, &(&1.kind == "voice" and &1.id == "voice"))

    ~r/^Not this: "(.*)"$/m
    |> Regex.scan(voice.body, capture: :all_but_first)
    |> List.flatten()
  end

  defp forbidden_terms(catalog) do
    forbidden(:avoid, retired_words(catalog)) ++
      forbidden(:phrase, this_not_that_phrases(catalog))
  end

  defp forbidden(kind, values) do
    Enum.map(values, fn value ->
      pattern = "(?<![\\p{L}\\p{N}])#{Regex.escape(normalize(value))}(?![\\p{L}\\p{N}])"
      {kind, value, Regex.compile!(pattern, "u")}
    end)
  end

  defp scan_scenarios(scenarios, forbidden) do
    rendered = Enum.map(scenarios, fn scenario -> {scenario.id, scenario_strings(scenario)} end)
    checked = rendered |> Enum.map(fn {_id, strings} -> length(strings) end) |> Enum.sum()
    {checked, find_violations(rendered, forbidden)}
  end

  defp find_violations(rendered, forbidden) do
    violations =
      for {scenario_id, strings} <- rendered,
          {kind, phrase, regex} <- forbidden,
          string <- strings,
          Regex.match?(regex, string) do
        %{scenario: scenario_id, kind: kind, phrase: phrase}
      end

    Enum.uniq(violations)
  end

  defp scenario_strings(scenario) do
    {:ok, iodata} = Render.render(scenario, %{}, :canvas)
    markup = IO.iodata_to_binary(iodata)
    {:ok, tokens} = Fablebook.HTML.Tokenizer.tokenize(markup)

    tokens
    |> Enum.flat_map(&token_strings/1)
    |> Enum.reject(&(String.trim(&1) == ""))
    |> Enum.map(&normalize/1)
  end

  defp token_strings({:text, text}), do: [text]

  defp token_strings({:open, _name, attrs, _self_closing?}) do
    for {name, value} <- attrs, name in @accessible_names, is_binary(value), do: value
  end

  defp token_strings(_token), do: []

  defp normalize(value) do
    value |> :unicode.characters_to_nfc_binary() |> String.downcase()
  end
end
