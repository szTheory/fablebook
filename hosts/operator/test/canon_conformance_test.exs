defmodule OperatorHost.CanonConformanceTest do
  @moduledoc false

  use ExUnit.Case, async: false

  alias Fablebook.{Catalog, Render}

  @app_css Path.expand("../priv/static/assets/app.css", __DIR__)

  @collected_properties ~w(color background background-color font-size font-weight line-height
                           gap margin margin-top margin-right margin-bottom margin-left
                           padding padding-top padding-right padding-bottom padding-left)

  # Component-geometry exceptions, scoped to the properties this file collects.
  # Each entry is {property, value}, spelled exactly as it appears in app.css.
  @exceptions [
    # wordmark
    {"font-size", "22px"},
    # rail group and column head
    {"line-height", "14px"},
    # rows, chips, notes, pager and notice
    {"line-height", "18px"},
    # shipment id
    {"line-height", "20px"},
    # wordmark
    {"line-height", "22px"},
    # search control vertical padding
    {"padding", "6px"},
    # search and filter control horizontal padding
    {"padding", "10px"},
    # visually hidden route, driver and window
    {"margin", "-1px"}
  ]

  @skipped_values ~w(0 auto inherit currentColor transparent none initial unset)

  setup_all do
    assert {:ok, catalog} = Catalog.build(OperatorHost.Book)
    %{catalog: catalog, canon: catalog.canon}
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

  describe "rendered-board conformance" do
    test "every rendered value in the ten DispatchBoard Scenarios is canon or an explicit exception",
         %{catalog: catalog, canon: canon} do
      {colors, dimensions} = canon_values(canon.tokens)
      types = canon_type_values(canon.tokens)
      css = board_css()

      violations =
        catalog
        |> board_markup()
        |> Enum.flat_map(&rendered_violations(&1, css, colors, types, dimensions))
        |> Enum.uniq()

      assert violations == [], "non-canon rendered values: #{inspect(violations)}"
    end

    test "a seeded undeclared rendered value fails", %{canon: canon} do
      {colors, dimensions} = canon_values(canon.tokens)
      types = canon_type_values(canon.tokens)
      css = board_css() <> "\n.lx-seeded { color: #123456; font-size: 37px; }\n"

      violations =
        rendered_violations(~s(<div class="lx-seeded"></div>), css, colors, types, dimensions)

      assert {"lx-seeded", "color", "#123456"} in violations
      assert {"lx-seeded", "font-size", "37px"} in violations
    end

    test "the Signal hexes appear zero times in the board CSS and the rendered markup",
         %{catalog: catalog} do
      css = board_css()
      refute css =~ ~r/#f0501e|#ff6a3d/i

      for markup <- board_markup(catalog) do
        refute markup =~ ~r/#f0501e|#ff6a3d/i
      end
    end
  end

  defp board_markup(catalog) do
    for story <- catalog.stories,
        story.id == "dispatch_board",
        scenario <- story.scenarios do
      {:ok, iodata} = Render.render(scenario, %{}, :canvas)
      IO.iodata_to_binary(iodata)
    end
  end

  defp board_css do
    [_before, board] = String.split(File.read!(@app_css), ".lx-board,", parts: 2)
    ".lx-board," <> board
  end

  defp rendered_violations(markup, css, colors, types, dimensions) do
    rules = css_rules(css)
    block = block_map(css)

    for class <- class_tokens(markup),
        {selector, declarations} <- rules,
        rule_references_class?(selector, class),
        {property, raw_value} <- block_declarations(declarations),
        property in @collected_properties,
        value <- raw_value |> resolve_vars(block) |> String.split(~r/\s+/, trim: true),
        not skipped_value?(value),
        not allowed_value?(property, value, colors, types, dimensions),
        do: {class, property, value}
  end

  defp css_rules(css) do
    ~r/([^{}@]+)\{([^{}]*)\}/s
    |> Regex.scan(css)
    |> Enum.map(fn [_, selector, declarations] -> {String.trim(selector), declarations} end)
  end

  defp block_map(css) do
    {light, dark} = declaration_blocks(css)
    Map.merge(Map.new(block_declarations(light)), Map.new(block_declarations(dark)))
  end

  defp resolve_vars(value, block) do
    Enum.reduce(1..8, value, fn _, current ->
      resolved =
        Regex.replace(~r/var\((--lx-[a-z0-9-]+)\)/, current, fn _, name ->
          Map.get(block, name, "var(#{name})")
        end)

      if resolved == current, do: current, else: resolved
    end)
  end

  defp rule_references_class?(selector, class) do
    Regex.match?(~r/(?<![\w-])\.#{Regex.escape(class)}(?![\w-])/, selector)
  end

  defp class_tokens(markup) do
    ~r/class="([^"]*)"/
    |> Regex.scan(markup, capture: :all_but_first)
    |> Enum.flat_map(fn [classes] -> String.split(classes, ~r/\s+/, trim: true) end)
    |> Enum.uniq()
  end

  defp skipped_value?(value), do: value in @skipped_values

  defp allowed_value?("color", value, colors, _types, _dimensions),
    do: MapSet.member?(colors, String.downcase(value))

  defp allowed_value?("background", value, colors, _types, _dimensions),
    do: MapSet.member?(colors, String.downcase(value))

  defp allowed_value?("background-color", value, colors, _types, _dimensions),
    do: MapSet.member?(colors, String.downcase(value))

  defp allowed_value?("font-size", value, _colors, types, _dimensions),
    do: MapSet.member?(types.sizes, value) or exception?("font-size", value)

  defp allowed_value?("font-weight", value, _colors, types, _dimensions),
    do: MapSet.member?(types.weights, value)

  defp allowed_value?("line-height", value, _colors, types, _dimensions),
    do: MapSet.member?(types.line_heights, value) or exception?("line-height", value)

  defp allowed_value?(property, value, _colors, _types, dimensions)
       when property in ~w(gap margin margin-top margin-right margin-bottom margin-left
                           padding padding-top padding-right padding-bottom padding-left),
       do: MapSet.member?(dimensions, value) or exception?(property, value)

  defp exception?(property, value), do: {property, value} in @exceptions

  defp canon_type_values(tokens) do
    entries =
      for {_path, %{type: "typography", value: value}} <- tokens do
        %{
          size: "#{value["fontSize"]["value"]}#{value["fontSize"]["unit"]}",
          weight: Integer.to_string(value["fontWeight"]),
          line_heights: line_heights(value["lineHeight"])
        }
      end

    %{
      sizes: MapSet.new(entries, & &1.size),
      weights: MapSet.new(entries, & &1.weight),
      line_heights: entries |> Enum.flat_map(& &1.line_heights) |> MapSet.new()
    }
  end

  defp line_heights(number) when is_number(number), do: [to_string(number)]
  defp line_heights(%{"value" => value, "unit" => unit}), do: ["#{value}#{unit}"]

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
    [light] = Regex.run(~r/\.lx-board(?:,[^{]*)?\s*\{([^{}]*)\}/s, css, capture: :all_but_first)

    [dark] =
      Regex.run(~r/\.lx-board\[data-scheme="dark"\](?:,[^{]*)?\s*\{([^{}]*)\}/s, css, capture: :all_but_first)

    {light, dark}
  end

  defp block_declarations(block) do
    block
    |> String.split(";")
    |> Enum.flat_map(fn declaration ->
      case Regex.run(~r/\A\s*([a-zA-Z0-9-]+)\s*:\s*(.+?)\s*\z/s, declaration) do
        [_, name, value] -> [{name, String.trim(value)}]
        nil -> []
      end
    end)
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
