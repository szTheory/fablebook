defmodule Fablebook.CatalogComponents.Foundations.ScaleTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest, only: [render_component: 2]

  alias Fablebook.Canon
  alias Fablebook.CatalogComponents.Foundations.Scale

  setup_all do
    {:ok, canon} =
      Canon.load(%{
        brand: "hosts/operator/design/brand",
        product: "hosts/operator/design/product"
      })

    %{canon: canon, view: Scale.view(canon), css: File.read!("priv/static/fablebook.css")}
  end

  test "the operator canon draws four bars and captions the other space values by number",
       %{view: view} do
    assert Enum.map(view.bars, &{&1.name, &1.value}) ==
             [{"Space 1", "4px"}, {"Space 2", "8px"}, {"Space 3", "12px"}, {"Space 4", "16px"}]

    assert view.rest == ~w(20px 24px 32px 40px 48px 64px 80px)

    assert Enum.map(view.corners, &{&1.name, &1.value, &1.role}) ==
             [{"Console", "4px", "console"}, {"Portal", "6px", nil}, {"Driver app", "8px", nil}]
  end

  test "a spacing column is as wide as its bar when the bar passes 72px", %{canon: canon} do
    assert Enum.map(Scale.view(canon).bars, & &1.width) == ["72", "72", "72", "72"]

    for {value, width} <- [
          {%{"value" => 96, "unit" => "px"}, "96"},
          {%{"value" => 6, "unit" => "rem"}, "6rem"},
          {%{"value" => 1, "unit" => "rem"}, "4.5rem"}
        ] do
      canon = put_in(canon.scheme.schemes["light"]["space"]["space-4"].value, value)

      assert List.last(Scale.view(canon).bars).width == width

      assert render_component(&Scale.scale/1, canon: canon) =~
               ~s(<svg width="#{width}" height="25")
    end
  end

  test "the demo takes the move duration and the enter easing; the rest are listed",
       %{view: view} do
    assert view.demo == %{
             duration: "200 ms",
             easing: "cubic-bezier(0.2, 0.7, 0.3, 1)",
             plays?: true
           }

    assert view.others == [
             "Press 100 ms",
             "Reveal 150 ms",
             "Bar 250 ms",
             "Exit cubic-bezier(0.4, 0, 1, 1)"
           ]
  end

  test "there is no demo without both of its tokens, and the declared one stays listed",
       %{canon: canon} do
    for {missing, kept} <- [
          {"motion.duration.move", "Enter cubic-bezier(0.2, 0.7, 0.3, 1)"},
          {"motion.easing.enter", "Move 200 ms"}
        ] do
      view = Scale.view(%{canon | tokens: Map.delete(canon.tokens, missing)})

      assert view.demo == nil
      assert kept in view.others
    end
  end

  test "a canon whose timing the stylesheet cannot draw rests and claims no motion",
       %{canon: canon} do
    for {path, value, caption} <- [
          {"motion.duration.move", %{"value" => 600, "unit" => "ms"},
           "600 ms · cubic-bezier(0.2, 0.7, 0.3, 1)"},
          {"motion.easing.enter", [0, 0, 1, 1], "200 ms · cubic-bezier(0, 0, 1, 1)"}
        ] do
      other = update_in(canon.tokens[path], &%{&1 | value: value, resolved: nil})
      html = render_component(&Scale.scale/1, canon: other)

      assert html =~ caption
      assert html =~ ~s(class="foundations-motion-block")
      refute html =~ "data-playing"
      refute html =~ "appears and arrives"
      refute html =~ "shown at rest"
    end

    assert render_component(&Scale.scale/1, canon: canon) =~ "data-playing"
  end

  test "the stylesheet moves for the canon's duration with the canon's easing",
       %{canon: canon, css: css} do
    [_, allowed] =
      Regex.run(~r/@media \(prefers-reduced-motion: no-preference\) \{(.*?)\n\}/s, css)

    [_, loop, loops] = Regex.run(~r/animation: foundations-appear (\d+)ms (\d+);/, allowed)
    assert length(Regex.scan(~r/animation: foundations-appear/, css)) == 1
    assert String.to_integer(loop) * String.to_integer(loops) < 5000, "it needs a pause control"

    [_, keyframes] = Regex.run(~r/@keyframes foundations-appear \{(.*?)\n\}/s, css)
    [_, easing] = Regex.run(~r/^\s*0% \{[^}]*animation-timing-function: ([^;]+);/m, keyframes)
    [_, arrival] = Regex.run(~r/(\d+)%,\s*100% \{/, keyframes)

    %{"value" => move, "unit" => "ms"} = canon.tokens["motion.duration.move"].value
    points = canon.tokens["motion.easing.enter"].value

    assert String.to_integer(loop) * String.to_integer(arrival) == move * 100
    assert easing == "cubic-bezier(#{Enum.join(points, ", ")})"
  end
end
