defmodule Fablebook.Canon.ContrastTest do
  use ExUnit.Case, async: true

  alias Fablebook.Canon.Contrast
  alias Fablebook.Canon.Tokens

  @tracer "test/fixtures/canon/tokens/tracer.tokens.json"

  test "the body light ratio recomputes within 0.05 of the stated value" do
    assert {:ok, loaded} = Tokens.load([@tracer])
    assert {:ok, report} = Contrast.check(loaded)

    assert %{"body" => %{"light" => %{ratio: ratio, stated: 14.78, minimum: 4.5, ok?: true}}} =
             report

    assert_in_delta ratio, 14.78, 0.05
  end

  test "the body dark ratio recomputes within 0.05 of the stated value" do
    assert {:ok, loaded} = Tokens.load([@tracer])
    assert {:ok, report} = Contrast.check(loaded)

    assert %{"body" => %{"dark" => %{ratio: ratio, stated: 13.49}}} = report
    assert_in_delta ratio, 13.49, 0.05
  end

  test "ratio/2 computes the WCAG relative luminance ratio from normalized colors" do
    assert {:ok, black} = Tokens.normalize_color("#000000")
    assert {:ok, white} = Tokens.normalize_color("#FFFFFF")
    assert_in_delta Contrast.ratio(black, white), 21.0, 0.001
    assert_in_delta Contrast.ratio(black, black), 1.0, 0.001
  end
end
