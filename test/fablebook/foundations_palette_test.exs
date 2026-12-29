defmodule Fablebook.CatalogComponents.Foundations.PaletteTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest, only: [render_component: 2]

  alias Fablebook.Canon
  alias Fablebook.CatalogComponents.Foundations.Palette

  setup_all do
    {:ok, canon} =
      Canon.load(%{
        brand: "hosts/operator/design/brand",
        product: "hosts/operator/design/product"
      })

    %{canon: canon, view: Palette.view(canon)}
  end

  test "share/1 reads the share sentence and ignores other descriptions" do
    assert Palette.share(%{description: "Pages and portals. About 58% of a light screen."}) == 58
    assert Palette.share(%{description: "The console. About 60% of a dark screen."}) == 60
    assert Palette.share(%{description: "Secondary text on Paper and Card."}) == nil
    assert Palette.share(%{description: nil}) == nil
    assert Palette.share(%{}) == nil
  end

  test "widths/1 keeps declared shares and gives the one missing color the remainder" do
    assert Palette.widths([58, 24, 10, 4, 4]) == {:declared, [58, 24, 10, 4, 4]}
    assert Palette.widths([58, nil, 10, 4, 4]) == {:declared, [58, 24, 10, 4, 4]}
  end

  test "widths/1 adds decimal shares without float noise" do
    assert Palette.share(%{description: "About 4.5% of a light screen."}) == 4.5
    assert Palette.widths([33.3, 33.3, 33.4]) == {:declared, [33.3, 33.3, 33.4]}
    assert Palette.widths([33.3, 33.3, nil]) == {:declared, [33.3, 33.3, 33.4]}
    assert Palette.widths([58.5, 40.5, nil]) == {:declared, [58.5, 40.5, 1]}
    assert Palette.widths([33.3, 33.3, 33.3]) == {:equal, List.duplicate(100 / 3, 3)}
  end

  test "shares that miss 100 keep every declared sentence and claim no proportion" do
    canon =
      canon([
        token("color.light.paper", "Pages. About 70% of a light screen."),
        token("color.light.card", "Cards. About 29% of a light screen.")
      ])

    assert [%{proportional?: false, segments: segments}] = Palette.view(canon).gamuts

    assert Enum.map(segments, &{&1.share, &1.role}) == [
             {nil, "Pages. About 70% of a light screen."},
             {nil, "Cards. About 29% of a light screen."}
           ]

    html = render_component(&Palette.palette/1, canon: canon)
    refute html =~ "Each band shows how much of a screen a color carries."
  end

  test "widths/1 draws equal segments when a share cannot be known" do
    assert Palette.widths([58, nil, nil, 4, 4]) == {:equal, List.duplicate(20.0, 5)}
    assert Palette.widths([50, 24, 10, 4]) == {:equal, List.duplicate(25.0, 4)}
    assert Palette.widths([60, 40, nil]) == {:equal, List.duplicate(100 / 3, 3)}
    assert Palette.widths([70, 40, nil]) == {:equal, List.duplicate(100 / 3, 3)}
    assert Palette.widths([]) == {:equal, []}
  end

  test "the operator canon declares both schemes' shares in core order", %{view: view} do
    assert [light, dark] = view.gamuts

    assert {light.scheme, light.label, dark.scheme, dark.label} ==
             {"light", "Light", "dark", "Dark"}

    assert Enum.map(light.segments, &{&1.name, &1.share}) ==
             [{"Paper", 58}, {"Card", 24}, {"Ink", 10}, {"Steel", 4}, {"Hairline", 4}]

    assert Enum.map(dark.segments, &{&1.name, &1.share}) ==
             [{"Night", 60}, {"Panel", 24}, {"Fog", 8}, {"Steel light", 4}, {"Night line", 4}]

    assert Enum.map(light.segments, &{&1.x, &1.width}) ==
             [{0, 58}, {58, 24}, {82, 10}, {92, 4}, {96, 4}]

    assert Enum.sum_by(dark.segments, & &1.width) == 100
  end

  test "a role is the description without its share sentence", %{view: view} do
    [light, _dark] = view.gamuts
    [paper | _] = light.segments

    assert paper.role == "The default background: pages, the driver app and the portal."
    assert light.proportional?
    assert paper.path == "color.light.paper"
    assert paper.hex == "#F4F6F8"
  end

  test "a wide segment holds its own name and the narrow ones are called out", %{view: view} do
    [light, dark] = view.gamuts

    assert light.ink == "#1B222C"
    assert dark.ink == "#D5DBE3"
    assert Enum.map(light.segments, & &1.inside?) == [true, true, false, false, false]
    assert Enum.map(dark.segments, & &1.inside?) == [true, true, false, false, false]
    assert Enum.map(light.segments, & &1.row) == [nil, nil, 1, 2, 3]
    assert Enum.map(light.segments, & &1.center) == [29, 70, 87, 94, 98]
    assert {light.rows, dark.rows} == {3, 3}

    wide_ink =
      canon([token("color.light.ink", "About 100% of a light screen.")], ink: "color.light.ink")

    assert [%{segments: [%{share: 100, inside?: false, row: 1}]}] =
             Palette.view(wide_ink).gamuts
  end

  test "a wide segment that ink cannot be read on is called out, widest first" do
    tokens =
      for {name, hex, percent} <- [
            {"paper", "#FFFFFF", 60},
            {"ink", "#111111", 10},
            {"deep", "#2D4F7C", 30}
          ] do
        {path, token} = token("color.light.#{name}", "About #{percent}% of a light screen.")
        {path, %{token | value: %{hex: hex}}}
      end

    assert [%{segments: segments}] = Palette.view(canon(tokens, ink: "color.light.ink")).gamuts

    assert Enum.map(segments, &{&1.name, &1.inside?, &1.row}) ==
             [{"Paper", true, nil}, {"Deep", false, 1}, {"Ink", false, 2}]
  end

  test "callouts before the middle stair down towards the left" do
    tokens = for name <- ~w(a b c d e), do: token("color.light.#{name}")

    assert [%{segments: segments}] = Palette.view(canon(tokens)).gamuts

    assert Enum.map(segments, &{&1.anchor, &1.row}) ==
             [{"start", 2}, {"start", 1}, {"end", 3}, {"end", 4}, {"end", 5}]
  end

  test "the band says each color once and keeps roles and token names disclosed", %{canon: canon} do
    html = render_component(&Palette.palette/1, canon: canon)

    assert length(Regex.scan(~r/(?:>|, )\s*58%/, html)) == 2
    refute html =~ "<dl class=\"foundations-gamut-legend\">"
    assert html =~ "<li>Paper, 58%, #F4F6F8</li>"
    refute html =~ "About 58% of a light screen"

    [_band, values] = String.split(html, "<details", parts: 2)
    assert values =~ "color.light.paper"
    assert values =~ "The default background: pages, the driver app and the portal."
    assert length(Regex.scan(~r/<dt>/, values)) == 34
  end

  test "statuses come out in canon order with a light and a dark chip", %{view: view} do
    assert Enum.map(view.statuses, & &1.word) == ["Delivered", "Delayed", "Failed", "In transit"]

    for status <- view.statuses do
      assert Enum.map(status.chips, & &1.scheme) == ["light", "dark"]
    end

    assert hd(hd(view.statuses).chips) == %{
             scheme: "light",
             chip_path: "color.status.delivered.chip-light",
             chip: "#DCEFE5",
             text_path: "color.status.delivered.text-light",
             text: "#1A6F49"
           }
  end

  test "only the Book's own sentence is printed under the signal colors", %{canon: canon} do
    refute render_component(&Palette.palette/1, canon: canon) =~ ~s(class="foundations-note")

    html =
      render_component(&Palette.palette/1, canon: canon, signal_note: "Blue marks the brand.")

    assert html =~ ~s(<p class="foundations-note">Blue marks the brand.</p>)

    unsignalled =
      render_component(&Palette.palette/1,
        canon: canon([token("color.light.paper")]),
        signal_note: "Blue marks the brand."
      )

    refute unsignalled =~ "Blue marks the brand."
  end

  test "a status chip widens for a word that 96px would cut", %{view: view} do
    assert Enum.map(view.statuses, & &1.width) == [96, 96, 96, 96]

    canon =
      canon([
        token("color.status.awaiting-collection.chip-light"),
        token("color.status.awaiting-collection.text-light")
      ])

    html = render_component(&Palette.palette/1, canon: canon)

    assert html =~ ~r/<svg class="foundations-chip" width="168"/
    assert html =~ ~r/<rect[^>]*width="168" height="24"/
    assert html =~ ~r/<text[^>]*x="84"/
  end

  test "a status chip without both of its tokens is omitted" do
    view =
      Palette.view(
        canon([
          token("color.status.failed.chip-light"),
          token("color.status.failed.text-light"),
          token("color.status.failed.chip-dark"),
          token("color.status.delayed.text-light")
        ])
      )

    assert [%{word: "Failed", chips: [%{scheme: "light"}]}] = view.statuses

    assert Enum.map(view.other, & &1.path) ==
             ["color.status.delayed.text-light", "color.status.failed.chip-dark"]
  end

  test "a color no group names is shown under Supporting colors, never dropped" do
    canon =
      canon([
        token("color.brand.primary", "The main brand color."),
        token("color.signal.warning.light"),
        token("color.status.done.background"),
        token("color.contrast-pairs.body.light.text")
      ])

    assert Enum.map(Palette.view(canon).other, &{&1.name, &1.hex}) == [
             {"Brand · primary", "#111111"},
             {"Signal · warning · light", "#111111"},
             {"Status · done · background", "#111111"}
           ]

    html = render_component(&Palette.palette/1, canon: canon)

    assert html =~ "Supporting colors"
    assert html =~ "The main brand color."

    assert Regex.scan(~r/data-token="([^"]+)"/, html, capture: :all_but_first) == [
             ["color.brand.primary"],
             ["color.signal.warning.light"],
             ["color.status.done.background"]
           ]

    refute html =~ "No color tokens are declared in this canon."
  end

  test "supporting colors are the secondary fields, then Signal and Display accent", %{view: view} do
    assert Enum.map(view.secondary, & &1.name) ==
             ["Slate", "Mist", "Control edge", "Control edge night"]

    assert Enum.map(view.signals, &{&1.name, Enum.map(&1.halves, fn h -> {h.scheme, h.hex} end)}) ==
             [
               {"Signal", [{"Light", "#F0501E"}, {"Dark", "#FF6A3D"}]},
               {"Display accent", [{"Light", "#C23B10"}, {"Dark", "#FF6A3D"}]}
             ]

    assert Enum.all?(view.secondary ++ view.signals, &is_binary(&1.role))
  end

  test "the operator palette draws each of its 34 color tokens once", %{view: view} do
    drawn =
      Enum.flat_map(view.gamuts, fn gamut -> Enum.map(gamut.segments, & &1.path) end) ++
        Enum.map(view.secondary, & &1.path) ++
        Enum.flat_map(view.signals, fn signal -> Enum.map(signal.halves, & &1.path) end) ++
        Enum.flat_map(view.statuses, fn status ->
          Enum.flat_map(status.chips, &[&1.chip_path, &1.text_path])
        end)

    assert view.other == []
    assert length(drawn) == 34
    assert length(Enum.uniq(drawn)) == 34
  end

  test "one undeclared share takes the remainder in the band" do
    view =
      Palette.view(
        canon([
          token("color.light.paper", "About 70% of a light screen."),
          token("color.light.card", "Cards.")
        ])
      )

    assert [%{segments: segments}] = view.gamuts
    assert Enum.map(segments, &{&1.width, &1.share}) == [{70, 70}, {30, 30}]
  end

  test "a decimal share is printed and dropped from the role like a whole one" do
    canon =
      canon([
        token("color.light.paper", "Pages. About 95.5% of a light screen."),
        token("color.light.card", "Cards. About 4.5% of a light screen.")
      ])

    assert [%{proportional?: true, segments: segments}] = Palette.view(canon).gamuts

    assert Enum.map(segments, &{&1.share, &1.role}) == [{95.5, "Pages."}, {4.5, "Cards."}]
  end

  test "two undeclared shares draw equal segments and print no share" do
    view =
      Palette.view(
        canon(
          [
            token("color.light.paper", "About 70% of a light screen."),
            token("color.light.card", "Cards."),
            token("color.light.ink", "Text.")
          ],
          ink: "color.light.ink"
        )
      )

    assert [%{segments: segments}] = view.gamuts
    assert Enum.map(segments, & &1.share) == [nil, nil, nil]
    assert Enum.uniq(Enum.map(segments, & &1.width)) == [100 / 3]
  end

  test "a scheme with no core colors is omitted and no color tokens yield nothing" do
    assert [%{scheme: "dark"}] = Palette.view(canon([token("color.dark.night")])).gamuts

    assert Palette.view(canon([])) ==
             %{gamuts: [], secondary: [], signals: [], statuses: [], other: []}
  end

  test "an inherited description is never printed as a role" do
    {path, inherited} = token("color.secondary.slate", "The token file's own blurb.")
    view = Palette.view(canon([{path, Map.put(inherited, :raw, %{})}]))

    assert [%{role: nil}] = view.secondary
  end

  defp token(path, description \\ nil) do
    {path, %{path: path, type: "color", value: %{hex: "#111111"}, description: description}}
  end

  defp canon(tokens, roles \\ []) do
    schemes =
      case roles[:ink] do
        nil -> %{}
        path -> %{"light" => %{"color" => %{"ink" => %{path: path}}}}
      end

    %{tokens: Map.new(tokens), scheme: %{schemes: schemes}}
  end
end
