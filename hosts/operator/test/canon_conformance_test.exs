defmodule OperatorHost.CanonConformanceTest do
  @moduledoc false

  use ExUnit.Case, async: false

  alias Fablebook.Catalog

  @app_css Path.expand("../priv/static/assets/app.css", __DIR__)

  setup_all do
    assert {:ok, catalog} = Catalog.build(OperatorHost.Book)
    %{canon: catalog.canon}
  end

  describe "declaration-block conformance" do
    test "every --lx-* literal in the two board blocks is a canon color or dimension value",
         %{canon: canon} do
      {colors, dimensions} = canon_values(canon.tokens)

      assert declaration_violations(File.read!(@app_css), colors, dimensions) == []
    end

    test "a seeded raw color or dimension in a --lx-* declaration is rejected", %{canon: canon} do
      {colors, dimensions} = canon_values(canon.tokens)

      seeded = """
      .lx-board {
        --lx-paper: #123456;
        --lx-space-1: 37px;
      }
      .lx-board[data-scheme="dark"] {
        --lx-paper: #123456;
      }
      """

      violations = declaration_violations(seeded, colors, dimensions)

      assert {"--lx-paper", "#123456"} in violations
      assert {"--lx-space-1", "37px"} in violations
    end

    test "var() aliases and non-custom-property declarations are not visited", %{canon: canon} do
      {colors, dimensions} = canon_values(canon.tokens)

      block = """
      --lx-focus: var(--lx-steel);
      --lx-paper: #f4f6f8;
      container: lx-board / inline-size;
      display: flex;
      font-family: "Archivo", system-ui, sans-serif;
      font-size: 13px;
      line-height: 1.4;
      """

      names = block |> block_declarations() |> Enum.map(&elem(&1, 0))
      assert "font-size" in names
      assert "container" in names

      css = ".lx-board {\n" <> block <> "\n}\n.lx-board[data-scheme=\"dark\"] {\n}\n"

      assert declaration_violations(css, colors, dimensions) == []
    end
  end

  defp declaration_violations(css, colors, dimensions) do
    {light, dark} = declaration_blocks(css)

    for block <- [light, dark],
        {name, value} <- block_declarations(block),
        String.starts_with?(name, "--lx-"),
        not var_alias?(value),
        not canon_literal?(value, colors, dimensions),
        do: {name, value}
  end

  defp declaration_blocks(css) do
    [light] = Regex.run(~r/\.lx-board \{([^{}]*)\}/s, css, capture: :all_but_first)

    [dark] =
      Regex.run(~r/\.lx-board\[data-scheme="dark"\] \{([^{}]*)\}/s, css, capture: :all_but_first)

    {light, dark}
  end

  defp block_declarations(block) do
    ~r/(?:^|[;\n])\s*([a-zA-Z0-9-]+)\s*:\s*([^;{}]+);/
    |> Regex.scan(block, capture: :all_but_first)
    |> Enum.map(fn [name, value] -> {name, String.trim(value)} end)
  end

  defp var_alias?(value), do: Regex.match?(~r/\Avar\(--lx-[a-z0-9-]+\)\z/, value)

  defp canon_literal?("#" <> _ = value, colors, _dimensions),
    do: MapSet.member?(colors, String.downcase(value))

  defp canon_literal?(value, _colors, dimensions), do: MapSet.member?(dimensions, value)

  defp canon_values(tokens) do
    colors =
      for {_path, %{type: "color", value: %{hex: hex}}} <- tokens, into: MapSet.new() do
        String.downcase(hex)
      end

    dimensions =
      for {_path, %{type: "dimension", value: %{"value" => value, "unit" => unit}}} <- tokens,
          into: MapSet.new() do
        "#{value}#{unit}"
      end

    {colors, dimensions}
  end
end
