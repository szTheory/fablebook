defmodule VanillaWeb.CanvasBrowserNavigationTest do
  @moduledoc """
  FIDEL-05: a same-origin link click and a form submit inside the Canvas are
  absorbed. The iframe keeps its URL and the signed-topic log records the
  navigation intent as "Would navigate to /x".
  """
  use PhoenixTest.Playwright.Case, async: false

  import PhoenixTest

  @moduletag browser: :chromium

  @workbench "/dev/fablebook"
  @canvas_selector "iframe#book-canvas >> internal:control=enter-frame"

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

  test "a link click and a form submit are absorbed and logged as navigation intents", %{
    conn: conn
  } do
    conn = record_canvas_messages(conn)
    conn = conn |> visit(@workbench) |> assert_has("iframe#book-canvas")

    assert_canvas_ready(conn)

    src_path = canvas_url_path(conn)

    within(conn, @canvas_selector, fn canvas_conn ->
      click(canvas_conn, "#canvas-link", "Go somewhere")
    end)

    wait_for_event_log(conn, "Would navigate to /somewhere")
    assert canvas_url_path(conn) == src_path

    within(conn, @canvas_selector, fn canvas_conn ->
      click(canvas_conn, "#canvas-submit", "Submit")
    end)

    wait_for_event_log(conn, "Would navigate to /submitted")
    assert canvas_url_path(conn) == src_path

    log = event_log_text(conn)
    assert log =~ "Would navigate to /somewhere"
    assert log =~ "Would navigate to /submitted"
  end

  defp record_canvas_messages(conn) do
    PhoenixTest.Playwright.unwrap(conn, fn %{context_id: context_id} ->
      {:ok, _} =
        PlaywrightEx.BrowserContext.add_init_script(context_id,
          source: @message_recorder,
          timeout: 10_000
        )
    end)
  end

  # The workbench first renders the canvas without a token, then re-signs the
  # src on connect, so the canvas document reloads once. Wait for the signed
  # document's own ready message (the one whose source URL carries `fbt=`),
  # otherwise the click races the reload and lands on the unsigned document.
  defp assert_canvas_ready(conn) do
    PhoenixTest.Playwright.unwrap(conn, fn %{frame_id: frame_id} ->
      expression = """
      () => {
        const frame = document.querySelector("#book-canvas")
        const doc = frame && frame.contentDocument
        if (!doc || !doc.location || !doc.location.search.includes("fbt=")) return false
        return (window.__fablebookMessages || []).some(
          (message) => message.type === "fablebook:canvas" && message.state === "ready" &&
            message.search.includes("fbt="))
      }
      """

      case PlaywrightEx.Frame.wait_for_function(frame_id,
             expression: expression,
             is_function: true,
             timeout: 15_000
           ) do
        {:ok, _} -> :ok
        {:error, error} -> flunk("canvas never announced ready: #{inspect(error)}")
      end
    end)
  end

  defp wait_for_event_log(conn, text) do
    PhoenixTest.Playwright.unwrap(conn, fn %{frame_id: frame_id} ->
      expression = """
      () => {
        const log = document.querySelector("#workbench-event-log")
        return !!log && log.textContent.includes(#{inspect(text)})
      }
      """

      case PlaywrightEx.Frame.wait_for_function(frame_id,
             expression: expression,
             is_function: true,
             timeout: 10_000
           ) do
        {:ok, _} -> :ok
        {:error, error} -> flunk("the event log never recorded #{inspect(text)}: #{inspect(error)}")
      end
    end)
  end

  # The canvas document's own URL path. The `fbt` token is signed with a
  # 60-second bucket, so a re-render can re-mint it; the path is the stable
  # identity and the honest "keeps its URL" proof.
  defp canvas_url_path(conn) do
    js(conn, """
    () => {
      const frame = document.querySelector("#book-canvas")
      const doc = frame && frame.contentDocument
      return doc && doc.location ? doc.location.pathname : null
    }
    """)
  end

  defp event_log_text(conn) do
    js(conn, """
    () => {
      const log = document.querySelector("#workbench-event-log")
      return log ? log.textContent : ""
    }
    """)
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
