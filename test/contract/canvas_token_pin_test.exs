defmodule Fablebook.Contract.CanvasTokenPinTest do
  @moduledoc """
  CTAIN-03: pins the canvas token format. The salt, lifetime, query key, topic
  prefix and payload length cross the workbench and iframe boundary and any
  adopter hook that reads them, so they are one-way and change only with an
  owner-signed decision.
  """
  use ExUnit.Case, async: true

  alias Fablebook.CanvasToken

  test "the salt is pinned" do
    assert CanvasToken.salt() == "fablebook canvas topic"
  end

  test "the token lives 300 seconds" do
    assert CanvasToken.max_age() == 300
  end

  test "the token travels in the fbt query key" do
    assert CanvasToken.query_key() == "fbt"
  end

  test "the topic prefix is pinned" do
    assert CanvasToken.topic_prefix() == "fablebook:canvas:"
  end

  test "the payload is a 22 character url-safe id" do
    assert CanvasToken.new_id() =~ ~r/\A[A-Za-z0-9_-]{22}\z/
  end
end
