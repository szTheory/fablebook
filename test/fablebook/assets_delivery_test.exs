defmodule Fablebook.AssetsDeliveryTest do
  @moduledoc false

  use ExUnit.Case, async: true

  import Phoenix.Component, only: [assign: 3]
  import Plug.Conn, only: [get_resp_header: 2]

  alias Fablebook.Assets
  alias Fablebook.BookLive
  alias Phoenix.HTML.Safe

  @book Fablebook.CatalogFixtures.ExplicitBook
  @base "/dev/fablebook/assets"

  describe "Fablebook.Assets plug" do
    test "serves the current css digest with exact headers" do
      conn = Assets.call(asset_conn(:css, Assets.current_hash(:css)), :css)

      assert conn.status == 200
      assert conn.resp_body == File.read!("priv/static/fablebook.css")
      assert get_resp_header(conn, "content-type") == ["text/css"]
      assert get_resp_header(conn, "cache-control") == ["public, max-age=31536000, immutable"]
    end

    test "a stale css digest is a 404" do
      assert Assets.call(asset_conn(:css, "stale"), :css).status == 404
    end

    test "url/2 returns the digest URL" do
      assert Assets.url(:css, @base) == @base <> "/css-" <> Assets.current_hash(:css)
    end
  end

  describe "rendered asset tags" do
    test "the catalog links the digest stylesheet with the nonce" do
      link = stylesheet(render(%{"book" => @book, "asset_base" => @base, "csp_nonce" => "host-nonce"}))

      assert LazyHTML.attribute(link, "href") == [Assets.url(:css, @base)]
      assert LazyHTML.attribute(link, "nonce") == ["host-nonce"]
    end

    test "a nil asset base omits the stylesheet link" do
      assert render(%{"book" => @book}) |> stylesheet() |> LazyHTML.attribute("href") == []
    end

    test "the unavailable action links the stylesheet when the base is present" do
      html = render(%{"book" => @book, "asset_base" => @base}, :unavailable)
      assert html |> stylesheet() |> LazyHTML.attribute("href") == [Assets.url(:css, @base)]
    end

    test "a configured nonce key places the host nonce on the link" do
      html =
        render(%{
          "book" => @book,
          "asset_base" => @base,
          "csp_nonce_assign_key" => :my_nonce,
          "csp_nonce" => "host-nonce"
        })

      assert html |> stylesheet() |> LazyHTML.attribute("nonce") == ["host-nonce"]
    end
  end

  defp asset_conn(kind, digest) do
    conn = Plug.Test.conn(:get, "#{@base}/#{kind}-#{digest}")
    %{conn | path_params: %{"digest" => digest}}
  end

  defp render(session, action \\ :catalog) do
    {:ok, socket} = BookLive.mount(%{}, session, %Phoenix.LiveView.Socket{})

    socket
    |> assign(:live_action, action)
    |> Map.fetch!(:assigns)
    |> BookLive.render()
    |> Safe.to_iodata()
    |> IO.iodata_to_binary()
  end

  defp stylesheet(html) do
    html |> LazyHTML.from_fragment() |> LazyHTML.query("link[rel=stylesheet]")
  end
end
