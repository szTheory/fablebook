defmodule Fablebook.Bundle.MarkupTest do
  use ExUnit.Case, async: true

  alias Fablebook.Bundle.Markup
  alias Fablebook.Error
  alias Fablebook.HTML.Tokenizer

  @golden_path Path.expand(
                 "../../../hosts/operator/test/fixtures/bundles/failed_shipment.md",
                 __DIR__
               )
  @v08_tags ~w(div main article header p h1 dl dt dd section h2 span footer)
  @v08_attributes ~w(aria-label class data-screen role)
  @narrow %{tags: @v08_tags, attributes: @v08_attributes, unlisted_attributes: :reject}

  setup_all do
    [_, golden] = Regex.run(~r/```html\n(.*?)\n```\n/s, File.read!(@golden_path))
    {:ok, golden: golden}
  end

  describe "tracer: raw render to golden bytes" do
    test "noisy markup sanitizes to the golden bytes", %{golden: golden} do
      noisy =
        golden
        |> String.replace(
          ~s(<div class="operator-preview"),
          ~s(<div id="x" data-phx-session="s" data-phx-csrf-token="t" class="operator-preview")
        )
        |> String.replace("><", ">\n \t <")
        |> String.replace("\n", "\r\n")

      assert {:ok, ^golden} = Markup.sanitize(noisy, policy: @narrow)
    end

    test "sanitizing the golden markup is the identity", %{golden: golden} do
      assert {:ok, ^golden} = Markup.sanitize(golden, policy: @narrow)
    end

    test "a tag outside the narrow policy fails closed" do
      assert {:error, %Error{type: :render_failed}} =
               Markup.sanitize("<div><table></table></div>", policy: @narrow)
    end

    test "tokenize then serialize of the golden markup is the identity", %{golden: golden} do
      assert {:ok, tokens} = Tokenizer.tokenize(golden)
      assert Tokenizer.serialize(tokens) == golden
    end
  end
end
