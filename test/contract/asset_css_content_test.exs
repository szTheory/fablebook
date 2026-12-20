defmodule Fablebook.Contract.AssetCssContentTest do
  use ExUnit.Case, async: true

  @shipped "priv/static/fablebook.css"
  @shipped_css File.read!(@shipped)

  @required_selectors [
    ".ui-catalog",
    ".catalog-sidebar",
    ".catalog-main",
    ".catalog-navigation-toggle",
    ".book-tree",
    ".book-link",
    ".journey-link",
    ".scenario-list",
    ".scenario-link",
    ".components-tree",
    ".book-view",
    ".journey-view",
    ".screen-view",
    ".scenario-inspector",
    ".scenario-copy-panel",
    ".canvas-shell",
    "#book-canvas",
    "#canvas-status",
    ".canvas-document"
  ]

  @forbidden [
    {~r/^\s*:root\b/, "host theme root"},
    {~r/^\s*@font-face\b/, "font-face declaration"},
    {~r/^\s*body\b/, "page-level body rule"},
    {~r/\.operator-preview\b/, "operator preview class"},
    {~r/\.host-home\b/, "host home class"},
    {~r/\.primary-link\b/, "primary link class"},
    {~r/^\s*\*(?:::?before|::?after)?\s*[,{]/, "top-level universal selector"},
    {~r/^\s*(?:a|h[1-6]|p)(?![.#\w-])\s*[,{:]/, "bare element rule"}
  ]

  test "the shipped stylesheet is non-empty and defines the chrome selectors" do
    assert String.trim(@shipped_css) != "", "#{@shipped} is empty"

    for selector <- @required_selectors do
      assert @shipped_css =~ selector, "#{@shipped} is missing #{selector}"
    end
  end

  test "the shipped stylesheet carries no host or unscoped rules" do
    assert forbidden_hits(@shipped_css) == []
  end

  test "base element rules are re-expressed under .ui-catalog" do
    assert @shipped_css =~
             ~r/\.ui-catalog,\s*\n\.ui-catalog \*[^{]*\{[^}]*box-sizing: border-box;/s

    assert @shipped_css =~ ~r/\.ui-catalog :where\(a\) \{[^}]*text-underline-offset: 0\.18em;/s
    assert @shipped_css =~ ~r/\.ui-catalog :where\(h1\) \{[^}]*font-size: 24px;/s
    assert @shipped_css =~ ~r/\.ui-catalog :where\(h2\) \{[^}]*font-size: 16px;/s
    assert @shipped_css =~ ~r/\.ui-catalog :where\(p\) \{[^}]*margin-top: 0;/s

    assert @shipped_css =~
             ~r/\.ui-catalog :where\([^)]*\):focus-visible[^{]*\{[^}]*outline: 2px solid #17181c;/s
  end

  test "reduced motion is scoped to the chrome and canvas documents" do
    body = media_body(@shipped_css, "@media (prefers-reduced-motion: reduce)")

    selectors =
      body
      |> String.split("{", parts: 2)
      |> hd()
      |> String.split(",")
      |> Enum.map(&String.trim/1)
      |> Enum.reject(&(&1 == ""))

    assert selectors != []

    assert Enum.all?(selectors, &(&1 =~ ~r/^\.(ui-catalog|canvas-document)\b/)),
           "unscoped reduced-motion selector: #{inspect(selectors)}"
  end

  test "braces balance and the mobile block closes before the wide block" do
    assert count(@shipped_css, "{") == count(@shipped_css, "}")

    mobile = media_body(@shipped_css, "@media (max-width: 767px)")

    refute mobile =~ "@media"
    assert mobile =~ ".catalog-navigation-toggle"
    assert mobile =~ ".scenario-inspector.is-open"
    assert mobile =~ ".canvas-document"
  end

  test "the chrome rule order is preserved" do
    assert index(@shipped_css, ".ui-catalog") < index(@shipped_css, ".catalog-sidebar")
    assert index(@shipped_css, ".catalog-sidebar") < index(@shipped_css, ".catalog-main")
    assert index(@shipped_css, ".canvas-shell") < index(@shipped_css, "#canvas-status")
    assert index(@shipped_css, "#canvas-status") < index(@shipped_css, "#book-canvas")
    assert index(@shipped_css, "#book-canvas") < index(@shipped_css, ".canvas-document")
  end

  test "the forbidden-rule helper flags each seeded violation" do
    seeded = """
    :root { color-scheme: light; }
    @font-face { font-family: "Schibsted Grotesk"; }
    body { margin: 0; }
    .operator-preview { color: #d5dbe3; }
    .host-home { padding: 32px; }
    .primary-link { background: #17181c; }
    * { box-sizing: border-box; }
    a { color: inherit; }
    h1 { font-size: 24px; }
    p { margin-top: 0; }
    """

    labels = seeded |> forbidden_hits() |> Enum.map(&elem(&1, 1))

    for expected <- [
          "host theme root",
          "font-face declaration",
          "page-level body rule",
          "operator preview class",
          "host home class",
          "primary link class",
          "top-level universal selector",
          "bare element rule"
        ] do
      assert expected in labels, "the helper missed #{expected}"
    end
  end

  defp forbidden_hits(css) do
    css
    |> String.split("\n")
    |> Enum.with_index(1)
    |> Enum.flat_map(fn {line, number} ->
      for {regex, label} <- @forbidden, Regex.match?(regex, line), do: {number, label}
    end)
  end

  defp media_body(css, header) do
    case :binary.match(css, header) do
      :nomatch ->
        flunk("#{@shipped} has no #{header} block")

      {start, _length} ->
        rest = binary_part(css, start, byte_size(css) - start)
        {open, _length} = :binary.match(rest, "{")

        rest
        |> binary_part(open + 1, byte_size(rest) - open - 1)
        |> take_balanced(1, 0)
    end
  end

  defp take_balanced(binary, _depth, index) when index >= byte_size(binary),
    do: binary_part(binary, 0, index)

  defp take_balanced(binary, depth, index) do
    case :binary.at(binary, index) do
      ?{ -> take_balanced(binary, depth + 1, index + 1)
      ?} when depth == 1 -> binary_part(binary, 0, index)
      ?} -> take_balanced(binary, depth - 1, index + 1)
      _ -> take_balanced(binary, depth, index + 1)
    end
  end

  defp count(string, char), do: string |> String.graphemes() |> Enum.count(&(&1 == char))

  defp index(css, needle) do
    case :binary.match(css, needle) do
      {index, _length} -> index
      :nomatch -> flunk("#{@shipped} has no #{needle}")
    end
  end
end
