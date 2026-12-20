defmodule Fablebook.RouterCanvasTest.Book do
  @moduledoc false
end

defmodule Fablebook.RouterCanvasTest.Layouts do
  @moduledoc false
end

defmodule Fablebook.RouterCanvasTest.PlainRouter do
  use Phoenix.Router
  import Fablebook.Router

  pipeline :browser do
    plug :accepts, ["html"]
  end

  pipeline :canvas_extra do
    plug :accepts, ["html"]
  end

  scope "/dev" do
    pipe_through :browser

    fablebook "/fablebook", Fablebook.RouterCanvasTest.Book
  end
end

defmodule Fablebook.RouterCanvasTest.PipelineRouter do
  use Phoenix.Router
  import Fablebook.Router

  pipeline :browser do
    plug :accepts, ["html"]
  end

  pipeline :canvas_extra do
    plug :put_secure_browser_headers
  end

  scope "/dev" do
    pipe_through :browser

    fablebook "/fablebook", Fablebook.RouterCanvasTest.Book, canvas_pipeline: :canvas_extra
  end
end

defmodule Fablebook.RouterCanvasTest.LayoutRouter do
  use Phoenix.Router
  import Fablebook.Router

  alias Fablebook.RouterCanvasTest.Layouts
  alias Fablebook.RouterCanvasTest.NoLayoutRouter

  pipeline :browser do
    plug :accepts, ["html"]
  end

  scope "/dev" do
    pipe_through :browser

    fablebook "/fablebook", Fablebook.RouterCanvasTest.Book,
      canvas_root_layout: {Layouts, :canvas_root}
  end
end

defmodule Fablebook.RouterCanvasTest.NoLayoutRouter do
  use Phoenix.Router
  import Fablebook.Router

  pipeline :browser do
    plug :accepts, ["html"]
  end

  scope "/dev" do
    pipe_through :browser

    fablebook "/fablebook", Fablebook.RouterCanvasTest.Book, canvas_root_layout: false
  end
end

