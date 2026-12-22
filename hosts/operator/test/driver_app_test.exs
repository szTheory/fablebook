defmodule OperatorHost.DriverAppTest do
  use ExUnit.Case, async: false

  import Phoenix.ConnTest
  import Phoenix.LiveViewTest

  alias Fablebook.Catalog

  @endpoint OperatorHost.Endpoint
  @driver_scenario "/admin/dev/fablebook/canvas/operator/driver_app/driver_next_stop"
  @app_css Path.expand("../priv/static/assets/app.css", __DIR__)

  @driver_font_sizes ~w(16px 17px 20px 24px)
  @driver_font_weights ~w(400 600)
  @driver_line_heights ~w(22px 26px 28px 30px)
  @driver_min_heights ~w(56px 640px)
  @driver_radii ["2px", "var(--lx-radius-driver)"]
  @driver_states ~w(driver_next_stop driver_completed driver_empty driver_loading
                    driver_offline driver_long driver_many driver_boundary)

  @shared_roles ~w(--lx-paper --lx-panel --lx-ink --lx-secondary --lx-hairline
                   --lx-control-edge --lx-status-delivered-text --lx-status-delivered-chip
                   --lx-space-1 --lx-space-2 --lx-space-3 --lx-space-4)

  setup_all do
    assert {:ok, catalog} = Catalog.build(OperatorHost.Book)
    %{canon: catalog.canon}
  end

  test "the driver Canvas renders the next stop through the host pipeline" do
    body = get(build_conn(), @driver_scenario) |> html_response(200)

    assert body =~ "data-canvas-document"
    assert length(Regex.scan(~r/class="lx-driver"/, body)) == 1
    assert body =~ ~s(data-screen="stop")
    assert body =~ ~s(data-state="next_stop")
    assert body =~ ~s(data-scheme="light")
    assert body =~ ~s(data-case-id="case-driver-next-stop")
    assert body =~ ~s(data-source-ref="/cases/21")

    assert body =~ "Next stop 7 of 12"
    assert body =~ "Rue de la Gare 4, Lyon"
    assert body =~ "Hand over 3 pallets."
    assert body =~ "Complete stop"
    assert body =~ "Report a problem"
  end

  test "the rendered next-stop fragment carries one heading, the lane and two inert buttons" do
    fragment = render_scenario("driver_next_stop")

    assert length(Regex.scan(~r/<h1\b/, fragment)) == 1
    assert length(Regex.scan(~r/data-stop="[a-z]+"/, fragment)) == 5
    assert length(Regex.scan(~r/<button\b/, fragment)) == 2

    assert fragment =~ ~s(aria-disabled="true")
    assert fragment =~ ~s(tabindex="-1")
    refute fragment =~ ~r/\bstyle\s*=/
    refute fragment =~ ~r/\bphx-[a-z]/
    refute fragment =~ ~r/\bJS\./
  end

  test "the driver CSS section sits before the board block" do
    css = File.read!(@app_css)
    {driver_offset, _} = :binary.match(css, ".lx-driver")
    {board_offset, _} = :binary.match(css, ".lx-board {")

    assert driver_offset < board_offset
  end

  test "the completed stop keeps the address, shows the Delivered chip and advances the lane" do
    fragment = render_scenario("driver_completed")

    assert one_heading?(fragment)
    assert fragment =~ "Stop 7 of 12"
    assert fragment =~ "Rue de la Gare 4, Lyon"
    assert fragment =~ ~s(class="lx-driver-status")
    assert fragment =~ "Delivered"
    assert length(Regex.scan(~r/data-stop="done"/, fragment)) == 1
    assert length(Regex.scan(~r/data-stop="next"/, fragment)) == 1
    assert length(Regex.scan(~r/<button\b/, fragment)) == 0
  end

  test "the empty route says nothing more than the two sentences" do
    fragment = render_scenario("driver_empty")

    assert one_heading?(fragment)
    assert fragment =~ "No stops today."
    assert fragment =~ "Rest well."
    assert length(Regex.scan(~r/<button\b/, fragment)) == 0
    assert length(Regex.scan(~r/data-stop="/, fragment)) == 0
    refute fragment =~ "lx-driver-label"
    refute fragment =~ ~s(role="status")
    refute fragment =~ ~s(role="alert")
    refute fragment =~ "aria-live"
  end

  test "the loading route shows static skeleton bars and five squares, never a spinner" do
    fragment = render_scenario("driver_loading")

    assert fragment =~ ~s(aria-busy="true")
    assert fragment =~ "Loading your stops"
    assert length(Regex.scan(~r/data-bar="address"/, fragment)) == 1
    assert length(Regex.scan(~r/data-bar="instruction"/, fragment)) == 1
    assert length(Regex.scan(~r/data-bar="button"/, fragment)) == 1
    assert length(Regex.scan(~r/data-stop="skeleton"/, fragment)) == 5
    assert length(Regex.scan(~r/<h1\b/, fragment)) == 0
    refute fragment =~ "spinner"
  end

  test "the offline route alerts with the saved-on-phone hint and an inert retry" do
    fragment = render_scenario("driver_offline")

    assert one_heading?(fragment)
    assert fragment =~ ~s(role="alert")
    assert fragment =~ "No signal."
    assert fragment =~ "Your stops are saved on this phone."
    assert fragment =~ "Try again"
    assert fragment =~ ~s(aria-disabled="true")
    refute fragment =~ "lx-driver-label"
    assert length(Regex.scan(~r/<button\b/, fragment)) == 1
  end

  test "the long state renders both German lines and the German action" do
    fragment = render_scenario("driver_long")

    assert one_heading?(fragment)
    assert fragment =~ ~s(data-state="long")
    assert fragment =~ "Zustellfenster überschritten"
    assert fragment =~ "Rückfrage beim Disponenten offen. Bitte anrufen."
    assert fragment =~ "Disponent anrufen"
    assert length(Regex.scan(~r/lang="de"/, fragment)) == 3
  end

  test "the many route shows the position label with no instruction" do
    fragment = render_scenario("driver_many")

    assert one_heading?(fragment)
    assert fragment =~ "Stop 12 of 41"
    assert fragment =~ "Rue de la Gare 4, Lyon"
    refute fragment =~ "lx-driver-instruction"
    assert length(Regex.scan(~r/data-stop="next"/, fragment)) == 1
  end

  test "the boundary stop says nothing in the address position and carries one lane square" do
    fragment = render_scenario("driver_boundary")

    assert one_heading?(fragment)
    assert fragment =~ "Stop 41 of 41"
    assert fragment =~ "Last stop."
    assert fragment =~ "Then you are done."
    refute fragment =~ "Rue de la Gare"
    assert length(Regex.scan(~r/data-stop="/, fragment)) == 1
    assert length(Regex.scan(~r/<button\b/, fragment)) == 1
  end

  test "the driver CSS uses only the declared type, weight, line-height and target values" do
    css = driver_css()

    assert Enum.all?(css_values(css, "font-size"), &(&1 in @driver_font_sizes))
    assert Enum.all?(css_values(css, "font-weight"), &(&1 in @driver_font_weights))
    assert Enum.all?(css_values(css, "line-height"), &(&1 in @driver_line_heights))
    assert Enum.all?(css_values(css, "min-height"), &(&1 in @driver_min_heights))
    assert Enum.all?(css_values(css, "border-radius"), &(&1 in @driver_radii))

    assert css_declaration(css, ".lx-driver", "max-width") == "440px"
    assert css_declaration(css, ".lx-driver-frame", "min-height") == "640px"
    assert css_declaration(css, ".lx-driver-stop", "width") == "12px"
    assert css_declaration(css, ".lx-driver-stop", "height") == "12px"
    assert css_declaration(css, ".lx-driver-body", "margin-top") == "auto"
  end

  test "the driver section is one container query, never a viewport media query" do
    css = driver_css()

    assert css =~ "@container lx-driver (width < 360px)"
    refute css =~ "@media"
    refute css =~ "white-space: nowrap"
  end

  test "the long-state width rule is the only font-stretch declaration" do
    css = driver_css()

    assert length(Regex.scan(~r/font-stretch:\s*88%/, css)) == 1

    assert css =~
             ~r/\.lx-driver\[data-state="long"\] \.lx-driver-instruction\s*\{[^}]*font-stretch:\s*88%/
  end

  test "every driver role literal is a canon value and the shared roles match the board",
       %{canon: canon} do
    {colors, dimensions} = canon_values(canon.tokens)
    block = driver_light_block(driver_css())

    violations =
      for {name, value} <- block_declarations(block),
          String.starts_with?(name, "--lx-"),
          not var_alias?(value),
          not canon_literal?(value, colors, dimensions),
          do: {name, value}

    assert violations == []

    board = board_light_block()

    for name <- @shared_roles do
      assert block_value(block, name) == block_value(board, name), name
    end
  end

  test "the Signal reference and hex are confined and Steel and Secondary text are absent" do
    css = driver_css()

    [next_rule] = Regex.run(~r/\.lx-driver-stop\[data-stop="next"\]\s*\{[^{}]*\}/s, css)
    assert length(Regex.scan(~r/var\(--lx-signal\)/, next_rule)) == 2
    refute String.replace(css, next_rule, "") =~ "var(--lx-signal)"

    assert length(Regex.scan(~r/#f0501e/i, css)) == 1
    assert driver_light_block(css) =~ ~r/--lx-signal:\s*#f0501e/i
    refute css =~ "--lx-steel"
    refute css =~ ~r/color:\s*var\(--lx-secondary\)/
  end

  test "no rendered driver fragment carries Steel, the Signal hex or an inline style" do
    for id <- @driver_states do
      fragment = render_scenario(id)

      refute fragment =~ "lx-steel"
      refute fragment =~ ~r/#f0501e/i
      refute fragment =~ ~r/\bstyle\s*=/
      refute fragment =~ ~r/\bphx-[a-z]/
      refute fragment =~ ~r/\bJS\./
    end

    assert render_scenario("driver_long") =~ ~s(data-state="long")
  end

  test "the driver CSS guard rejects a seeded type size and a Steel reference" do
    css = driver_css()

    seeded =
      css
      |> String.replace("font-size: 16px;", "font-size: 13px;", global: false)
      |> String.replace("--lx-signal: #f0501e;", "--lx-signal: #f0501e;\n  --lx-steel: #2d4f7c;")

    assert Enum.all?(css_values(css, "font-size"), &(&1 in @driver_font_sizes))
    refute Enum.all?(css_values(seeded, "font-size"), &(&1 in @driver_font_sizes))
    refute css =~ "--lx-steel"
    assert seeded =~ "--lx-steel"
  end

  defp one_heading?(fragment), do: length(Regex.scan(~r/<h1\b/, fragment)) == 1

  defp render_scenario(id) do
    attrs = apply(OperatorHost.Book.DriverApp, String.to_atom(id), []).attrs
    render_component(&OperatorHost.Components.StopScreen.stop/1, attrs)
  end

  defp driver_css do
    [before_board | _] = String.split(File.read!(@app_css), ".lx-board {", parts: 2)
    [_before_driver, driver] = String.split(before_board, ".lx-driver", parts: 2)
    ".lx-driver" <> driver
  end

  defp driver_light_block(css) do
    [block] =
      Regex.run(~r/\.lx-driver\[data-scheme="light"\]\s*\{([^{}]*)\}/s, css,
        capture: :all_but_first
      )

    block
  end

  defp board_light_block do
    [block] =
      Regex.run(~r/\.lx-board \{([^{}]*)\}/s, File.read!(@app_css), capture: :all_but_first)

    block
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

  defp block_value(block, name) do
    Enum.find_value(block_declarations(block), fn {declared, value} ->
      if declared == name, do: value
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

  defp css_values(css, property) do
    ~r/(?:^|[;{\n])\s*#{Regex.escape(property)}\s*:\s*([^;]+);/
    |> Regex.scan(css, capture: :all_but_first)
    |> List.flatten()
    |> Enum.map(&String.trim/1)
  end

  defp css_declaration(css, selector, property) do
    rule_pattern =
      Regex.compile!("(?<![\\w-])#{Regex.escape(selector)}(?![\\w-])[^{}]*\\{([^{}]*)\\}", "s")

    declaration_pattern =
      Regex.compile!("(?:^|[;\\n])\\s*#{Regex.escape(property)}\\s*:\\s*([^;]+);")

    Regex.scan(rule_pattern, css)
    |> Enum.flat_map(fn [_, declarations] ->
      Regex.scan(declaration_pattern, declarations, capture: :all_but_first) |> List.flatten()
    end)
    |> Enum.map(&String.trim/1)
    |> List.first()
  end
end
