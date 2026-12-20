defmodule VanillaWeb.CanvasErrorStatesTest do
  @moduledoc """
  Phase 26 backstop: the expired-token, render-failure, render-timeout and
  memory-limit panels render their documented headings and copy.
  """
  use VanillaWeb.ConnCase, async: false

  import Phoenix.LiveViewTest

  alias Fablebook.CanvasToken

  @canvas "/dev/fablebook/canvas/vanilla/adversarial"
  @header_canvas "/dev/fablebook/canvas/vanilla/header/title_only"

  test "an expired token renders the expired-link panel and no canvas screen", %{conn: conn} do
    expired =
      CanvasToken.mint(VanillaWeb.Endpoint, CanvasToken.new_id(),
        now: System.system_time(:second) - 301
      )

    url = "#{@header_canvas}?#{CanvasToken.query_key()}=#{expired}"
    {:ok, _view, html} = live(conn, url)

    doc = LazyHTML.from_fragment(html)

    assert LazyHTML.query(doc, "[data-canvas-token-error]") |> Enum.count() == 1
    assert LazyHTML.query(doc, ~s([data-error-type="invalid_canvas_token"])) |> Enum.count() == 1
    assert LazyHTML.query(doc, "#canvas-screen") |> Enum.count() == 0
    assert html =~ "This Canvas link has expired"
    assert html =~ "Reload the UI catalog to refresh this Canvas"
  end

  test "a render failure renders the documented failure heading and copy" do
    html = render_canvas_state("raises")

    assert_error_panel(html, "render_failed")
    assert html =~ "Screen unavailable"
    assert html =~ "This Scenario could not be rendered."
    assert html =~ "Check the Scenario function and its component for errors."
  end

  test "a render timeout renders the documented timeout copy" do
    html = render_canvas_state("times_out")

    assert_error_panel(html, "render_timeout")
    assert html =~ "Screen unavailable"
    assert html =~ "This Scenario took longer than 2 seconds to render."
  end

  test "a memory-limit render renders the documented memory copy" do
    html = render_canvas_state("exhausts_heap")

    assert_error_panel(html, "render_memory_exceeded")
    assert html =~ "Screen unavailable"
    assert html =~ "This Scenario used more memory than the render limit allows."
  end

  defp assert_error_panel(html, type) do
    doc = LazyHTML.from_fragment(html)

    assert LazyHTML.query(doc, "[data-canvas-error]") |> Enum.count() == 1
    assert LazyHTML.query(doc, ~s([data-error-type="#{type}"])) |> Enum.count() == 1
  end

  defp render_canvas_state(scenario_id) do
    {:ok, socket} =
      Fablebook.BookLive.mount(
        %{},
        %{"book" => VanillaWeb.Storybook},
        %Phoenix.LiveView.Socket{}
      )

    socket = Phoenix.Component.assign(socket, :live_action, :canvas)

    {:noreply, socket} =
      Fablebook.BookLive.handle_params(
        %{"book_id" => "vanilla", "story_id" => "adversarial", "scenario_id" => scenario_id},
        "http://localhost#{@canvas}/#{scenario_id}",
        socket
      )

    socket.assigns
    |> Fablebook.BookLive.render()
    |> Phoenix.HTML.Safe.to_iodata()
    |> IO.iodata_to_binary()
  end
end
