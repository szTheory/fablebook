defmodule Fablebook.ManifestTest.AttrsSlotsSubject do
  @moduledoc false
  use Phoenix.Component

  @doc "Renders the attrs and slots Manifest fixture."
  attr :variant, :atom, default: :quiet, doc: "Authored visible variant."
  attr :label, :string, required: true, doc: "Authored visible label."
  slot :inner_block, doc: "Authored inner content."

  slot :items do
    attr :tone, :string, required: true, doc: "Declared item tone."
  end

  def render(assigns) do
    ~H"<article data-variant={@variant}>{@label}{render_slot(@inner_block)}{render_slot(@items)}</article>"
  end
end

defmodule Fablebook.ManifestTest.HeexSubject do
  @moduledoc "HEEx Manifest fixture subject."
  use Phoenix.Component

  def render(assigns), do: ~H"<span>HEEx fixture</span>"
end

defmodule Fablebook.ManifestTest.Book.Alpha do
  @moduledoc false

  alias Fablebook.ManifestTest.AttrsSlotsSubject

  use Fablebook.Story,
    subject: &AttrsSlotsSubject.render/1,
    tier: :primitive

  @scenario title: "Authored attrs and slots",
            desc: "The Manifest retains the full attrs and slots Scenario identity.",
            persona: "reviewer",
            job: ["JOB-02", "JOB-01"],
            state: [:happy, :error],
            tags: ["later", "earlier"]
  def show, do: %{attrs: %{label: "Alpha"}, slots: %{inner_block: "Fixture"}}
end

defmodule Fablebook.ManifestTest.Book.Beta do
  @moduledoc false
  use Phoenix.Component

  alias Fablebook.ManifestTest.HeexSubject

  use Fablebook.Story,
    subject: &HeexSubject.render/1,
    tier: :primitive

  @scenario title: "Authored HEEx",
            desc: "The Manifest retains a separate HEEx Scenario with the same local ID.",
            twin: "sample-twin",
            tags: %{
              "tag-z" => %{"nested-z" => "z", "nested-a" => "a"},
              "tag-a" => "first"
            }
  def show(assigns), do: ~H"<main>Beta</main>"
end

defmodule Fablebook.ManifestTest.Book do
  @moduledoc false

  def __fablebook_book__ do
    %{
      id: "manifest-fixture",
      title: "Manifest fixture",
      description: "An independent compiled Book for deterministic Manifest tests.",
      path: "/dev/fablebook",
      story_modules: [Fablebook.ManifestTest.Book.Beta, Fablebook.ManifestTest.Book.Alpha],
      components: [
        %{
          id: "z-attrs-slots",
          subject: %{
            module: Fablebook.ManifestTest.AttrsSlotsSubject,
            function: :render,
            arity: 1
          },
          tier: :primitive,
          section: "Manifest"
        },
        %{
          id: "a-heex",
          subject: %{module: Fablebook.ManifestTest.HeexSubject, function: :render, arity: 1},
          tier: :primitive,
          section: "Manifest"
        },
        %{
          id: "render-contract",
          subject: %{module: Fablebook.Render, function: :operator_content, arity: 1},
          tier: :screen,
          section: "Rendering"
        }
      ]
    }
  end
end

