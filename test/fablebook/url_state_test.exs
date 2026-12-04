defmodule Fablebook.URLStateTest do
  use ExUnit.Case, async: true

  alias Fablebook.Controls.Cast
  alias Fablebook.URLState

  @controls Cast.declarations(
              %{
                enabled: %{type: :boolean},
                attempts: %{type: :integer},
                ratio: %{type: :float},
                title: %{type: :string},
                state: %{type: :select, values: [:ready, "paused"]},
                settings: %{type: :preset, presets: %{compact: %{gap: 4}, spacious: %{gap: 8}}},
                a: %{type: :string},
                b: %{type: :string},
                c: %{type: :string},
                d: %{type: :string}
              },
              %{
                enabled: true,
                attempts: 3,
                ratio: 0.5,
                title: "Initial",
                state: :ready,
                settings: %{gap: 4},
                a: "",
                b: "",
                c: "",
                d: ""
              }
            )

  @boundary_controls Enum.filter(@controls, &(&1.name in [:a, :b]))

  @view_state %{
    "vw" => "834",
    "frame" => "laptop",
    "scheme" => "dark",
    "theme" => "brand",
    "direction" => "brand-direction",
    "dir" => "rtl",
    "locale" => "fr-CA",
    "motion" => "reduce",
    "zoom" => "125",
    "twin" => "admin",
    "check" => "axe:focus"
  }

  test "round-trips every canonical view key with route identity and typed overrides" do
    assert {:ok, uri} =
             URLState.patch_state(
               "/book?scenario=primary&view=journeys",
               @view_state,
               %{enabled: false, attempts: 19, ratio: 1.2345678901234567, title: "A label"},
               @controls
             )

    assert {:ok, %{route: %{"scenario" => "primary", "view" => "journeys"}, view: view}} =
             URLState.decode_view_state(uri)

    assert view == @view_state

    assert {:ok,
            %{
              enabled: false,
              attempts: 19,
              ratio: 1.2345678901234567,
              title: "A label"
            }} = URLState.decode_overrides_from_uri(uri, @controls)

    assert uri ==
             "/book?check=axe%3Afocus&dir=rtl&direction=brand-direction&frame=laptop&locale=fr-CA&motion=reduce&o=attempts%3D19%26enabled%3Dfalse%26ratio%3D1.2345678901234567%26title%3DA%2Blabel&scenario=primary&scheme=dark&theme=brand&twin=admin&view=journeys&vw=834&zoom=125"
  end

  test "canonical viewport, zoom, fixed values, locale and dynamic choices are validated" do
    for width <- ["320", "375", "768", "834", "1280", "1440", "fill"] do
      assert {:ok, %{view: %{"vw" => ^width}}} = URLState.decode_view_state("/book?vw=#{width}")
    end

    for zoom <- ["50", "100", "200"] do
      assert {:ok, %{view: %{"zoom" => ^zoom}}} =
               URLState.decode_view_state("/book?zoom=#{zoom}")
    end

    assert {:ok, _} =
             URLState.encode_view_state(%{"theme" => "brand"}, %{"theme" => ["brand"]})

    for query <- [
          "vw=0834",
          "vw=0",
          "vw=+834",
          "zoom=49",
          "zoom=201",
          "zoom=0100",
          "zoom=+100",
          "frame=watch",
          "scheme=sepia",
          "dir=auto",
          "motion=fast",
          "locale=not_a_locale",
          "theme=brand&theme=light",
          "theme=unlisted",
          "unknown=value"
        ] do
      choices = if query == "theme=unlisted", do: %{"theme" => ["brand"]}, else: %{}

      assert {:error, %{details: %{kind: :view}}} =
               URLState.decode_view_state("/book?#{query}", choices)
    end

    assert {:error, %{details: %{kind: :view}}} = URLState.decode_view_state("/book?locale=%FF")
    assert {:error, %{details: %{kind: :view}}} = URLState.decode_view_state("/book?vw=%ZZ")
  end

  test "override serialization is deterministic and preserves explicit empty strings" do
    assert {:ok, nil} = URLState.encode_overrides(%{}, @controls)
    assert {:ok, %{}} = URLState.decode_overrides(nil, @controls)
    assert {:ok, "title="} = URLState.encode_overrides(%{title: ""}, @controls)
    assert {:ok, %{title: ""}} = URLState.decode_overrides("title=", @controls)

    assert {:ok, "enabled=false&title=hello"} =
             URLState.encode_overrides(%{title: "hello", enabled: false}, @controls)
  end

  test "override values must be canonical, exact, declared and atomic" do
    assert {:ok, %{ratio: 1.2345678901234567}} =
             URLState.decode_overrides("ratio=1.2345678901234567", @controls)

    for payload <- [
          "attempts=01",
          "attempts=%2B1",
          "ratio=1.00",
          "ratio=1.2tail",
          "ratio=1e309",
          "enabled=True",
          "title=%FF",
          "title=%ZZ",
          "unknown=value",
          "title=first&title=second",
          "enabled=false&unknown=value"
        ] do
      assert {:error, %{details: %{kind: :override}}} =
               URLState.decode_overrides(payload, @controls)
    end

    assert {:error, %{details: %{kind: :override}}} =
             URLState.decode_overrides_from_uri(
               "/book?o=title%3Dfirst&o=title%3Dsecond",
               @controls
             )
  end

  test "decoded override payload accepts 2048 bytes and rejects 2049 bytes" do
    accepted_values = [512, 512, 512, 501]
    rejected_values = [512, 512, 512, 502]
    accepted = boundary_payload(accepted_values)
    rejected = boundary_payload(rejected_values)

    assert byte_size(accepted) == 2_048
    assert byte_size(rejected) == 2_049
    assert {:ok, overrides} = URLState.decode_overrides(accepted, @controls)
    assert Enum.map([:a, :b, :c, :d], &byte_size(Map.fetch!(overrides, &1))) == accepted_values

    assert {:error, %{details: %{kind: :override}}} =
             URLState.decode_overrides(rejected, @controls)
  end

  test "raw encoded o value accepts 2048 bytes and rejects 2049 bytes" do
    accepted_payload = "a=" <> String.duplicate("x", 512) <> "&b=" <> String.duplicate("y", 167)

    accepted_raw =
      "a=" <> percent_encode(binary_part(accepted_payload, 2, byte_size(accepted_payload) - 2))

    rejected_payload = "a=" <> String.duplicate("x", 512) <> "&b=" <> String.duplicate("y", 166)
    rejected_raw = percent_encode(rejected_payload)

    assert byte_size(accepted_raw) == 2_048
    assert byte_size(rejected_raw) == 2_049

    assert {:ok, %{a: a, b: b}} =
             URLState.decode_overrides_from_uri("/book?o=" <> accepted_raw, @boundary_controls)

    assert byte_size(a) == 512
    assert byte_size(b) == 167

    assert {:error, %{details: %{kind: :override}}} =
             URLState.decode_overrides_from_uri("/book?o=" <> rejected_raw, @boundary_controls)
  end

  test "patching preserves route identity, sorts keys and restore clears only requested state" do
    assert {:ok, patched} =
             URLState.patch_state(
               "/book?scenario=primary",
               %{"scheme" => "dark", "vw" => "834"},
               %{title: "Edited"},
               @controls
             )

    assert patched == "/book?o=title%3DEdited&scenario=primary&scheme=dark&vw=834"
    assert {:ok, cleared_overrides} = URLState.clear_overrides(patched)
    assert cleared_overrides == "/book?scenario=primary&scheme=dark&vw=834"
    assert {:ok, cleared_state} = URLState.clear_state(patched)
    assert cleared_state == "/book?scenario=primary"

    assert {:ok, preserved_unknown} =
             URLState.clear_state("/book?scenario=primary&keep=ok&o=bad%ZZ")

    assert preserved_unknown == "/book?scenario=primary&keep=ok"
  end

  defp boundary_payload(lengths) do
    [:a, :b, :c, :d]
    |> Enum.zip(lengths)
    |> Enum.map(fn {name, length} -> {Atom.to_string(name), String.duplicate("x", length)} end)
    |> URI.encode_query()
  end

  defp percent_encode(binary) do
    for <<byte <- binary>>, into: "", do: "%" <> Base.encode16(<<byte>>, case: :lower)
  end
end
