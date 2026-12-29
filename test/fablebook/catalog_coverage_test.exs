defmodule Fablebook.CatalogCoverageTest do
  use ExUnit.Case, async: false

  alias Fablebook.{Canon, Catalog, CatalogCitationFixtures}

  test "coverage reports per-section applicable, covered, waived and gaps" do
    assert {:ok, catalog} = Catalog.build(CatalogCitationFixtures.CitedBook)

    assert [section] = catalog.coverage.sections
    assert section.section == "Fixture"
    assert section.applicable == [:happy, :one]
    assert section.covered == [:happy]
    assert section.waived == [:one]
    assert section.gaps == []
  end

  test "coverage is equal when the same Stories are passed in reverse order" do
    assert {:ok, catalog} = Catalog.build(CatalogCitationFixtures.CitedBook)

    forward = Catalog.coverage(catalog.stories, catalog.canon)
    reverse = Catalog.coverage(Enum.reverse(catalog.stories), catalog.canon)

    assert forward == reverse
  end

  test "orphan personas and uncovered jobs are reported from the real canon" do
    canon =
      canon_struct([
        entry("persona", "persona-a"),
        entry("persona", "persona-b"),
        entry("job", "job-a"),
        entry("job", "job-b")
      ])

    stories = [
      story("cited",
        scenarios: [
          scenario("show",
            citations: [%{kind: :persona, id: "persona-a"}, %{kind: :job, id: "job-a"}]
          )
        ]
      )
    ]

    coverage = Catalog.coverage(stories, canon)

    assert coverage.orphan_personas == ["persona-b"]
    assert coverage.uncovered_jobs == ["job-b"]
  end

  test "an empty canon warns with empty orphan and uncovered lists and computed sections" do
    canon = canon_struct([])

    stories = [
      story("empty",
        section: "Fixture",
        state_classes: [:happy],
        scenarios: [scenario("show", state: :happy)]
      )
    ]

    coverage = Catalog.coverage(stories, canon)

    assert coverage.citations.status == :warning
    assert coverage.orphan_personas == []
    assert coverage.uncovered_jobs == []

    assert [%{section: "Fixture", applicable: [:happy], covered: [:happy], gaps: []}] =
             coverage.sections
  end

  test "non-ASCII ids and section titles are valid UTF-8 and sort by binary" do
    canon =
      canon_struct([
        entry("persona", "persona-Ω"),
        entry("persona", "persona-α"),
        entry("job", "job-α")
      ])

    stories = [
      story("utf8",
        section: "Übersicht",
        scenarios: [
          scenario("show", citations: [%{kind: :job, id: "job-α"}])
        ]
      )
    ]

    coverage = Catalog.coverage(stories, canon)

    assert coverage.orphan_personas == ["persona-Ω", "persona-α"]
    assert coverage.orphan_personas == Enum.sort(["persona-α", "persona-Ω"])
    assert Enum.all?(coverage.orphan_personas, &String.valid?/1)
    assert [%{section: section}] = coverage.sections
    assert section == "Übersicht"
    assert String.valid?(section)
  end

  test "adjacent canon ids cannot double-count an orphan" do
    canon =
      canon_struct([
        entry("persona", "persona-1"),
        entry("persona", "persona-10")
      ])

    stories = [
      story("adjacent",
        scenarios: [scenario("show", citations: [%{kind: :persona, id: "persona-1"}])]
      )
    ]

    coverage = Catalog.coverage(stories, canon)

    assert coverage.orphan_personas == ["persona-10"]
    assert Enum.count(coverage.orphan_personas, &(&1 == "persona-10")) == 1
  end

  test "concurrent builds return one distinct coverage map" do
    coverages =
      1..8
      |> Task.async_stream(
        fn _ -> Catalog.build(CatalogCitationFixtures.CitedBook) end,
        max_concurrency: 8,
        timeout: 30_000
      )
      |> Enum.map(fn {:ok, {:ok, catalog}} -> catalog.coverage end)

    assert length(coverages) == 8
    assert length(Enum.uniq(coverages)) == 1
  end

  describe "screen_report/1" do
    test "a Screen supports phone width by listing :phone or by declaring no viewports" do
      assert %{phone?: true, phone_waived?: false} = report([])
      assert %{phone?: true} = report(viewports: [:phone, :laptop])
      assert %{phone?: false, phone_waived?: false} = report(viewports: [:laptop, :fill])

      assert %{phone?: true, phone_waived?: true} = report(phone_waiver: %{reason: "Desk."})
    end

    test "a waived class that a Scenario now carries is stale" do
      report =
        report(
          waiver: %{reason: "Read only.", states: [:error, :empty]},
          scenarios: [scenario("show", state: :empty)]
        )

      assert report.stale == [:empty]
      assert report.missing == [:loading]
    end

    test "a declared class with neither a Scenario nor a Waiver is missing" do
      report =
        report(state_classes: [:long, :happy], scenarios: [scenario("show", state: :happy)])

      assert report.missing == [:empty, :loading, :error, :long]
      assert report.stale == []
    end

    test "a list state covers each class, and failed does not stand in for error" do
      report =
        report(
          scenarios: [
            scenario("quiet", state: [:loading, :empty]),
            scenario("broken", state: :failed)
          ]
        )

      assert report.missing == [:error]
    end
  end

  defp report(options) do
    "screen"
    |> story(options)
    |> Map.merge(%{
      tier: :screen,
      viewports: options[:viewports],
      phone_waiver: options[:phone_waiver]
    })
    |> Catalog.screen_report()
  end

  defp canon_struct(entries) do
    %Canon{
      entries: entries,
      tokens: %{},
      scheme: %{},
      contrast: %{},
      provenance: %{},
      digests: %{}
    }
  end

  defp entry(kind, id) do
    %Canon.Entry{
      id: id,
      kind: kind,
      status: "proposal",
      owner: "Fablebook",
      reviewed: ~D[2026-12-20],
      layer: "product",
      file: "canon/product/#{id}.md",
      data: %{},
      body: ""
    }
  end

  defp story(id, options) do
    %{
      id: id,
      section: Keyword.get(options, :section),
      state_classes: Keyword.get(options, :state_classes),
      waiver: Keyword.get(options, :waiver),
      scenarios: Keyword.get(options, :scenarios, [])
    }
  end

  defp scenario(id, options) do
    %{
      id: id,
      tier: Keyword.get(options, :tier, :screen),
      state: Keyword.get(options, :state),
      waiver: Keyword.get(options, :waiver),
      citations: Keyword.get(options, :citations, []),
      source: %{file: "fixture.ex", line: 1}
    }
  end
end
