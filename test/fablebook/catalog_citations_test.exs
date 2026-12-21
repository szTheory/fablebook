defmodule Fablebook.CatalogCitationsTest do
  use ExUnit.Case, async: false

  alias Fablebook.{Catalog, CatalogCitationFixtures, Canon, Error}

  test "a canon-backed Book whose Screen Scenario cites the canon builds with an ok citation status" do
    assert {:ok, catalog} = Catalog.build(CatalogCitationFixtures.CitedBook)

    assert catalog.coverage.citations.status == :ok
    assert catalog.coverage.citations.waived == 0
    assert catalog.coverage.orphan_personas == []
    assert catalog.coverage.uncovered_jobs == []
  end

  test "a citation absent from the canon fails with named broken-citation details" do
    assert {:error, %Error{type: :broken_citation, details: details}} =
             Catalog.build(CatalogCitationFixtures.BrokenBook)

    assert details.kind == :persona
    assert details.id == "persona-missing"
    assert details.story_id == "broken_story"
    assert details.scenario_id == "broken"
    assert is_binary(details.file) and details.file != ""
    assert is_integer(details.line) and details.line > 0
    assert is_binary(details.fix) and details.fix != ""
  end

  test "a missing citation fails, a Scenario waiver suppresses it, and a Story waiver does not" do
    assert {:error, %Error{type: :broken_citation, details: %{issue: :missing_citation}}} =
             Catalog.build(CatalogCitationFixtures.MissingBook)

    assert {:ok, waived} = Catalog.build(CatalogCitationFixtures.WaivedBook)
    assert waived.coverage.citations.status == :ok
    assert waived.coverage.citations.waived == 1

    assert {:error, %Error{type: :broken_citation, details: %{issue: :missing_citation}}} =
             Catalog.build(CatalogCitationFixtures.StoryWaivedBook)
  end

  test "a canon-less Book is not-run, a Pattern Scenario is exempt and a twin is ignored" do
    assert {:ok, canonless} = Catalog.build(CatalogCitationFixtures.CanonlessBook)
    assert canonless.coverage.citations.status == :not_run
    assert canonless.coverage.citations.findings == []

    assert {:ok, pattern_twin} = Catalog.build(CatalogCitationFixtures.PatternTwinBook)
    assert pattern_twin.coverage.citations.status == :ok
    assert pattern_twin.coverage.orphan_personas == []
    assert pattern_twin.coverage.uncovered_jobs == []
  end

  test "a canon with no persona reports warning and computed section coverage" do
    dir = Path.join(File.cwd!(), "_build/catalog_no_persona")
    File.rm_rf!(dir)
    File.mkdir_p!(dir)
    File.cp_r!("test/fixtures/canon", Path.join(dir, "canon"))
    File.rm!(Path.join(dir, "canon/product/personas/persona-dispatcher.md"))
    on_exit(fn -> File.rm_rf!(dir) end)

    assert {:ok, catalog} = Catalog.build(CatalogCitationFixtures.NoPersonaBook)

    assert catalog.coverage.citations.status == :warning
    assert catalog.coverage.orphan_personas == []
    assert catalog.coverage.uncovered_jobs == []

    assert [section] = catalog.coverage.sections
    assert section.section == "Fixture"
    assert section.applicable == [:happy]
    assert section.covered == [:happy]
    assert section.gaps == []
  end

  test "an empty canon fails a cited persona instead of passing the check" do
    canon = %Canon{
      entries: [],
      tokens: %{},
      scheme: %{},
      contrast: %{},
      provenance: %{},
      digests: %{}
    }

    stories = [
      %{
        id: "synthetic_story",
        section: nil,
        state_classes: nil,
        waiver: nil,
        scenarios: [
          %{
            id: "synthetic_scenario",
            tier: :screen,
            state: nil,
            waiver: nil,
            citations: [%{kind: :persona, id: "persona-x"}],
            source: %{file: "fixture.ex", line: 1}
          }
        ]
      }
    ]

    assert [finding] = Catalog.coverage(stories, canon).citations.findings
    assert finding.status == :error
    assert finding.issue == :broken_citation
    refute finding.status == :pass
  end
end
