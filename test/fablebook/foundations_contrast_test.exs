defmodule Fablebook.CatalogComponents.Foundations.ContrastTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest, only: [render_component: 2]

  alias Fablebook.Canon
  alias Fablebook.CatalogComponents.Foundations

  setup_all do
    {:ok, canon} =
      Canon.load(%{
        brand: "hosts/operator/design/brand",
        product: "hosts/operator/design/product"
      })

    %{canon: canon}
  end

  test "the computed ratio marks the pair, not the rounded stated one", %{canon: canon} do
    for {stated, ratio, mark} <- [{4.49, 4.5001, "Pass"}, {4.5, 4.4999, "Below minimum"}] do
      canon =
        update_in(canon.contrast["body"]["light"], &%{&1 | stated: stated, ratio: ratio})

      assert body_light_mark(canon) == mark
    end
  end

  defp body_light_mark(canon) do
    html =
      render_component(&Foundations.foundations/1,
        catalog: %{stories: [], book: %{}},
        canon: canon,
        sections: [:contrast],
        scenario_path: & &1,
        plate_src: & &1
      )

    [_, body] = String.split(html, ~s(<p class="foundations-contrast-pair">Body</p>), parts: 2)
    [_, mark] = Regex.run(~r/<span class="foundations-contrast-mark">([^<]+)</, body)
    mark
  end
end
