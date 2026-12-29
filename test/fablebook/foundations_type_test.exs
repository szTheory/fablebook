defmodule Fablebook.CatalogComponents.Foundations.TypeTest do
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

  test "a specimen box is measured in the unit its font size declares", %{canon: canon} do
    for {size, attributes} <- [
          {%{"value" => 40, "unit" => "px"},
           [~s(height="52"), ~s(y="36.8"), ~s(font-size="40px")]},
          {%{"value" => 3.5, "unit" => "rem"},
           [~s(height="4.55rem"), ~s(y="3.22rem"), ~s(font-size="3.5rem")]}
        ] do
      html = type_section(with_display_size(canon, size))

      for attribute <- attributes, do: assert(html =~ attribute)
    end
  end

  test "a specimen sets the Book's sample, or its own name when the Book declares none",
       %{canon: canon} do
    html = type_section(canon)

    assert specimen_texts(html) == [
             "Display",
             "Heading",
             "Body",
             "Dense text",
             "Label",
             "Ids and codes"
           ]

    refute html =~ "Logistify"

    html = type_section(canon, %{type_samples: %{"typography.heading" => "Freight yard"}})
    assert Enum.take(specimen_texts(html), 2) == ["Display", "Freight yard"]
  end

  defp specimen_texts(html) do
    for [text] <- Regex.scan(~r/<text[^>]*>\s*([^<]*?)\s*<\/text>/, html, capture: :all_but_first),
        do: text
  end

  defp with_display_size(canon, size) do
    update_in(canon.tokens["typography.display"].value, &Map.put(&1, "fontSize", size))
  end

  defp type_section(canon, book \\ %{}) do
    render_component(&Foundations.foundations/1,
      catalog: %{stories: [], book: book},
      canon: canon,
      sections: [:type],
      scenario_path: & &1,
      plate_src: & &1
    )
  end
end
