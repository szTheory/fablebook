defmodule VanillaWeb.CanvasBrowserReloadTest do
  @moduledoc """
  Row 8: the canvas iframe `src` changes at most once after the initial render
  and then stays stable. The single expected change is the unsigned dead render
  becoming the token-signed `?fbt=` URL after the LiveView connects.
  """
  use PhoenixTest.Playwright.Case, async: false

  import PhoenixTest

  @moduletag browser: :chromium

  @workbench "/dev/fablebook"
  @canvas_path_re ~r{^/dev/fablebook/canvas/vanilla/[^/]+/[^/]+$}

  @src_observer """
  (() => {
    window.__fablebookCanvasSrc = []
    const record = (el) => {
      if (!el || el.tagName !== "IFRAME" || el.id !== "book-canvas") return
      const src = el.getAttribute("src")
      if (window.__fablebookCanvasSrc.at(-1) !== src) window.__fablebookCanvasSrc.push(src)
    }
    new MutationObserver((mutations) => {
      for (const mutation of mutations) {
        if (mutation.type === "attributes" && mutation.attributeName === "src") record(mutation.target)
        for (const node of mutation.addedNodes) if (node.nodeType === 1) record(node)
      }
    }).observe(document, {
      subtree: true,
      childList: true,
      attributes: true,
      attributeFilter: ["src"]
    })
  })()
  """

  @message_recorder """
  (() => {
    window.__fablebookMessages = window.__fablebookMessages || []
    window.addEventListener("message", (event) => {
      const data = event.data
      if (data && data.type === "fablebook:canvas") {
        let search = ""
        try { search = (event.source && event.source.location && event.source.location.search) || "" } catch (_error) {}
        window.__fablebookMessages.push({ type: data.type, state: data.state, screen: data.screen, search })
      }
    })
  })()
  """

  test "the canvas iframe src changes at most once after the initial render", %{conn: conn} do
    conn = install_init_scripts(conn)
    conn = conn |> visit(@workbench) |> assert_has("iframe#book-canvas")

    assert_canvas_ready_signed(conn)
    wait_for_canvas_rendered(conn)

    first = js(conn, "() => window.__fablebookCanvasSrc || []")
    assert length(first) <= 2
    assert canvas_path(List.last(first)) =~ @canvas_path_re

    wait_for_second_signal(conn)

    second = js(conn, "() => window.__fablebookCanvasSrc || []")
    assert length(second) == length(first)
    assert canvas_path(List.last(second)) =~ @canvas_path_re
  end

  defp canvas_path(nil), do: nil
  defp canvas_path(src), do: src |> String.split("?", parts: 2) |> hd()

  defp install_init_scripts(conn) do
    PhoenixTest.Playwright.unwrap(conn, fn %{context_id: context_id} ->
      {:ok, _} =
        PlaywrightEx.BrowserContext.add_init_script(context_id,
          source: @src_observer,
          timeout: 10_000
        )

      {:ok, _} =
        PlaywrightEx.BrowserContext.add_init_script(context_id,
          source: @message_recorder,
          timeout: 10_000
        )
    end)
  end

  # The canvas iframe loads once unsigned, then again token-signed on connect.
  defp assert_canvas_ready_signed(conn) do
    wait_for(
      conn,
      """
      () => {
        const frame = document.querySelector("#book-canvas")
        const doc = frame && frame.contentDocument
        if (!doc || !doc.location || !doc.location.search.includes("fbt=")) return false
        return (window.__fablebookMessages || []).some(
          (message) => message.type === "fablebook:canvas" && message.state === "ready" &&
            message.search.includes("fbt="))
      }
      """,
      "canvas never announced its signed ready message"
    )
  end

  defp wait_for_canvas_rendered(conn) do
    wait_for(
      conn,
      """
      () => {
        const frame = document.querySelector("#book-canvas")
        const doc = frame && frame.contentDocument
        const screen = doc && doc.querySelector("#canvas-screen")
        return !!screen && screen.textContent.trim().length > 0
      }
      """,
      "the canvas never rendered a non-empty #canvas-screen"
    )
  end

  # The second observation waits on a product value, not a fixed timeout: the
  # LiveSocket is connected and the canvas still renders text.
  defp wait_for_second_signal(conn) do
    wait_for(
      conn,
      """
      () => {
        const frame = document.querySelector("#book-canvas")
        const doc = frame && frame.contentDocument
        const screen = doc && doc.querySelector("#canvas-screen")
        return !!(window.liveSocket && window.liveSocket.isConnected()) &&
          !!screen && screen.textContent.trim().length > 0
      }
      """,
      "the canvas never reached the connected, rendered second signal"
    )
  end

  defp wait_for(conn, expression, description) do
    case PlaywrightEx.Frame.wait_for_function(conn.frame_id,
           expression: expression,
           is_function: true,
           timeout: 15_000
         ) do
      {:ok, _} -> :ok
      {:error, error} -> flunk("#{description}: #{inspect(error)}")
    end
  end

  defp js(conn, expression, opts \\ []) do
    {:ok, value} =
      PlaywrightEx.Frame.evaluate(
        conn.frame_id,
        Keyword.merge([expression: expression, is_function: true, timeout: 10_000], opts)
      )

    value
  end
end
