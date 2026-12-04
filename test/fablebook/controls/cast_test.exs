defmodule Fablebook.Controls.CastTest do
  use ExUnit.Case, async: true

  alias Fablebook.Controls.Cast
  alias Fablebook.URLState

  @controls Cast.declarations(
              %{label: %{label: "Preview label", type: :text}, missing: %{type: :text}},
              %{label: "Base label"}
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
end
