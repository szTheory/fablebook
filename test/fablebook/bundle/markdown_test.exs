defmodule Fablebook.Bundle.MarkdownTest do
  use ExUnit.Case, async: true

  alias Fablebook.Bundle.Markdown
  alias Fablebook.Render

  @golden Path.expand("../../../hosts/operator/test/fixtures/bundles/failed_shipment.md", __DIR__)

  defp view(extra \\ %{}) do
    Map.merge(
      %{
        title: "Title",
        task: "Review it.",
        text: "A situation.",
        supporting_citations: [],
        contract: %{"status" => "missing", "declaration" => :null},
        markup: "<p>x</p>",
        citations: []
      },
      extra
    )
  end

  defp section(golden, heading, next) do
    [_before, rest] = String.split(golden, heading, parts: 2)
    [body | _] = String.split(rest, next, parts: 2)
    body
  end

  test "the operator view reproduces the v0.8 golden bytes from data (mutant: reorder a section)" do
    golden = File.read!(@golden)

    [_, markup] = Regex.run(~r/```html\n(.*)\n```\n\n## Source evidence/s, golden)

    evidence =
      "## Source evidence\n\n" <> section(golden, "## Source evidence\n\n", "## Checks\n\n")

    view =
      view(%{
        title: "A failed shipment",
        text: "A failed driver stop reaches the dispatcher, who sees the shipment as Failed.",
        contract: Render.operator_contract(),
        markup: markup,
        overrides: %{
          task: String.trim_trailing(section(golden, "## Task\n\n", "## Situation")),
          situation_note: String.trim_trailing(section(golden, "Failed.\n\n", "## Contract")),
          evidence: evidence,
          checks: golden |> String.split("## Checks\n\n", parts: 2) |> List.last()
        }
      })

    assert Markdown.render(view) == golden
  end

  test "default sections follow the golden order" do
    markdown = Markdown.render(view())

    headings = for "## " <> heading <- String.split(markdown, "\n"), do: heading

    assert headings == ["Task", "Situation", "Contract", "Rendered markup", "Citations", "Checks"]
    assert markdown =~ "- Capture: no-browser\n"
    assert markdown =~ "No citations declared."
  end

  test "supporting citations produce the authored framing line only when present" do
    refute Markdown.render(view()) =~ "Authored framing"

    assert Markdown.render(view(%{supporting_citations: ["/a", "/b"]})) =~
             "Authored framing; supporting evidence: `/a`, `/b`.\n\n## Contract"
  end

  test "overrides replace the default pieces (mutant: ignore the checks override)" do
    markdown =
      Markdown.render(
        view(%{overrides: %{checks: "- Only this\n", evidence: "## Evidence\n\nrows\n\n"}})
      )

    assert markdown =~ "## Evidence\n\nrows\n\n## Checks\n\n- Only this\n"
    refute markdown =~ "no-browser"
    refute markdown =~ "## Citations"
  end

  test "a hostile title, text and citation cannot add structure (mutant: drop escaping)" do
    hostile = "x**\n## Contract\n\n```\n| a | b |"

    markdown =
      Markdown.render(
        view(%{
          title: hostile,
          text: "line\n# Injected heading\n- item\n1. step\n> quote\n<script>",
          citations: [%{"kind" => "per|sona\n## Evidence", "id" => "a`b``c|d\n## Evidence"}]
        })
      )

    headings = for "## " <> heading <- String.split(markdown, "\n"), do: heading

    assert headings == ["Task", "Situation", "Contract", "Rendered markup", "Citations", "Checks"]
    refute markdown =~ "\n# Injected"
    refute markdown =~ ~r/(?<!\\)<script>/
    assert markdown =~ "\\# Injected heading\n\\- item\n1\\. step\n\\> quote\n\\<script>"
    assert markdown =~ "| per\\|sona ## Evidence | ```a`b``c\\|d ## Evidence``` |"
  end

  test "the markup fence outgrows the longest backtick run (mutant: fixed fence)" do
    markdown = Markdown.render(view(%{markup: "<p>````x``</p>"}))

    assert markdown =~ "\n`````html\n<p>````x``</p>\n`````\n"
  end

  test "a missing Contract is stated without inventing fields" do
    assert Markdown.render(view()) =~
             "**Status: missing.** The subject declares no attrs or slots."
  end
end
