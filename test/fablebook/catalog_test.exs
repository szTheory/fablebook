defmodule Fablebook.CatalogTest do
  use ExUnit.Case, async: false

  require Phoenix.LiveViewTest

  alias Fablebook.{Catalog, Error}
  alias Fablebook.CatalogFixtures
  alias Fablebook.CatalogTest.JourneyBook
  alias Phoenix.HTML.Safe

  test "namespace discovery derives full relative Story IDs and keeps repeated Scenario names distinct" do
    assert {:ok, catalog} = Catalog.build(CatalogFixtures.DiscoveredBook)
    assert Enum.map(catalog.stories, & &1.id) == ["journeys/first", "journeys/second"]

    assert {:ok, first} = Catalog.resolve(catalog, "catalog_fixture", "journeys/first", "default")
    assert first.module == CatalogFixtures.DiscoveredBook.Journeys.First

    assert {:ok, second} =
             Catalog.resolve(catalog, "catalog_fixture", "journeys/second", "default")

    assert second.module == CatalogFixtures.DiscoveredBook.Journeys.Second

    assert {:ok, first_membership} = Catalog.membership(CatalogFixtures.DiscoveredBook)

    assert Map.keys(first_membership) |> Enum.sort() ==
             [CatalogFixtures.DiscoveredBook | Enum.map(catalog.stories, & &1.module)]
             |> Enum.sort()

    assert {:ok, repeated} = Catalog.build(CatalogFixtures.DiscoveredBook)
    assert repeated.stories == catalog.stories
  end

  test "explicit Story module lists include compiled content digests in reload membership" do
    book = CatalogFixtures.ExplicitBook
    story = CatalogFixtures.ExplicitBook.Journeys.First

    assert {:ok, membership} = Catalog.membership(book)
    assert is_binary(membership[book])
    assert byte_size(membership[book]) == 32
    assert is_binary(membership[story])
    assert byte_size(membership[story]) == 32
  end

  test "nested Story IDs use one encoded route segment for Journey and Canvas URLs" do
    {:ok, socket} =
      Fablebook.BookLive.mount(
        %{},
        %{"book" => CatalogFixtures.DiscoveredBook},
        %Phoenix.LiveView.Socket{}
      )

    journey_uri =
      "http://localhost/admin/dev/fablebook/book/catalog_fixture/journey/journeys%2Ffirst"

    {:noreply, journey_socket} =
      Fablebook.BookLive.handle_params(
        %{"book_id" => "catalog_fixture", "story_id" => "journeys/first"},
        journey_uri,
        Phoenix.Component.assign(socket, :live_action, :journey)
      )

    assert journey_socket.assigns.selected_story.id == "journeys/first"

    journey_html =
      journey_socket.assigns
      |> Fablebook.BookLive.render()
      |> Safe.to_iodata()
      |> IO.iodata_to_binary()

    assert journey_html =~
             "href=\"/admin/dev/fablebook/book/catalog_fixture/journey/journeys%2Ffirst?scenario=default\""

    canvas_uri =
      "http://localhost/admin/dev/fablebook/canvas/catalog_fixture/journeys%2Ffirst/default"

    {:noreply, canvas_socket} =
      Fablebook.BookLive.handle_params(
        %{
          "book_id" => "catalog_fixture",
          "story_id" => "journeys/first",
          "scenario_id" => "default"
        },
        canvas_uri,
        Phoenix.Component.assign(socket, :live_action, :canvas)
      )

    assert canvas_socket.assigns.scenario_id == "default"
  end

  test "a normalized Story ID collision identifies every compiled source module" do
    assert {:error, %Error{type: :invalid_scenario, details: %{kind: :story, id: "foo_bar"}}} =
             Catalog.build(CatalogFixtures.CollisionBook)
  end

  test "discovered and explicit Books with no Stories build deterministic empty catalogs" do
    assert {:ok, discovered} = Catalog.build(CatalogFixtures.EmptyBook)
    assert discovered.stories == []

    assert {:ok, explicit} = Catalog.build(CatalogFixtures.ExplicitEmptyBook)
    assert explicit.stories == []
  end

  test "missing and malformed Books use the invalid Book failure" do
    assert {:error, %Error{type: :story_not_found}} =
             Catalog.build(Fablebook.CatalogFixtures.MissingBook)

    assert {:error, %Error{type: :invalid_attrs}} = Catalog.build(CatalogFixtures.InvalidBook)
    assert {:error, %Error{type: :invalid_attrs}} = Catalog.build("not a module")
  end

  test "compiled Story and Scenario declarations retain metadata and source locations" do
    assert {:ok, catalog} = Catalog.build(Fablebook.CatalogTest.MetadataBook)
    story = hd(catalog.stories)
    scenario = hd(story.scenarios)

    assert story.controls == %{density: [:compact, :comfortable]}
    assert story.waiver == %{reason: "Retained as Story declaration metadata."}
    assert %{file: story_file, line: story_line} = story.source
    assert is_binary(story_file)
    assert is_integer(story_line) and story_line > 0

    assert scenario.state == :intl
    assert scenario.tags == ["source-backed", "important"]

    assert scenario.citations == [
             %{kind: :persona, id: "ops-lead"},
             %{kind: :job, id: "JOB-01"},
             %{kind: :job, id: "JOB-02"},
             %{kind: :twin, id: "fr-dispatch"}
           ]

    assert %{file: scenario_file, line: scenario_line} = scenario.source
    assert scenario_file == story_file
    assert is_integer(scenario_line) and scenario_line > story_line

    assert function_exported?(Catalog, :relative_source, 2)
    root = File.cwd!()

    assert {:ok, %{file: "test/fablebook/catalog_test.exs", line: ^story_line}} =
             Catalog.relative_source(story, root)

    assert {:ok, %{file: "test/fablebook/catalog_test.exs", line: ^scenario_line}} =
             Catalog.relative_source(scenario, root)
  end

  test "Story section, applicable state classes and Scenario waiver reach the catalog" do
    assert {:ok, catalog} = Catalog.build(Fablebook.CatalogTest.SectionBook)

    operator = Enum.find(catalog.stories, &(&1.id == "operator_one"))
    assert operator.section == "Operator console"
    assert operator.state_classes == [:happy, :error]
    assert hd(operator.scenarios).waiver == %{reason: "Not product content."}

    fallback = Enum.find(catalog.stories, &(&1.id == "fallback"))
    assert fallback.section == nil
    assert fallback.state_classes == nil
    assert hd(fallback.scenarios).waiver == nil
  end

  test "CatalogComponents prefers the Story section and falls back to the declaration section" do
    alias Fablebook.CatalogComponents

    assert CatalogComponents.entry_section(%{
             story: %{section: "Operator console"},
             section: "Board"
           }) == "Operator console"

    assert CatalogComponents.entry_section(%{story: nil, section: "Dispatcher"}) == "Dispatcher"

    assert CatalogComponents.entry_section(%{story: %{section: nil}, section: "Dispatcher"}) ==
             "Dispatcher"
  end

  test "section groups follow the Story section, declaration fallback and first-appearance order" do
    assert {:ok, catalog} = Catalog.build(Fablebook.CatalogTest.SectionBook)

    html =
      Phoenix.LiveViewTest.render_component(&Fablebook.CatalogComponents.overview/1, %{
        catalog: catalog,
        component_path: fn _ -> nil end
      })

    blocks = section_blocks(html)

    assert Enum.map(blocks, &elem(&1, 0)) == ["Operator console", "Board", "Dispatcher"]
    assert Enum.count(blocks, fn {heading, _block} -> heading == "Operator console" end) == 1

    {_, operator} = List.keyfind(blocks, "Operator console", 0)
    assert operator =~ "Operator one"
    assert operator =~ "Operator two"

    {_, board} = List.keyfind(blocks, "Board", 0)
    assert board =~ "Plain board"

    {_, dispatcher} = List.keyfind(blocks, "Dispatcher", 0)
    assert dispatcher =~ "Plain dispatcher"
    assert dispatcher =~ "Fallback component"

    refute Enum.any?(blocks, fn {heading, _block} -> is_nil(heading) end)
  end

  defp section_blocks(html) do
    ~r/<section class="book-overview-section">(.*?)<\/section>/s
    |> Regex.scan(html)
    |> Enum.map(fn [_, block] ->
      case Regex.run(~r/<h3>([^<]+)<\/h3>/, block) do
        [_, heading] -> {heading, block}
        nil -> {nil, block}
      end
    end)
  end

  test "source provenance stays the same under distinct compile roots and rejects unsafe paths" do
    assert function_exported?(Catalog, :relative_source, 2)

    root_a = Path.expand("/tmp/catalog-root-a")
    root_b = Path.expand("/tmp/catalog-root-b")
    story_a = %{source: %{file: Path.join(root_a, "lib/demo/story.ex"), line: 7}}
    story_b = %{source: %{file: Path.join(root_b, "lib/demo/story.ex"), line: 7}}

    assert {:ok, %{file: "lib/demo/story.ex", line: 7}} =
             Catalog.relative_source(story_a, root_a)

    assert Catalog.relative_source(story_a, root_a) == Catalog.relative_source(story_b, root_b)

    for {row, root} <- [
          {%{}, root_a},
          {%{source: %{file: Path.join("/tmp", "outside.ex"), line: 3}}, root_a},
          {%{source: %{file: Path.join(root_a, "../outside.ex"), line: 3}}, root_a},
          {%{source: %{file: "lib/demo/story.ex", line: 3}}, root_a},
          {%{source: %{file: Path.join(root_a, "lib/demo/story.ex"), line: 0}}, root_a}
        ] do
      assert {:error, %Error{type: :evidence_missing} = error} =
               Catalog.relative_source(row, root)

      refute error.message =~ root_a
      refute inspect(error.details) =~ root_a
    end
  end

  test "a journey step whose Scenario does not resolve fails with a broken citation" do
    document = """
    ---
    kind: journey
    id: dispatcher-recovery
    status: proposal
    owner: "Fablebook"
    reviewed: "2026-12-20"
    title: "Dispatcher recovery"
    job: "job-dispatcher"
    provenance: ["persona-dispatcher"]
    steps:
      - title: "Find the failed shipment"
        scenario: "step_story/ghost_step"
    ---
    A driver reports a failed stop.
    """

    setup_journey_canon(document)

    assert {:error,
            %Error{
              type: :broken_citation,
              details: %{
                journey_id: "dispatcher-recovery",
                step: %{number: 1, title: "Find the failed shipment"},
                reference: "step_story/ghost_step",
                file: file,
                line: line,
                fix: fix
              }
            }} = Catalog.build(JourneyBook)

    assert file =~ "dispatcher-recovery.md"
    assert is_integer(line) and line > 1
    assert is_binary(fix) and fix != ""
  end

  test "a journey with zero steps fails with canon_invalid naming steps" do
    document = """
    ---
    kind: journey
    id: dispatcher-recovery
    status: proposal
    owner: "Fablebook"
    reviewed: "2026-12-20"
    title: "Dispatcher recovery"
    job: "job-dispatcher"
    provenance: ["persona-dispatcher"]
    steps: []
    ---
    A driver reports a failed stop.
    """

    setup_journey_canon(document)

    assert {:error,
            %Error{
              type: :canon_invalid,
              details: %{journey_id: "dispatcher-recovery", key: "steps", value: [], fix: fix}
            }} = Catalog.build(JourneyBook)

    assert is_binary(fix) and fix != ""
  end

  test "a journey without a job fails with canon_invalid naming job" do
    document = """
    ---
    kind: journey
    id: dispatcher-recovery
    status: proposal
    owner: "Fablebook"
    reviewed: "2026-12-20"
    title: "Dispatcher recovery"
    provenance: ["persona-dispatcher"]
    steps:
      - title: "Find the failed shipment"
        scenario: "step_story/fixture_step"
    ---
    A driver reports a failed stop.
    """

    setup_journey_canon(document)

    assert {:error,
            %Error{
              type: :canon_invalid,
              details: %{journey_id: "dispatcher-recovery", key: "job", value: nil, fix: fix}
            }} = Catalog.build(JourneyBook)

    assert is_binary(fix) and fix != ""
  end

  test "a journey without provenance fails with canon_invalid naming provenance" do
    document = """
    ---
    kind: journey
    id: dispatcher-recovery
    status: proposal
    owner: "Fablebook"
    reviewed: "2026-12-20"
    title: "Dispatcher recovery"
    job: "job-dispatcher"
    steps:
      - title: "Find the failed shipment"
        scenario: "step_story/fixture_step"
    ---
    A driver reports a failed stop.
    """

    setup_journey_canon(document)

    assert {:error,
            %Error{
              type: :canon_invalid,
              details: %{
                journey_id: "dispatcher-recovery",
                key: "provenance",
                value: nil,
                fix: fix
              }
            }} = Catalog.build(JourneyBook)

    assert is_binary(fix) and fix != ""
  end

  test "a journey provenance that names no canon persona fails with a broken citation" do
    document = """
    ---
    kind: journey
    id: dispatcher-recovery
    status: proposal
    owner: "Fablebook"
    reviewed: "2026-12-20"
    title: "Dispatcher recovery"
    job: "job-dispatcher"
    provenance: ["persona-ghost"]
    steps:
      - title: "Find the failed shipment"
        scenario: "step_story/fixture_step"
    ---
    A driver reports a failed stop.
    """

    setup_journey_canon(document)

    assert {:error,
            %Error{
              type: :broken_citation,
              details: %{
                journey_id: "dispatcher-recovery",
                key: "provenance",
                value: ["persona-ghost"],
                fix: fix
              }
            }} = Catalog.build(JourneyBook)

    assert is_binary(fix) and fix != ""
  end

  test "a journey step without a scenario fails with canon_invalid naming the step" do
    document = """
    ---
    kind: journey
    id: dispatcher-recovery
    status: proposal
    owner: "Fablebook"
    reviewed: "2026-12-20"
    title: "Dispatcher recovery"
    job: "job-dispatcher"
    provenance: ["persona-dispatcher"]
    steps:
      - title: "No scenario here"
    ---
    A driver reports a failed stop.
    """

    setup_journey_canon(document)

    assert {:error,
            %Error{
              type: :canon_invalid,
              details: %{
                journey_id: "dispatcher-recovery",
                step: %{number: 1, title: "No scenario here"},
                key: "scenario",
                fix: fix
              }
            }} = Catalog.build(JourneyBook)

    assert is_binary(fix) and fix != ""
  end

  test "two steps referencing the same Scenario fail with canon_invalid" do
    document = """
    ---
    kind: journey
    id: dispatcher-recovery
    status: proposal
    owner: "Fablebook"
    reviewed: "2026-12-20"
    title: "Dispatcher recovery"
    job: "job-dispatcher"
    provenance: ["persona-dispatcher"]
    steps:
      - title: "First"
        scenario: "step_story/fixture_step"
      - title: "Second"
        scenario: "step_story/fixture_step"
    ---
    A driver reports a failed stop.
    """

    setup_journey_canon(document)

    assert {:error,
            %Error{
              type: :canon_invalid,
              details: %{
                journey_id: "dispatcher-recovery",
                step: %{number: 2, title: "Second"},
                key: "scenario",
                value: "step_story/fixture_step",
                fix: fix
              }
            }} = Catalog.build(JourneyBook)

    assert is_binary(fix) and fix != ""
  end

  test "a journey entry with an unknown kind is rejected naming kind and value" do
    document = """
    ---
    kind: banana
    id: dispatcher-recovery
    status: proposal
    owner: "Fablebook"
    reviewed: "2026-12-20"
    title: "Dispatcher recovery"
    job: "job-dispatcher"
    provenance: ["persona-dispatcher"]
    steps:
      - title: "Find the failed shipment"
        scenario: "step_story/fixture_step"
    ---
    A driver reports a failed stop.
    """

    setup_journey_canon(document)

    assert {:error,
            %Error{
              type: :canon_invalid,
              details: %{key: "kind", value: "banana", file: file, fix: fix}
            }} = Catalog.build(JourneyBook)

    assert file =~ "dispatcher-recovery.md"
    assert is_binary(fix) and fix != ""
  end

  defp setup_journey_canon(document) do
    dir = "test/fixtures/tmp_journey"
    File.rm_rf!(dir)
    File.mkdir_p!(Path.join(dir, "canon"))
    File.cp_r!("test/fixtures/canon/brand", Path.join([dir, "canon", "brand"]))
    File.cp_r!("test/fixtures/canon/product", Path.join([dir, "canon", "product"]))
    File.cp!("test/fixtures/canon/provenance.json", Path.join([dir, "canon", "provenance.json"]))
    File.mkdir_p!(Path.join([dir, "canon", "product", "journeys"]))

    File.write!(
      Path.join([dir, "canon", "product", "journeys", "dispatcher-recovery.md"]),
      document
    )

    on_exit(fn -> File.rm_rf(dir) end)
  end
