defmodule Fablebook.Controls.CastTest do
  use ExUnit.Case, async: true

  alias Fablebook.Controls.Cast
  alias Fablebook.URLState

  @controls Cast.declarations(
              %{label: %{label: "Preview label", type: :text}, missing: %{type: :text}},
              %{label: "Base label"}
            )

  @typed_controls Cast.declarations(
                    %{
                      enabled: %{type: :boolean},
                      attempts: %{type: :integer},
                      ratio: %{type: :float},
                      title: %{type: :string},
                      state: %{type: :select, values: [:ready, "paused"]},
                      settings: %{
                        type: :preset,
                        presets: %{
                          compact: %{gap: 4},
                          spacious: %{gap: 8}
                        }
                      }
                    },
                    %{
                      enabled: true,
                      attempts: 3,
                      ratio: 0.5,
                      title: "Initial",
                      state: :ready,
                      settings: %{gap: 4}
                    }
                  )

  test "declares and casts only compiled string attrs present in the Scenario" do
    assert [%{name: :label, label: "Preview label", value: "Base label"}] = @controls

    assert {:ok, %{name: :label, value: "A new label"}} =
             Cast.cast(@controls, "label", "A new label")

    assert {:error, %{type: :cast_failed}} = Cast.cast(@controls, "missing", "value")
    assert {:error, %{type: :cast_failed}} = Cast.cast(@controls, "untrusted", "value")
    assert {:error, %{type: :cast_failed}} = Cast.cast(@controls, "label", :not_a_string)

    assert {:error, %{type: :cast_failed}} =
             Cast.cast(@controls, "label", String.duplicate("x", 513))
  end

  test "encodes and decodes accepted overrides as deterministic bounded URL state" do
    assert {:ok, payload} = URLState.encode_overrides(%{label: "Dispatch & recover"})
    assert {:ok, %{label: "Dispatch & recover"}} = URLState.decode_overrides(payload, @controls)

    assert {:ok, patched_uri} =
             URLState.patch("/book?scenario=primary", %{label: "Dispatch & recover"})

    assert URI.parse(patched_uri).path == "/book"

    assert URI.decode_query(URI.parse(patched_uri).query)["o"] ==
             "label=Dispatch+%26+recover"
  end

  test "casts all declared types to their compiled terms and back to form values" do
    expected = %{
      "enabled" => {:boolean, false, "false"},
      "attempts" => {:integer, 19, "19"},
      "ratio" => {:float, 1.25, "1.25"},
      "title" => {:string, "Dispatch", "Dispatch"},
      "state" => {:select, "paused", "1"},
      "settings" => {:preset, %{gap: 8}, "1"}
    }

    Enum.each(expected, fn {name, {type, value, form_value}} ->
      control = Enum.find(@typed_controls, &(&1.name_string === name))
      assert %{type: ^type} = control
      assert {:ok, %{value: ^value}} = Cast.cast(@typed_controls, name, form_value)
      assert {:ok, ^form_value} = Cast.encode_value(@typed_controls, control.name, value)
      assert Cast.form_value(@typed_controls, control.name, value) == form_value
    end)

    assert {:ok, %{value: ""}} = Cast.cast(@typed_controls, "title", "")
    assert {:ok, %{value: true}} = Cast.cast(@typed_controls, "enabled", "true")
    assert {:ok, %{value: false}} = Cast.cast(@typed_controls, "enabled", "false")
    assert {:ok, "1.0"} = Cast.encode_value(@typed_controls, :ratio, 1.0)
  end

  test "rejects malformed types, partial numbers, undeclared choices, and unknown names" do
    invalid = [
      {"enabled", "True"},
      {"enabled", "1"},
      {"attempts", "12items"},
      {"ratio", "1.2tail"},
      {"ratio", "1e309"},
      {"state", "ready"},
      {"state", "02"},
      {"settings", "unknown"},
      {"missing", "value"}
    ]

    Enum.each(invalid, fn {name, value} ->
      assert {:error, %{type: :cast_failed}} = Cast.cast(@typed_controls, name, value)
    end)
  end

  test "measures string and numeric limits in UTF-8 bytes and accepts their boundaries" do
    unicode_512_bytes = String.duplicate("é", 256)
    unicode_514_bytes = unicode_512_bytes <> "é"
    integer_64_bytes = String.duplicate("9", 64)
    float_64_bytes = String.duplicate("0", 59) <> "1.5e0"

    assert {:ok, %{value: ^unicode_512_bytes}} =
             Cast.cast(@typed_controls, "title", unicode_512_bytes)

    assert {:error, %{type: :cast_failed}} =
             Cast.cast(@typed_controls, "title", unicode_514_bytes)

    assert {:error, %{type: :cast_failed}} = Cast.cast(@typed_controls, "title", <<255>>)
    assert {:ok, %{value: integer}} = Cast.cast(@typed_controls, "attempts", integer_64_bytes)
    assert is_integer(integer)

    assert {:error, %{type: :cast_failed}} =
             Cast.cast(@typed_controls, "attempts", integer_64_bytes <> "0")

    assert {:ok, %{value: float}} = Cast.cast(@typed_controls, "ratio", float_64_bytes)
    assert float == 1.5

    assert {:error, %{type: :cast_failed}} =
             Cast.cast(@typed_controls, "ratio", float_64_bytes <> "0")
  end

  test "round-trips typed and compiled preset overrides atomically through URL state" do
    overrides = %{
      enabled: false,
      attempts: 19,
      ratio: 1.25,
      title: "Dispatch & recover",
      state: "paused",
      settings: %{gap: 8}
    }

    assert {:ok, uri} = URLState.patch("/book?scenario=primary", overrides, @typed_controls)
    assert {:ok, ^overrides} = URLState.decode_overrides_from_uri(uri, @typed_controls)

    assert {:error, %{type: :state_too_large}} =
             URLState.decode_overrides("title=Accepted&unknown=Rejected", @typed_controls)

    assert {:error, %{type: :state_too_large}} =
             URLState.decode_overrides("title=Accepted&title=Replaced", @typed_controls)

    assert {:error, %{type: :state_too_large}} =
             URLState.decode_overrides("title=Malformed%2", @typed_controls)
  end

  test "URL round-trips preserve bounded Unicode and reserved string characters" do
    for title <- [
          "",
          "é",
          "Ω",
          "Dispatch & recover",
          "name=value",
          "line\nbreak",
          String.duplicate("x", 512)
        ] do
      overrides = %{title: title}
      assert {:ok, uri} = URLState.patch("/book?scenario=primary", overrides, @typed_controls)
      assert {:ok, ^overrides} = URLState.decode_overrides_from_uri(uri, @typed_controls)
    end
  end
end
