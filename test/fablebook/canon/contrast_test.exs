defmodule Fablebook.Canon.ContrastTest do
  use ExUnit.Case, async: true

  alias Fablebook.Canon.Contrast
  alias Fablebook.Canon.Tokens
  alias Fablebook.Error

  @source "test/fixtures/canon/tokens/logistify.tokens.json"

  @pairs [
    "application-copy",
    "artwork",
    "body",
    "caption",
    "descriptor",
    "focus",
    "hero",
    "link"
  ]

  @stated %{
    {"body", "light"} => 14.78,
    {"body", "dark"} => 13.49,
    {"descriptor", "light"} => 5.80,
    {"descriptor", "dark"} => 7.52,
    {"caption", "light"} => 6.29,
    {"caption", "dark"} => 6.79,
    {"application-copy", "light"} => 16.01,
    {"application-copy", "dark"} => 12.16,
    {"hero", "light"} => 4.94,
    {"hero", "dark"} => 6.60,
    {"link", "light"} => 7.69,
    {"link", "dark"} => 8.82,
    {"focus", "light"} => 7.69,
    {"focus", "dark"} => 8.82,
    {"artwork", "light"} => 3.30,
    {"artwork", "dark"} => 6.60
  }

  test "all eight declared pairs meet their minimums and stated values in both schemes" do
    assert {:ok, loaded} = Tokens.load([@source])
    assert {:ok, report} = Contrast.check(loaded)

    assert Map.keys(report) |> Enum.sort() == @pairs

    for pair <- @pairs, scheme <- ["light", "dark"] do
      entry = report[pair][scheme]
      assert entry.ok?
      assert entry.stated == @stated[{pair, scheme}]
      assert_in_delta entry.ratio, entry.stated, 0.05
      assert entry.ratio + 1.0e-9 >= entry.minimum
    end
  end

  test "the eight minimums are the documented values" do
    assert {:ok, loaded} = Tokens.load([@source])
    assert {:ok, report} = Contrast.check(loaded)

    assert report["body"]["light"].minimum == 4.5
    assert report["hero"]["light"].minimum == 3.0
    assert report["artwork"]["dark"].minimum == 3.0
  end

  test "the body light ratio recomputes within 0.05 of the stated value" do
    assert {:ok, loaded} = Tokens.load([@source])
    assert {:ok, report} = Contrast.check(loaded)

    assert %{"body" => %{"light" => %{ratio: ratio, stated: 14.78, minimum: 4.5, ok?: true}}} =
             report

    assert_in_delta ratio, 14.78, 0.05
  end

  test "ratio/2 computes the WCAG relative luminance ratio from normalized colors" do
    assert {:ok, black} = Tokens.normalize_color("#000000")
    assert {:ok, white} = Tokens.normalize_color("#FFFFFF")
    assert_in_delta Contrast.ratio(black, white), 21.0, 0.001
    assert_in_delta Contrast.ratio(black, black), 1.0, 0.001
    assert_in_delta Contrast.ratio("#000000", "#FFFFFF"), 21.0, 0.001
  end

  @tag :tmp_dir
  test "a pair that misses its minimum fails with canon_invalid", %{tmp_dir: dir} do
    ratio = Contrast.ratio("#777777", "#FFFFFF")
    path = write_tokens(dir, "low.tokens.json", full_pair_set(%{"body" => ratio}))
    assert {:ok, loaded} = Tokens.load([path])

    assert {:error, %Error{type: :canon_invalid, details: %{failures: failures}}} =
             Contrast.check(loaded)

    assert {"body", "light"} in failures
    assert {"body", "dark"} in failures
  end

  @tag :tmp_dir
  test "a pair whose ratio drifts from its stated value fails with canon_invalid", %{tmp_dir: dir} do
    path = write_tokens(dir, "drift.tokens.json", full_pair_set(%{"body" => 10.0}))
    assert {:ok, loaded} = Tokens.load([path])

    assert {:error, %Error{type: :canon_invalid}} = Contrast.check(loaded)
  end

  @tag :tmp_dir
  test "an unknown pair id fails with canon_invalid", %{tmp_dir: dir} do
    path = write_tokens(dir, "unknown.tokens.json", pair_set(%{"mystery" => 5.0}))
    assert {:ok, loaded} = Tokens.load([path])
    assert {:error, %Error{type: :canon_invalid}} = Contrast.check(loaded)
  end

  @tag :tmp_dir
  test "a pair missing a scheme fails with canon_invalid", %{tmp_dir: dir} do
    set = full_pair_set(%{"body" => 14.78})
    light = set["color"]["contrast-pairs"]["body"]["light"]
    set = put_in(set, ["color", "contrast-pairs", "body"], %{"light" => light})
    path = write_tokens(dir, "one-scheme.tokens.json", set)

    assert {:ok, loaded} = Tokens.load([path])
    assert {:error, %Error{type: :canon_invalid}} = Contrast.check(loaded)
  end

  @tag :tmp_dir
  test "a token set missing one of the eight pairs fails with canon_invalid", %{tmp_dir: dir} do
    stated =
      @pairs
      |> Enum.reject(&(&1 == "artwork"))
      |> Map.new(&{&1, 5.0})

    path = write_tokens(dir, "seven.tokens.json", pair_set(stated))
    assert {:ok, loaded} = Tokens.load([path])

    assert {:error, %Error{type: :canon_invalid, details: %{pair: "artwork"}}} =
             Contrast.check(loaded)
  end

  defp full_pair_set(overrides) do
    @pairs
    |> Map.new(&{&1, 5.0})
    |> Map.merge(overrides)
    |> pair_set()
  end

  defp pair_set(stated) do
    pairs =
      Map.new(stated, fn {pair, value} ->
        {pair, %{"light" => pair_scheme(value), "dark" => pair_scheme(value)}}
      end)

    %{"color" => %{"contrast-pairs" => pairs}}
  end

  defp pair_scheme(stated) do
    %{
      "text" => color("#777777"),
      "ground" => color("#FFFFFF"),
      "contrast" => stated
    }
  end

  defp color(hex) do
    {:ok, color} = Tokens.normalize_color(hex)

    %{
      "$type" => "color",
      "$value" => %{
        "colorSpace" => "srgb",
        "components" => color.components,
        "hex" => color.hex
      }
    }
  end

  defp write_tokens(dir, name, term) do
    path = Path.join(dir, name)
    File.write!(path, JSON.encode!(term))
    path
  end
end