end

defmodule Fablebook.CatalogTest.MetadataSubject do
  @moduledoc false

  use Phoenix.Component

  attr :label, :string, default: "Metadata fixture"
  def render(assigns), do: ~H"<span>{@label}</span>"
end

defmodule Fablebook.CatalogTest.MetadataBook do
  @moduledoc false

  def __fablebook_book__ do
    %{
      id: "metadata_fixture",
      title: "Metadata fixture",
      description: "Compiled Story metadata fixture.",
      path: "/admin/dev/fablebook",
      story_modules: [Fablebook.CatalogTest.MetadataBook.AuthoredStory]
    }
  end
end

defmodule Fablebook.CatalogTest.MetadataBook.AuthoredStory do
  @moduledoc false

  alias Fablebook.CatalogTest.MetadataSubject

  use Fablebook.Story,
    subject: &MetadataSubject.render/1,
    tier: :screen,
    controls: %{density: [:compact, :comfortable]},
    waiver: %{reason: "Retained as Story declaration metadata."}

  @scenario title: "Metadata state",
            desc: "The authored metadata fixture has a stable situation.",
            persona: "ops-lead",
            job: ["JOB-01", "JOB-02"],
            twin: "fr-dispatch",
            state: :intl,
            group: "Metadata",
            tags: ["source-backed", "important"]
  def default, do: %{attrs: %{label: "Metadata fixture"}}
