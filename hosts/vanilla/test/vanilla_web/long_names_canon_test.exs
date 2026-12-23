defmodule VanillaWeb.LongNamesCanonTest do
  use ExUnit.Case, async: false

  alias Fablebook.Catalog

  @long_story VanillaWeb.LongNamesBook.AJourneyWithAnExtraordinarilyLongNameThatMustWrap

  @long_titles [
    "Start with a title that is deliberately long enough to wrap across the Journey step heading",
    "Add a subtitle that is deliberately long enough to wrap across the Journey step heading"
  ]

  test "the long-names Book resolves a two-step canon Journey with the long step titles" do
    assert {:ok, catalog} = Catalog.build(VanillaWeb.LongNamesBook)
    assert [%{id: "long-names", steps: [first, second]}] = catalog.journeys

    assert first.number == 1
    assert first.title == Enum.at(@long_titles, 0)
    assert second.title == Enum.at(@long_titles, 1)

    story_id = @long_story.__fablebook_story__()[:id]
    assert first.scenario.story_id == story_id
    assert first.scenario.id == "title_only"
    assert second.scenario.story_id == story_id
    assert second.scenario.id == "with_subtitle"
  end

  test "the fixture canon loads with the scheme, all eight contrast pairs and verified provenance" do
    assert {:ok, catalog} = Catalog.build(VanillaWeb.LongNamesBook)
    assert %Fablebook.Canon{} = canon = catalog.canon

    assert canon.scheme.schemes |> Map.keys() |> Enum.sort() == ["dark", "light"]

    assert canon.contrast |> Map.keys() |> Enum.sort() ==
             ~w(application-copy artwork body caption descriptor focus hero link)

    assert Enum.all?(canon.contrast, fn {_pair, schemes} ->
             schemes |> Map.keys() |> Enum.sort() == ["dark", "light"]
           end)

    assert canon.provenance["format"] == "fablebook-canon-provenance/v1"
    assert Enum.any?(canon.provenance["notices"], &String.contains?(&1, "not cleared"))

    refute Enum.any?(
             canon.provenance["files"],
             &String.ends_with?(&1["path"], "provenance.json")
           )
  end

  test "every screen Scenario on the long Story cites the persona and the job" do
    assert {:ok, catalog} = Catalog.build(VanillaWeb.LongNamesBook)
    assert catalog.coverage.citations.status != :error

    story = Enum.find(catalog.stories, &(&1.module == @long_story))

    for scenario <- story.scenarios do
      kinds = scenario.citations |> Enum.map(& &1.kind) |> MapSet.new()
      assert MapSet.member?(kinds, :persona), "#{scenario.id} does not cite a persona"
      assert MapSet.member?(kinds, :job), "#{scenario.id} does not cite a job"
    end
  end
end
