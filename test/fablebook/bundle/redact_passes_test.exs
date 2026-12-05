defmodule Fablebook.Bundle.RedactPassesTest do
  use ExUnit.Case, async: true

  alias Fablebook.Bundle.Redact

  test "Layer A stops after four passes and Layer B refuses what remains" do
    ctx = Redact.new()
    out = Redact.string(ctx, String.duplicate("xo" <> "xb-", 250))

    assert String.starts_with?(out, String.duplicate("[redacted:token]", 4) <> "xo" <> "xb-")
    assert {:error, :token} = Redact.verify(ctx, [out])
  end
end