end

defmodule Fablebook.CatalogTest.SectionSubject do
  @moduledoc false

  use Phoenix.Component

  attr :label, :string, default: "Section fixture"
  def render(assigns), do: ~H"<span>{@label}</span>"
end

defmodule Fablebook.CatalogTest.OtherSectionSubject do
  @moduledoc false

  use Phoenix.Component

  attr :label, :string, default: "Other section fixture"
  def render(assigns), do: ~H"<span>{@label}</span>"
end

defmodule Fablebook.CatalogTest.FallbackSubject do
  @moduledoc false

  use Phoenix.Component

  attr :label, :string, default: "Fallback fixture"
  def render(assigns), do: ~H"<span>{@label}</span>"
end

defmodule Fablebook.CatalogTest.PlainSubject do
  @moduledoc false

  use Phoenix.Component

  attr :label, :string, default: "Plain fixture"
  def render(assigns), do: ~H"<span>{@label}</span>"
end

defmodule Fablebook.CatalogTest.SectionBook.OperatorOne do
  @moduledoc false

  alias Fablebook.CatalogTest.SectionSubject

  use Fablebook.Story,
    subject: &SectionSubject.render/1,
    tier: :screen,
    section: "Operator console",
    state_classes: [:happy, :error]

  @scenario title: "Operator one",
            desc: "A sectioned Story with a waived Scenario.",
            waiver: %{reason: "Not product content."}
  def default, do: %{attrs: %{label: "Operator one"}}
