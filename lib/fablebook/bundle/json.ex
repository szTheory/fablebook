defmodule Fablebook.Bundle.JSON do
  @moduledoc false

  @spec encode(term()) :: binary()
  def encode(value) do
    encoded =
      :json.encode(value, fn
        map, encode when is_map(map) ->
          map
          |> Enum.sort_by(fn {key, _value} -> key end)
          |> :json.encode_key_value_list(encode)

        other, encode ->
          :json.encode_value(other, encode)
      end)

    IO.iodata_to_binary(encoded) <> "\n"
  end
end
