defmodule Fablebook.Canon.SchemeTest do
  use ExUnit.Case, async: true

  alias Fablebook.Canon.Scheme
  alias Fablebook.Canon.Tokens
  alias Fablebook.Error

  @tokens "test/fixtures/canon/tokens/tracer.tokens.json"
  @scheme "test/fixtures/canon/tokens/scheme.json"

  test "a scheme role resolves to the normalized token value end to end" do
    assert {:ok, loaded} = Tokens.load([@tokens])
    assert {:ok, scheme} = Scheme.load(@scheme, loaded.tokens)
    assert scheme.format == "fablebook-scheme/v1"
    assert scheme.default == "light"

    assert {:ok, %{"color" => %{"paper" => %{path: "color.light.paper", value: value}}}} =
             Scheme.resolve(scheme, "light")

    assert value.hex == "#F4F6F8"
  end

  test "an unknown scheme fails with canon_invalid" do
    assert {:ok, loaded} = Tokens.load([@tokens])
    assert {:ok, scheme} = Scheme.load(@scheme, loaded.tokens)
    assert {:error, %Error{type: :canon_invalid}} = Scheme.resolve(scheme, "sepia")
  end
end
