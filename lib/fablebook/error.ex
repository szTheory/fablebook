defmodule Fablebook.Error do
  @moduledoc false

  @enforce_keys [:type, :message, :details]
  defexception [:type, :message, :details]

  @type t :: %__MODULE__{type: atom(), message: String.t(), details: map()}
end
