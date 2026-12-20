defmodule Fablebook.Canon.TokensTest do
  use ExUnit.Case, async: true

  alias Fablebook.Canon.Tokens
  alias Fablebook.Error

  @tracer "test/fixtures/canon/tokens/tracer.tokens.json"

  test "a token file loads and normalizes an object color end to end" do
    assert {:ok, %{tokens: tokens, raw: raw, digests: digests}} = Tokens.load([@tracer])

    assert %{
             color_space: "srgb",
             components: [0.9569, 0.9647, 0.9725],
             alpha: nil,
             hex: "#F4F6F8"
           } = tokens["color.light.paper"].value

    assert %{"color" => %{"light" => _}} = raw
    assert Map.has_key?(digests, @tracer)
    assert byte_size(digests[@tracer]) == 64
  end

  test "a string color normalizes to the same shape as an object color" do
    assert {:ok, color} = Tokens.normalize_color("#F4F6F8")

    assert color == %{
             color_space: "srgb",
             components: [0.9569, 0.9647, 0.9725],
             alpha: nil,
             hex: "#F4F6F8",
             css: "#F4F6F8"
           }
  end

  test "an srgb component outside 0..1 fails with invalid_token_set" do
    assert {:error, %Error{type: :invalid_token_set}} =
             Tokens.normalize_color(%{
               "colorSpace" => "srgb",
               "components" => [1.2, 0.5, 0.5],
               "hex" => "#FFFFFF"
             })
  end

  test "an alpha outside 0..1 fails with invalid_token_set" do
    assert {:error, %Error{type: :invalid_token_set}} =
             Tokens.normalize_color(%{
               "colorSpace" => "srgb",
               "components" => [1, 1, 1],
               "alpha" => 1.5
             })
  end
end
