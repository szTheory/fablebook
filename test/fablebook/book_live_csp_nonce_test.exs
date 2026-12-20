defmodule Fablebook.BookLiveCspNonceTest do
  @moduledoc false

  use ExUnit.Case, async: true

  import Phoenix.Component, only: [assign: 3]

  alias Fablebook.Assets
  alias Fablebook.BookLive
  alias Phoenix.HTML.Safe

  @book Fablebook.CatalogFixtures.ExplicitBook
  @base "/dev/fablebook/assets"

  test "the dead render adopts a host-assigned csp_nonce" do
    socket = %Phoenix.LiveView.Socket{
      private: %{live_temp: %{}, assign_new: {%{csp_nonce: "nonce-abc"}, []}}
    }

    {:ok, socket} = BookLive.mount(%{}, %{"book" => @book}, socket)

    assert socket.assigns.csp_nonce == "nonce-abc"
  end

  test "the dead render leaves csp_nonce nil when no host assigns one" do
    {:ok, socket} = BookLive.mount(%{}, %{"book" => @book}, %Phoenix.LiveView.Socket{})

    assert socket.assigns.csp_nonce == nil
  end

  test "a router-configured custom nonce key reaches both tags end to end" do
    router = compile_router("csp_nonce_assign_key: :my_nonce")
    conn = %Plug.Conn{assigns: %{my_nonce: "host-nonce"}}

    {Fablebook.Router, :__session__, args} = catalog_session(router)
    html = render(apply(Fablebook.Router, :__session__, [conn | args]))

    assert html |> stylesheet() |> LazyHTML.attribute("nonce") == ["host-nonce"]
    assert html |> script() |> LazyHTML.attribute("nonce") == ["host-nonce"]
  end

  test "the default key renders the nonce on both tags" do
    html = render(%{"book" => @book, "asset_base" => @base, "csp_nonce" => "nonce-abc"})

    assert html |> stylesheet() |> LazyHTML.attribute("nonce") == ["nonce-abc"]
    assert html |> script() |> LazyHTML.attribute("nonce") == ["nonce-abc"]
  end

  test "a nil nonce omits the attribute and the page still renders" do
    html = render(%{"book" => @book, "asset_base" => @base})
    link = stylesheet(html)

    assert LazyHTML.attribute(link, "href") == [Assets.url(:css, @base)]
    assert LazyHTML.attribute(link, "nonce") == []
    assert html |> script() |> LazyHTML.attribute("nonce") == []
    assert html =~ "ui-catalog"
  end

  test "a custom key carried in the session puts the nonce on both tags" do
    html =
      render(%{
        "book" => @book,
        "asset_base" => @base,
        "csp_nonce_assign_key" => :my_nonce,
        "csp_nonce" => "host-nonce"
      })

    assert html |> stylesheet() |> LazyHTML.attribute("nonce") == ["host-nonce"]
    assert html |> script() |> LazyHTML.attribute("nonce") == ["host-nonce"]
  end

  defp compile_router(opts_source) do
    modules =
      Code.compile_string("""
      defmodule Fablebook.BookLiveCspNonceTest.Router#{System.unique_integer([:positive])} do
        use Phoenix.Router
        import Fablebook.Router

        pipeline :browser do
          plug :accepts, ["html"]
        end

        scope "/dev" do
          pipe_through :browser
          fablebook "/fablebook", Fablebook.CatalogFixtures.ExplicitBook, #{opts_source}
        end
      end
      """)

    Enum.find_value(modules, fn {module, _binary} ->
      if function_exported?(module, :__routes__, 0), do: module
    end)
  end

  defp catalog_session(router) do
    route = Enum.find(router.__routes__(), &(&1.path == "/dev/fablebook"))
    {_, _, _, session} = route.metadata.phoenix_live_view
    session.extra.session
  end

  defp render(session) do
    {:ok, socket} = BookLive.mount(%{}, session, %Phoenix.LiveView.Socket{})

    socket
    |> assign(:live_action, :catalog)
    |> Map.fetch!(:assigns)
    |> BookLive.render()
    |> Safe.to_iodata()
    |> IO.iodata_to_binary()
  end

  defp stylesheet(html) do
    html |> LazyHTML.from_fragment() |> LazyHTML.query("link[rel=stylesheet]")
  end

  defp script(html) do
    html |> LazyHTML.from_fragment() |> LazyHTML.query("script[src]")
  end
end