defmodule Fablebook.RouterCanvasTest do
  use ExUnit.Case, async: true

  alias Fablebook.RouterCanvasTest.LayoutRouter
  alias Fablebook.RouterCanvasTest.Layouts
  alias Fablebook.RouterCanvasTest.NoLayoutRouter
  alias Fablebook.RouterCanvasTest.PipelineRouter
  alias Fablebook.RouterCanvasTest.PlainRouter

  @canvas_path "/dev/fablebook/canvas/:book_id/:story_id/:scenario_id"

  defp route(router, path), do: Enum.find(router.__routes__(), &(&1.path == path))

  defp pipelines(router, path) do
    concrete = path |> String.replace(~r{:\w+}, "x") |> String.replace("*rest", "x")
    Phoenix.Router.route_info(router, "GET", concrete, "").pipe_through
  end

  defp live_session(router, path) do
    {_, _, _, session} = route(router, path).metadata.phoenix_live_view
    session
  end

  defp compile_mount(opts_source) do
    Code.compile_string("""
    defmodule Fablebook.RouterCanvasTest.Throwaway#{System.unique_integer([:positive])} do
      use Phoenix.Router
          import Fablebook.Router

      pipeline :browser do
        plug :accepts, ["html"]
      end

      scope "/dev" do
        pipe_through :browser
        fablebook "/fablebook", Fablebook.RouterCanvasTest.Book, #{opts_source}
      end
    end
    """)
  end

  defp compiled_router(opts_source) do
    Enum.find_value(compile_mount(opts_source), fn {module, _binary} ->
      if function_exported?(module, :__routes__, 0), do: module
    end)
  end

  test "without options the canvas session has no root layout and no extra pipeline" do
    paths = Enum.map(PlainRouter.__routes__(), & &1.path)

    assert "/dev/fablebook" in paths
    assert "/dev/fablebook/canvas" in paths
    assert @canvas_path in paths
    assert "/dev/fablebook/canvas/*rest" in paths

    canvas = live_session(PlainRouter, @canvas_path)
    assert canvas.name == :fablebook_canvas
    refute Map.has_key?(canvas.extra, :root_layout)
    assert pipelines(PlainRouter, @canvas_path) == [:browser]
  end

  test "only the canvas live_session has layout false" do
    assert live_session(PlainRouter, @canvas_path).extra.layout == false

    catalog = live_session(PlainRouter, "/dev/fablebook")
    assert catalog.name == :fablebook_catalog
    refute Map.has_key?(catalog.extra, :layout)
  end

  test "canvas_pipeline adds one pipeline to the canvas routes only" do
    assert pipelines(PipelineRouter, @canvas_path) == [:browser, :canvas_extra]

    assert pipelines(PipelineRouter, "/dev/fablebook/canvas") == [
             :browser,
             :canvas_extra
           ]

    assert pipelines(PipelineRouter, "/dev/fablebook") == [:browser]
  end

  test "canvas_root_layout sets the canvas root layout and leaves the catalog without one" do
    assert live_session(LayoutRouter, @canvas_path).extra.root_layout == {Layouts, :canvas_root}
    refute Map.has_key?(live_session(LayoutRouter, "/dev/fablebook").extra, :root_layout)

    assert live_session(NoLayoutRouter, @canvas_path).extra.root_layout ==
             false
  end

  test "the nested pipeline scope adds no URL prefix" do
    assert Enum.sort(Enum.map(PipelineRouter.__routes__(), & &1.path)) ==
             Enum.sort(Enum.map(PlainRouter.__routes__(), & &1.path))
  end

  test "invalid options fail at compile time naming the option" do
    assert_raise CompileError, ~r/unknown options \[:canvas_unknown\]/, fn ->
      compile_mount("canvas_unknown: :x")
    end

    assert_raise CompileError, ~r/canvas_pipeline/, fn ->
      compile_mount(~s(canvas_pipeline: "browser"))
    end

    assert_raise CompileError, ~r/canvas_root_layout/, fn ->
      compile_mount("canvas_root_layout: :layout")
    end

    assert_raise CompileError, ~r/canvas_root_layout/, fn ->
      compile_mount("canvas_root_layout: {Fablebook.RouterCanvasTest.Layouts, \"root\"}")
    end
  end

  test "naming the enclosing pipeline in canvas_pipeline fails at compile time" do
    assert_raise ArgumentError, ~r/browser/, fn ->
      compile_mount("canvas_pipeline: :browser")
    end
  end

  test "the asset routes are served from the browser pipeline" do
    for path <- ["/dev/fablebook/assets/css-:digest", "/dev/fablebook/assets/js-:digest"] do
      assert route(PlainRouter, path).path == path
      assert pipelines(PlainRouter, path) == [:browser]
    end
  end

  test "the catalog and canvas sessions carry the mount-prefixed asset base and nonce key" do
    expected =
      {Fablebook.Router, :__session__,
       [Fablebook.RouterCanvasTest.Book, "/dev/fablebook/assets", :csp_nonce]}

    assert live_session(PlainRouter, "/dev/fablebook").extra.session == expected
    assert live_session(PlainRouter, @canvas_path).extra.session == expected
  end

  test "a custom csp_nonce_assign_key is carried by both sessions" do
    router = compiled_router("csp_nonce_assign_key: :my_nonce")

    expected =
      {Fablebook.Router, :__session__,
       [Fablebook.RouterCanvasTest.Book, "/dev/fablebook/assets", :my_nonce]}

    assert live_session(router, "/dev/fablebook").extra.session == expected
    assert live_session(router, @canvas_path).extra.session == expected
  end

  test "csp_nonce_assign_key rejects nil, true and false at compile time" do
    for value <- ["nil", "true", "false"] do
      assert_raise CompileError, ~r/csp_nonce_assign_key/, fn ->
        compile_mount("csp_nonce_assign_key: #{value}")
      end
    end
  end

  test "an unknown csp_nonce option still raises unknown options" do
    assert_raise CompileError, ~r/unknown options \[:csp_nonce_unknown\]/, fn ->
      compile_mount("csp_nonce_unknown: :x")
    end
  end

  test "__session__/4 carries the book, base, configured key and nonce" do
    conn = %Plug.Conn{assigns: %{csp_nonce: "nonce-abc"}}

    session =
      Fablebook.Router.__session__(
        conn,
        Fablebook.RouterCanvasTest.Book,
        "/dev/fablebook/assets",
        :csp_nonce
      )

    assert session["book"] == Fablebook.RouterCanvasTest.Book
    assert session["asset_base"] == "/dev/fablebook/assets"
    assert session["csp_nonce_assign_key"] == :csp_nonce
    assert session["csp_nonce"] == "nonce-abc"
  end

  test "__session__/4 reads a custom nonce key" do
    conn = %Plug.Conn{assigns: %{my_nonce: "host-nonce"}}

    session =
      Fablebook.Router.__session__(
        conn,
        Fablebook.RouterCanvasTest.Book,
        "/dev/fablebook/assets",
        :my_nonce
      )

    assert session["csp_nonce_assign_key"] == :my_nonce
    assert session["csp_nonce"] == "host-nonce"
  end
end
