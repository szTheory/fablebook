defmodule Fablebook.Bundle.BuilderTest do
  use ExUnit.Case, async: true

  @moduletag :tmp_dir

  alias Fablebook.Bundle.{Builder, Publish, Redact}
  alias Fablebook.BundleFixtures.RootBook
  alias Fablebook.Catalog

  @ids %{"book" => "bundle_fixture", "story" => "journeys/badge", "scenario" => "ready"}

  defp entry(book \\ RootBook, ids \\ @ids) do
    {:ok, catalog} = Catalog.load(book, "bundle")
    {:ok, entry} = Catalog.resolve(catalog, ids["book"], ids["story"], ids["scenario"])
    entry
  end

  defp context(extra \\ []) do
    Redact.new(
      Keyword.merge([env: %{}, cwd: "/work/bundle", build_path: "/work/bundle/_build"], extra)
    )
  end

  defp options(extra \\ []),
    do: Keyword.merge([redact: context(), project_root: File.cwd!()], extra)

  defp build!(entry \\ entry(), extra \\ []) do
    assert {:ok, built} = Builder.build(%{ids: @ids, entry: entry}, options(extra))
    built
  end

  defp publish!(built, tmp_dir) do
    ctx = context()
    cwd = File.cwd!()

    assert {:ok, destination} =
             Publish.resolve(Path.join(tmp_dir, "out"), %{root: tmp_dir, cwd: cwd})

    options = %{
      root: tmp_dir,
      cwd: cwd,
      verify: fn name, bytes -> Redact.verify_artifact(ctx, name, bytes) end
    }

    assert :ok = Publish.write(destination, built, options)
    destination
  end

  test "one Scenario goes from catalog entry to published files", %{tmp_dir: tmp_dir} do
    destination = publish!(build!(), tmp_dir)
    json = destination |> Path.join("bundle.json") |> File.read!() |> :json.decode()
    markdown = File.read!(Path.join(destination, "BUNDLE.md"))

    assert json["schema"] == "fablebook.bundle/1"
    assert json["capture"] == "no-browser"
    assert json["checks"]["browser"] == "not-run"
    assert json["ids"] == @ids
    assert json["files"] == %{"markdown" => "BUNDLE.md", "json" => "bundle.json"}
    assert json["scenario_source"]["file"] == "test/support/fablebook/bundle_fixtures.ex"
    assert is_integer(json["scenario_source"]["line"])

    assert json["citations"] == [
             %{"kind" => "persona", "id" => "reviewer-v1"},
             %{"kind" => "job", "id" => "JOB-01"}
           ]

    assert %{"status" => "present", "declaration" => declaration} = json["contract"]
    assert declaration["component"] == "Fablebook.BundleFixtures.Badge.badge/1"

    assert [%{"name" => "label", "required" => true, "doc" => "Visible badge text."}] =
             Enum.map(declaration["attrs"], &Map.take(&1, ["name", "required", "doc"]))

    assert [%{"name" => "inner_block"}] = declaration["slots"]

    assert json["markup"] =~ ~s(<span class="badge" data-kind="status">Ready</span>)

    assert json["render_digest"] ==
             :crypto.hash(:sha256, json["markup"]) |> Base.encode16(case: :lower)

    assert json["est_tokens"] == div(byte_size(markdown) + 3, 4)

    assert String.starts_with?(markdown, "# Fablebook Scenario Bundle\n")
    assert markdown =~ "- Capture: no-browser"
    assert markdown =~ "| persona | `reviewer-v1` |"
  end

  test "generic defaults are exact when no enrichment is given" do
    entry = entry()
    %{data: data} = build!(entry)

    assert data["task"] == "Review the rendered Scenario against its Contract."

    assert data["situation"] == %{
             "text" => entry.description,
             "authored" => true,
             "supporting_citations" => []
           }

    assert data["checks"] == %{
             "uncaptured_evidence" => "not-run",
             "stale_evidence" => "not-run",
             "browser" => "not-run",
             "reproducibility" => "not-run"
           }

    assert Enum.sort(Map.keys(data)) ==
             Enum.sort(~w(schema ids scenario_source task situation contract markup
                          render_digest citations files checks est_tokens capture))
  end

  test "a Scenario without citations says so" do
    ids = %{@ids | "scenario" => "quiet"}
    {:ok, built} = Builder.build(%{ids: ids, entry: entry(RootBook, ids)}, options())

    assert built.data["citations"] == []
    assert built.markdown =~ "No citations declared."
    refute built.markdown =~ "Authored framing"
  end

  test "two builds are byte-identical" do
    first = build!()
    second = build!()

    assert first.markdown == second.markdown
    assert first.json == second.json
  end

  test "the render digest is taken over the final markup" do
    %{data: data} = build!()

    assert data["render_digest"] == Builder.digest(data["markup"])
    refute Map.has_key?(data, "content_digest")
  end
end
