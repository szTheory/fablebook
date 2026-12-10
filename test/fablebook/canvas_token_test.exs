defmodule Fablebook.CanvasTokenTest do
  use ExUnit.Case, async: true
  use ExUnitProperties

  alias Fablebook.CanvasToken
  alias Fablebook.Error

  @secret String.duplicate("s", 64)

  defp sign_aged(id, age, secret \\ @secret, salt \\ CanvasToken.salt()) do
    Phoenix.Token.sign(secret, salt, id, signed_at: System.system_time(:second) - age)
  end

  describe "new_id/0" do
    test "is 22 url-safe characters and unique" do
      id = CanvasToken.new_id()
      assert id =~ ~r/\A[A-Za-z0-9_-]{22}\z/
      refute id == CanvasToken.new_id()
    end
  end

  describe "mint/3 and verify/2" do
    test "round-trip to the prefixed topic" do
      id = CanvasToken.new_id()
      token = CanvasToken.mint(@secret, id, [])
      assert {:ok, "fablebook:canvas:" <> ^id} = CanvasToken.verify(@secret, token)
    end

    test "rejects another salt, another secret, a flipped character, truncation and garbage" do
      id = CanvasToken.new_id()
      good = CanvasToken.mint(@secret, id, [])
      flipped = flip(good)

      for bad <- [
            sign_aged(id, 0, @secret, "other salt"),
            sign_aged(id, 0, String.duplicate("t", 64)),
            flipped,
            binary_part(good, 0, div(byte_size(good), 2)),
            "",
            :not_a_binary,
            String.duplicate("A", 4096)
          ] do
        assert {:error, %Error{type: :invalid_canvas_token}} = CanvasToken.verify(@secret, bad)
      end
    end

    test "age 295 verifies and age 305 is rejected" do
      id = CanvasToken.new_id()
      assert {:ok, _} = CanvasToken.verify(@secret, sign_aged(id, 295))

      assert {:error, %Error{type: :invalid_canvas_token}} =
               CanvasToken.verify(@secret, sign_aged(id, 305))
    end

    test "a token signed an hour ago is rejected" do
      assert {:error, %Error{type: :invalid_canvas_token}} =
               CanvasToken.verify(@secret, sign_aged(CanvasToken.new_id(), 3600))
    end

    test "no endpoint fails closed" do
      assert {:error, %Error{type: :invalid_canvas_token}} = CanvasToken.verify(nil, "token")
      assert CanvasToken.mint(nil, CanvasToken.new_id(), []) == :error
    end

    test "a payload that is not a 22 character id is rejected" do
      for payload <- ["short", String.duplicate("a:b", 20), CanvasToken.new_id() <> "x"] do
        token = Phoenix.Token.sign(@secret, CanvasToken.salt(), payload)

        assert {:error, %Error{type: :invalid_canvas_token}} =
                 CanvasToken.verify(@secret, token)
      end
    end

    test "signed_at is bucketed to 60 seconds" do
      id = CanvasToken.new_id()
      base = 1_800_000_000 - Integer.mod(1_800_000_000, 60)

      assert CanvasToken.mint(@secret, id, now: base + 1) ==
               CanvasToken.mint(@secret, id, now: base + 59)

      refute CanvasToken.mint(@secret, id, now: base + 59) ==
               CanvasToken.mint(@secret, id, now: base + 60)
    end
  end

  describe "strip/1" do
    test "returns the token and the URI without that key, keeping other pairs in order" do
      assert {"abc.def", "http://h/p?a=1&b=2"} =
               CanvasToken.strip("http://h/p?a=1&fbt=abc.def&b=2")

      assert {"t", "http://h/p"} = CanvasToken.strip("http://h/p?fbt=t")
    end

    test "absent key and no query" do
      assert {nil, "http://h/p?a=1"} = CanvasToken.strip("http://h/p?a=1")
      assert {nil, "http://h/p"} = CanvasToken.strip("http://h/p")
    end

    test "a repeated key is treated as an invalid token value" do
      assert {"", "http://h/p"} = CanvasToken.strip("http://h/p?fbt=a&fbt=b")
    end

    property "creates no atoms and never raises" do
      CanvasToken.strip("http://h/p?fbt=warm&x=1")

      check all(
              key <- binary(max_length: 16),
              value <- binary(max_length: 64),
              max_runs: 150
            ) do
        before = :erlang.system_info(:atom_count)
        {_token, uri} = CanvasToken.strip("http://h/p?fbt=#{value}&#{key}=1")
        assert is_binary(uri)
        assert :erlang.system_info(:atom_count) == before
      end
    end
  end

  defp flip(token) do
    <<head::binary-size(10), char, rest::binary>> = token
    <<head::binary, if(char == ?A, do: ?B, else: ?A), rest::binary>>
  end
end