defmodule Fablebook.ManifestTest do
  use ExUnit.Case, async: true

  alias Fablebook.{Catalog, Error, Manifest}

  @book Fablebook.ManifestTest.Book

  setup do
    root =
      Path.join(
        System.tmp_dir!(),
        "fablebook-manifest-#{System.unique_integer([:positive, :monotonic])}"
      )

    File.mkdir_p!(root)
    on_exit(fn -> File.rm_rf(root) end)
    {:ok, scratch_root: root}
  end

  test "projects stable Book, Story, Scenario, render and source identities" do
    files = manifest_files!()
    index = JSON.decode!(files["index.json"])

    assert Map.keys(files) |> Enum.sort() == ["components.json", "index.json"]
    assert String.ends_with?(files["index.json"], "\n")
    assert String.ends_with?(files["components.json"], "\n")

    assert index["book"] == %{
             "description" => "An independent compiled Book for deterministic Manifest tests.",
             "id" => "manifest-fixture",
             "title" => "Manifest fixture"
           }

    assert Enum.map(index["stories"], & &1["id"]) == ["alpha", "beta"]

    assert Enum.map(index["scenarios"], &{&1["story_id"], &1["scenario_id"]}) == [
             {"alpha", "show"},
             {"beta", "show"}
           ]

    alpha = Enum.find(index["scenarios"], &(&1["story_id"] == "alpha"))
    beta = Enum.find(index["scenarios"], &(&1["story_id"] == "beta"))

    assert alpha["tier"] == "primitive"
    assert alpha["state_class"] == ["error", "happy"]

    assert alpha["citations"] == [
             %{"kind" => "job", "id" => "JOB-01"},
             %{"kind" => "job", "id" => "JOB-02"},
             %{"kind" => "persona", "id" => "reviewer"}
           ]

    assert alpha["tags"] == ["earlier", "later"]
    assert alpha["render_mode"] == "attrs_slots"
    assert alpha["render_evidence"] == %{"status" => "supported"}
    assert alpha["source"]["file"] == "test/fablebook/manifest_test.exs"
    assert is_integer(alpha["source"]["line"])

    assert alpha["url_template"] ==
             "/dev/fablebook/book/manifest-fixture/journey/alpha?scenario={scenario_id}"

    assert beta["render_mode"] == "heex"
    assert beta["render_evidence"] == %{"status" => "supported"}

    assert beta["tags"] == %{
             "tag-a" => "first",
             "tag-z" => %{"nested-a" => "a", "nested-z" => "z"}
           }

    assert files["index.json"] =~
             "\"tag-a\":\"first\",\"tag-z\":{\"nested-a\":\"a\",\"nested-z\":\"z\"}"

    refute files["index.json"] =~ File.cwd!()
    refute files["components.json"] =~ File.cwd!()
  end

  test "projects component contracts in declaration order and reports absent metadata" do
    components =
      manifest_files!()["components.json"] |> JSON.decode!() |> Map.fetch!("components")

    assert Enum.map(components, & &1["id"]) == ["a-heex", "render-contract", "z-attrs-slots"]

    heex = Enum.find(components, &(&1["id"] == "a-heex"))
    assert heex["contract"] == %{"status" => "missing"}
    assert heex["function_doc"] == %{"status" => "unavailable"}

    render_contract = Enum.find(components, &(&1["id"] == "render-contract"))

    assert render_contract["function_doc"] == %{
             "status" => "present",
             "text" =>
               "Renders the shared operator Scenario presentation fragment.\n## Attributes\n\n* `scenario` (`:map`) (required) - Compiled operator Scenario data used by the shared presentational fragment.\n"
           }

    attrs_slots = Enum.find(components, &(&1["id"] == "z-attrs-slots"))
    assert attrs_slots["function_doc"] == %{"status" => "unavailable"}

    assert attrs_slots["contract"]["status"] == "present"
    assert Enum.map(attrs_slots["contract"]["attrs"], & &1["name"]) == ["variant", "label"]
    assert Enum.map(attrs_slots["contract"]["slots"], & &1["name"]) == ["inner_block", "items"]

    items_slot = Enum.find(attrs_slots["contract"]["slots"], &(&1["name"] == "items"))
    assert Enum.map(items_slot["attrs"], & &1["name"]) == ["tone"]

    assert attrs_slots["contract"]["attrs"] |> List.last() |> Map.fetch!("required")

    assert attrs_slots["contract"]["attrs"] |> List.last() |> Map.fetch!("doc") ==
             "Authored visible label."

    assert attrs_slots["contract"]["attrs"] |> hd() |> Map.fetch!("options") == %{
             "default" => "quiet"
           }
  end

  test "permuted collections, nested map keys and independent projections have identical bytes" do
    catalog = catalog!()
    permuted = permute_unordered_inputs(catalog)
    {:ok, expected} = Manifest.files(catalog, File.cwd!())
    assert {:ok, ^expected} = Manifest.files(permuted, File.cwd!())

    projections =
      1..4
      |> Task.async_stream(fn _ -> Manifest.files(permuted, File.cwd!()) end,
        max_concurrency: 4,
        timeout: :infinity
      )
      |> Enum.map(fn {:ok, result} -> result end)

    assert Enum.all?(projections, &(&1 == {:ok, expected}))
  end

  test "unsupported rendering and unavailable provenance remain explicit evidence" do
    catalog = catalog!()

    unsupported =
      Map.update!(catalog, :stories, fn stories ->
        Enum.map(stories, fn
          %{id: "alpha"} = story ->
            update_in(story.scenarios, fn scenarios ->
              Enum.map(scenarios, fn scenario ->
                Map.put(scenario, :subject, %{kind: :module, module: Fablebook.Render})
              end)
            end)

          story ->
            story
        end)
      end)

    {:ok, unsupported_files} = Manifest.files(unsupported, File.cwd!())
    unsupported_index = JSON.decode!(unsupported_files["index.json"])
    unsupported_scenario = Enum.find(unsupported_index["scenarios"], &(&1["story_id"] == "alpha"))

    assert unsupported_scenario["render_mode"] == nil

    assert unsupported_scenario["render_evidence"] == %{
             "status" => "unsupported",
             "reason" => "unsupported_subject"
           }

    missing_source =
      Map.update!(catalog, :stories, fn stories ->
        Enum.map(stories, fn story ->
          story
          |> Map.put(:source, nil)
          |> Map.update!(:scenarios, fn scenarios ->
            Enum.map(scenarios, &Map.put(&1, :source, nil))
          end)
        end)
      end)

    {:ok, missing_files} = Manifest.files(missing_source, File.cwd!())
    missing_index = JSON.decode!(missing_files["index.json"])

    assert Enum.all?(missing_index["stories"], &(&1["source"] == %{"status" => "unavailable"}))
    assert Enum.all?(missing_index["scenarios"], &(&1["source"] == %{"status" => "unavailable"}))
    refute missing_files["index.json"] =~ File.cwd!()
  end

  test "invalid Catalogs and roots return typed evidence errors" do
    assert {:error, %Error{type: :evidence_missing}} = Manifest.files(%{}, File.cwd!())
    assert {:error, %Error{type: :evidence_missing}} = Manifest.files(catalog!(), "relative/root")
  end

  test "writes exactly the canonical pair and verifies the current bytes", %{scratch_root: root} do
    catalog = catalog!()
    directory = Path.join(root, "written")

    assert {:ok, :written} = Manifest.write(directory, catalog, File.cwd!())
    assert :ok = Manifest.check_current(directory, catalog, File.cwd!())
    assert Enum.sort(File.ls!(directory)) == ["components.json", "index.json"]

    expected = Manifest.files(catalog, File.cwd!())
    assert {:ok, expected_files} = expected
    assert File.read!(Path.join(directory, "index.json")) == expected_files["index.json"]

    assert File.read!(Path.join(directory, "components.json")) ==
             expected_files["components.json"]

    assert {:ok, :written} = Manifest.write(directory, catalog, File.cwd!())
    assert :ok = Manifest.check_current(directory, catalog, File.cwd!())
  end

  @tag :manifest_drift
  test "detects stale, missing and mixed pairs without rewriting them", %{scratch_root: root} do
    catalog = catalog!()
    directory = Path.join(root, "drift")
    assert {:ok, :written} = Manifest.write(directory, catalog, File.cwd!())

    index_path = Path.join(directory, "index.json")
    components_path = Path.join(directory, "components.json")
    File.write!(index_path, "stale index\n")

    assert {:error,
            %Error{
              type: :manifest_drift,
              details: %{files: %{"index.json" => "stale"}}
            }} = Manifest.check_current(directory, catalog, File.cwd!())

    assert File.read!(index_path) == "stale index\n"

    assert {:ok, :written} = Manifest.write(directory, catalog, File.cwd!())
    File.rm!(components_path)

    assert {:error,
            %Error{
              type: :manifest_drift,
              details: %{files: %{"components.json" => "missing"}}
            }} = Manifest.check_current(directory, catalog, File.cwd!())

    refute File.exists?(components_path)
    assert {:ok, :written} = Manifest.write(directory, catalog, File.cwd!())

    alternate_catalog =
      catalog
      |> Map.update!(:book, &Map.put(&1, :title, "Changed Manifest fixture"))
      |> Map.update!(:components, fn components ->
        Enum.map(components, fn component ->
          if component.id == "a-heex",
            do: Map.put(component, :id, "changed-heex"),
            else: component
        end)
      end)

    assert {:ok, alternate_files} = Manifest.files(alternate_catalog, File.cwd!())
    File.write!(index_path, alternate_files["index.json"])
    old_components = File.read!(components_path)

    assert {:error,
            %Error{
              type: :manifest_drift,
              details: %{files: %{"components.json" => "stale"}}
            }} = Manifest.check_current(directory, alternate_catalog, File.cwd!())

    assert File.read!(index_path) == alternate_files["index.json"]
    assert File.read!(components_path) == old_components
  end

  test "removes a temporary file when a replacement fails", %{scratch_root: root} do
    directory = Path.join(root, "blocked")
    index_directory = Path.join(directory, "index.json")
    File.mkdir_p!(index_directory)
    File.write!(Path.join(index_directory, "owned.txt"), "fixture")

    assert {:error, %Error{type: :evidence_missing}} =
             Manifest.write(directory, catalog!(), File.cwd!())

    assert File.ls!(directory) == ["index.json"]
    assert File.ls!(index_directory) == ["owned.txt"]
  end

  test "writes and checks independent output directories concurrently", %{scratch_root: root} do
    catalog = catalog!()

    results =
      ["first", "second"]
      |> Task.async_stream(
        fn name ->
          directory = Path.join(root, name)

          with {:ok, :written} <- Manifest.write(directory, catalog, File.cwd!()),
               :ok <- Manifest.check_current(directory, catalog, File.cwd!()) do
            {:ok,
             %{
               "index.json" => File.read!(Path.join(directory, "index.json")),
               "components.json" => File.read!(Path.join(directory, "components.json"))
             }}
          end
        end,
        max_concurrency: 2,
        timeout: :infinity
      )
      |> Enum.map(fn {:ok, result} -> result end)

    assert {:ok, expected} = Manifest.files(catalog, File.cwd!())
    assert results == [{:ok, expected}, {:ok, expected}]
  end

  defp manifest_files! do
    {:ok, files} = Manifest.files(catalog!(), File.cwd!())
    files
  end

  defp catalog! do
    assert {:ok, catalog} = Catalog.build(@book)
    catalog
  end

  defp permute_unordered_inputs(catalog) do
    catalog
    |> Map.update!(:stories, &Enum.map(Enum.reverse(&1), fn story -> permute_story(story) end))
    |> Map.update!(:components, fn components ->
      components
      |> Enum.reverse()
      |> Enum.map(&reverse_map_values/1)
    end)
    |> Map.update!(:book, &reverse_map/1)
  end

  defp permute_story(story) do
    story
    |> reverse_map_values()
    |> Map.update!(:source, &reverse_map/1)
    |> Map.update!(
      :scenarios,
      &Enum.map(Enum.reverse(&1), fn scenario -> permute_scenario(scenario) end)
    )
  end

  defp permute_scenario(scenario) do
    scenario
    |> reverse_map_values()
    |> Map.update!(:source, &reverse_map/1)
    |> Map.update!(:citations, &Enum.reverse/1)
    |> Map.update!(:tags, &permute_tag_map/1)
  end

  defp reverse_map_values(map) do
    Enum.reduce(Enum.reverse(Map.to_list(map)), %{}, fn {key, value}, acc ->
      Map.put(acc, key, value)
    end)
  end

  defp reverse_map(map) when is_map(map), do: reverse_map_values(map)
  defp reverse_map(value), do: value

  defp permute_tag_map(map) when is_map(map), do: reverse_map_values(map)
  defp permute_tag_map(value), do: value
end
