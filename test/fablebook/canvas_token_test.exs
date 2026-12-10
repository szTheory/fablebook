defmodule Fablebook.CanvasTokenTest do
  use ExUnit.Case, async: false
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

defmodule Fablebook.CanvasTokenTest.Subject do
  use Phoenix.Component

  def render(assigns), do: ~H"<p>probe</p>"
end

defmodule Fablebook.CanvasTokenTest.Book.Stories.Probe do
  alias Fablebook.CanvasTokenTest.Subject

  use Fablebook.Story, subject: &Subject.render/1, tier: :screen

  @scenario title: "Probe", desc: "Reports when its Scenario function runs."
  def primary do
    if pid = Process.whereis(:canvas_token_probe), do: send(pid, :scenario_ran)
    %{attrs: %{}}
  end
end

defmodule Fablebook.CanvasTokenTest.Book do
  def __fablebook_book__ do
    %{
      id: "canvas_token",
      title: "Canvas token",
      description: "A compiled Book for canvas token tests.",
      path: "/admin/dev/fablebook",
      story_modules: [Fablebook.CanvasTokenTest.Book.Stories.Probe]
    }
  end
end

defmodule Fablebook.CanvasTokenTest.MacroRouter do
  use Phoenix.Router
  import Fablebook.Router

  pipeline :browser do
    plug :accepts, ["html"]
  end

  scope "/" do
    pipe_through :browser
    fablebook "/admin/dev/fablebook", Fablebook.CanvasTokenTest.Book
  end
end

defmodule Fablebook.CanvasTokenTest.HandWrittenRouter do
  use Phoenix.Router
  import Phoenix.LiveView.Router

  live_session :operator_book do
    live "/admin/dev/fablebook/canvas/:book_id/:story_id/:scenario_id",
         Fablebook.BookLive,
         :canvas
  end
end

defmodule Fablebook.CanvasTokenTest.BoundaryTest do
  use ExUnit.Case, async: false
  use ExUnitProperties

  import Phoenix.Component, only: [assign: 3]
  import StreamData

  alias Fablebook.BookLive
  alias Fablebook.CanvasToken
  alias Fablebook.CanvasTokenTest.{Book, HandWrittenRouter, MacroRouter}
  alias Fablebook.Error
  alias Phoenix.HTML.Safe

  @secret String.duplicate("k", 64)
  @book_uri "http://localhost/admin/dev/fablebook"

  setup_all do
    {:ok, catalog} = Fablebook.Catalog.load(Book, "compile")
    [story] = catalog.stories
    [scenario] = story.scenarios

    {:ok,
     story_id: story.id,
     scenario_id: scenario.id,
     params: %{"book_id" => "canvas_token", "story_id" => story.id, "scenario_id" => scenario.id}}
  end

  setup %{story_id: story_id, scenario_id: scenario_id} do
    Process.register(self(), :canvas_token_probe)
    {:ok, path: "/admin/dev/fablebook/canvas/canvas_token/#{story_id}/#{scenario_id}"}
  end

  defp canvas_socket do
    {:ok, socket} = BookLive.mount(%{}, %{"book" => Book}, %Phoenix.LiveView.Socket{})
    assign(socket, :live_action, :canvas)
  end

  defp workbench_src(signer, %{story_id: story_id, scenario_id: scenario_id}) do
    {:ok, socket} = BookLive.mount(%{}, %{"book" => Book}, %Phoenix.LiveView.Socket{})
    params = %{"book_id" => "canvas_token", "story_id" => story_id, "scenario" => scenario_id}
    uri = "#{@book_uri}/book/canvas_token/journey/#{story_id}?scenario=#{scenario_id}"

    {:noreply, socket} =
      BookLive.handle_params(params, uri, assign(socket, :live_action, :journey))

    html =
      socket.assigns
      |> Map.put(:canvas_signer, signer)
      |> BookLive.render()
      |> Safe.to_iodata()
      |> IO.iodata_to_binary()

    html
    |> LazyHTML.from_fragment()
    |> LazyHTML.query("iframe#book-canvas")
    |> LazyHTML.attribute("src")
    |> List.first()
  end

  test "an invalid token on a socket with no endpoint fails closed without running the Scenario",
       %{params: params, path: path} do
    {:noreply, socket} =
      BookLive.handle_params(params, "http://localhost#{path}?fbt=anything", canvas_socket())

    assert {:error, %Error{type: :invalid_canvas_token}} = socket.assigns.canvas_render
    assert socket.assigns.scenario_result == nil
    assert socket.assigns.canvas_topic == nil
    refute_received :scenario_ran
  end

  test "no token proceeds and has no topic", %{params: params, path: path} do
    {:noreply, socket} =
      BookLive.handle_params(params, "http://localhost#{path}", canvas_socket())

    assert socket.assigns.canvas_topic == nil
    assert socket.assigns.scenario_result != nil
    assert_receive :scenario_ran, 500
  end

  describe "workbench iframe src" do
    test "has no token on a socket with no router", ctx do
      refute workbench_src(nil, ctx) =~ "fbt="
    end

    test "carries a verifiable token for the macro-owned canvas live_session", ctx do
      id = CanvasToken.new_id()
      src = workbench_src(%{endpoint: @secret, router: MacroRouter, id: id}, ctx)

      assert [path, query] = String.split(src, "?")
      assert path =~ "/admin/dev/fablebook/canvas/canvas_token/"
      %{"fbt" => token} = URI.decode_query(query)
      assert {:ok, "fablebook:canvas:" <> ^id} = CanvasToken.verify(@secret, token)
    end

    test "has no token when the route resolves to a hand-written live_session", ctx do
      id = CanvasToken.new_id()
      refute workbench_src(%{endpoint: @secret, router: HandWrittenRouter, id: id}, ctx) =~ "fbt="
    end
  end

  property "arbitrary tokens, keys and extra pairs never raise or allocate atoms",
           %{params: params, path: path} do
    for token <- ["", "x", String.duplicate("z", 400)] do
      {:noreply, _} =
        BookLive.handle_params(
          params,
          "http://localhost#{path}?fbt=#{URI.encode_www_form(token)}",
          canvas_socket()
        )
    end

    check all(
            token <- binary(max_length: 128),
            key <- binary(max_length: 24),
            extra <- binary(max_length: 48),
            max_runs: 120
          ) do
      uri =
        "http://localhost#{path}?fbt=#{URI.encode_www_form(token)}&#{URI.encode_www_form(key)}=#{URI.encode_www_form(extra)}"

      socket = canvas_socket()
      before = :erlang.system_info(:atom_count)

      assert {:noreply, socket} = BookLive.handle_params(params, uri, socket)

      assert :erlang.system_info(:atom_count) == before
      assert {:error, %Error{type: :invalid_canvas_token}} = socket.assigns.canvas_render
    end
  end
end