end

defmodule Fablebook.CatalogTest.SectionBook.OperatorTwo do
  @moduledoc false

  alias Fablebook.CatalogTest.OtherSectionSubject

  use Fablebook.Story,
    subject: &OtherSectionSubject.render/1,
    tier: :screen,
    section: "Operator console"

  @scenario title: "Operator two", desc: "A second Story in the same section."
  def default, do: %{attrs: %{label: "Operator two"}}
end

defmodule Fablebook.CatalogTest.SectionBook.Fallback do
  @moduledoc false

  alias Fablebook.CatalogTest.FallbackSubject

  use Fablebook.Story,
    subject: &FallbackSubject.render/1,
    tier: :screen

  @scenario title: "Fallback", desc: "An ungrouped Story keeps its declaration section."
  def default, do: %{attrs: %{label: "Fallback"}}
end

defmodule Fablebook.CatalogTest.SectionBook do
  @moduledoc false

  alias Fablebook.CatalogTest.{
    FallbackSubject,
    OtherSectionSubject,
    PlainSubject,
    SectionSubject
  }

  def __fablebook_book__ do
    %{
      id: "section_fixture",
      title: "Section fixture",
      description: "Story section, state classes and waiver fixture.",
      path: "/admin/dev/fablebook",
      story_modules: [
        Fablebook.CatalogTest.SectionBook.OperatorOne,
        Fablebook.CatalogTest.SectionBook.OperatorTwo,
        Fablebook.CatalogTest.SectionBook.Fallback
      ],
      components: [
        component("operator_one", SectionSubject, "Board"),
        component("operator_two", OtherSectionSubject, "Board"),
        component("plain_board", PlainSubject, "Board"),
        component("plain_dispatcher", PlainSubject, "Dispatcher"),
        component("fallback_component", FallbackSubject, "Dispatcher")
      ]
    }
  end

  defp component(id, module, section) do
    %{
      id: id,
      subject: %{module: module, function: :render, arity: 1},
      tier: :screen,
      section: section
    }
  end
end

defmodule Fablebook.CatalogTest.JourneyBook do
  @moduledoc false

  def __fablebook_book__ do
    %{
      id: "journey_fixture",
      title: "Journey fixture",
      description: "Compiled journey resolver fixture.",
      path: "/admin/dev/fablebook",
      story_modules: [Fablebook.CatalogTest.JourneyBook.StepStory],
      canon: [
        brand: "test/fixtures/tmp_journey/canon/brand",
        product: "test/fixtures/tmp_journey/canon/product"
      ]
    }
  end
end

defmodule Fablebook.CatalogTest.JourneyBook.StepStory do
  @moduledoc false

  alias Fablebook.CanonFixtures.JourneySubject

  use Fablebook.Story,
    subject: &JourneySubject.render/1,
    tier: :primitive

  @scenario title: "Fixture step",
            desc: "A resolvable Scenario for the journey resolver cases.",
            persona: "persona-dispatcher",
            job: "job-dispatcher"
  def fixture_step, do: %{attrs: %{label: "Fixture step"}}
end
