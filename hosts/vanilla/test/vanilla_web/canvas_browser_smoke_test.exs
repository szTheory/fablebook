defmodule VanillaWeb.CanvasBrowserSmokeTest do
  @moduledoc """
  FIDEL-07 Wave 0: prove the browser lane end to end on the thinnest real path.

  The UI catalog opens, the canvas iframe announces `fablebook:canvas` ready
  through the copied hook, and a trusted click reaches an element inside the
  canvas document. No sleeps, no screenshots, no CSP bypass.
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
        window.__fablebookMessages.push({
          type: data.type,
          state: data.state,
          screen: data.screen,
          origin: event.origin
        })
      }
    })
  })()
  """

  test "the UI catalog opens, the canvas announces ready and a click is dispatched", %{
    conn: conn
  } do
    conn = record_canvas_messages(conn)
    conn = conn |> visit(@workbench) |> assert_has("iframe#book-canvas")

    assert_canvas_ready(conn)

    within(conn, @canvas_selector, fn conn ->
      assert_has(conn, "#canvas-screen")
      click(conn, "#canvas-screen", "probe ok")
    end)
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

  defp assert_canvas_ready(conn) do
    PhoenixTest.Playwright.unwrap(conn, fn %{frame_id: frame_id} ->
      expression = """
      () => (window.__fablebookMessages || []).some(
        (message) => message.type === "fablebook:canvas" && message.state === "ready")
      """

      case PlaywrightEx.Frame.wait_for_function(frame_id,
             expression: expression,
             is_function: true,
             timeout: 10_000
           ) do
        {:ok, _} -> :ok
        {:error, error} -> flunk("canvas never announced ready: #{inspect(error)}")
      end
    end)
  end
end
