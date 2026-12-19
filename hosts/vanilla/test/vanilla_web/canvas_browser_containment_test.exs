defmodule VanillaWeb.CanvasBrowserContainmentTest do
  @moduledoc """
  FIDEL-04: a failing Scenario's typed panel and the `browser_proofs` Scenario's
  styles and DOM stay inside their own canvas document while the UI catalog and
  a sibling canvas keep responding.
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

  setup do
    {:ok, catalog} = Fablebook.Catalog.load(VanillaWeb.Storybook, "compile")
    story = Enum.find(catalog.stories, &(&1.module == VanillaWeb.Storybook.Adversarial))
    {:ok, story_id: story.id}
  end

  test "the failing panel and the mutation stay in their own canvas documents", %{
    conn: conn,
    story_id: story_id
  } do
    conn = record_canvas_messages(conn)
    conn = conn |> visit(@workbench) |> assert_has("iframe#book-canvas")
    assert_canvas_ready_signed(conn)

    within(conn, @canvas_selector, fn canvas_conn ->
      assert_has(canvas_conn, "#canvas-probe")
      assert_has(canvas_conn, "[data-counter]")
      assert_has(canvas_conn, "[data-mutation-target]")
    end)

    assert_canvas_owns_the_mutation(conn)
    click_bump_and_assert_containment(conn)

    prove_sibling_and_failing_pages(conn, story_id)
  end

  defp assert_canvas_owns_the_mutation(conn) do
    data =
      js(conn, """
      () => {
        const frame = document.querySelector("#book-canvas")
        const doc = frame && frame.contentDocument
        if (!doc) return { canvas: false }
        const target = doc.querySelector("[data-mutation-target]")
        const style = target ? doc.defaultView.getComputedStyle(target) : null
        return {
          canvas: true,
          fontSize: style && style.fontSize,
          fontWeight: style && style.fontWeight,
          parentCounter: document.querySelectorAll("[data-counter]").length,
          parentProbe: document.querySelectorAll("#canvas-probe").length,
          parentTarget: document.querySelectorAll("[data-mutation-target]").length
        }
      }
      """)

    assert data["canvas"]
    assert data["fontSize"] == "18px"
    assert data["fontWeight"] == "600"
    assert data["parentCounter"] == 0
    assert data["parentProbe"] == 0
    assert data["parentTarget"] == 0
  end

  defp click_bump_and_assert_containment(conn) do
    within(conn, @canvas_selector, fn canvas_conn ->
      click(canvas_conn, "button[phx-click=bump]", "Bump")
    end)

    wait_for_canvas(
      conn,
      """
      () => {
        const frame = document.querySelector("#book-canvas")
        const doc = frame && frame.contentDocument
        const counter = doc && doc.querySelector("[data-counter]")
        return !!counter && counter.textContent.includes("count 1")
      }
      """,
      "the counter never reached count 1 inside its canvas"
    )

    assert js(conn, """
           () => {
             const frame = document.querySelector("#book-canvas")
             const doc = frame && frame.contentDocument
             return {
               counter: doc ? doc.querySelectorAll("[data-counter]").length : -1,
               parentCounter: document.querySelectorAll("[data-counter]").length,
               connected: !!(window.liveSocket && window.liveSocket.isConnected())
             }
           }
           """) == %{"counter" => 1, "parentCounter" => 0, "connected" => true}
  end

  defp prove_sibling_and_failing_pages(conn, story_id) do
    PhoenixTest.Playwright.unwrap(conn, fn %{context_id: context_id} ->
      sibling = open_canvas_page(context_id, canvas_url(story_id, "ok_control"))

      wait_for_frame(
        sibling,
        """
        () => {
          const screen = document.querySelector("#canvas-screen")
          return !!screen && screen.textContent.includes("probe ok")
        }
        """,
        "the sibling canvas never showed probe ok"
      )

      wait_for_frame(
        sibling,
        "() => !!(window.liveSocket && window.liveSocket.isConnected())",
        "the sibling canvas never connected its LiveSocket"
      )

      failing = open_canvas_page(context_id, canvas_url(story_id, "raises"))

      wait_for_frame(
        failing,
        """
        () => !!document.querySelector('[data-canvas-error][data-error-type="render_failed"]')
        """,
        "the failing canvas never showed the render_failed panel"
      )

      assert frame_eval(failing, "() => document.querySelectorAll('[data-counter]').length") == 0

      assert frame_eval(sibling, "() => document.querySelectorAll('[data-canvas-error]').length") ==
               0

      assert js(conn, """
             () => {
               const frame = document.querySelector("#book-canvas")
               const doc = frame && frame.contentDocument
               const screen = doc && doc.querySelector("#canvas-screen")
               return {
                 parentError: document.querySelectorAll("[data-canvas-error]").length,
                 screen: screen && screen.getAttribute("data-screen"),
                 target: !!(doc && doc.querySelector("[data-mutation-target]"))
               }
             }
             """) == %{"parentError" => 0, "screen" => "browser_proofs", "target" => true}

      wait_for_frame(
        sibling,
        """
        () => {
          const screen = document.querySelector("#canvas-screen")
          return !!screen && screen.textContent.includes("probe ok")
        }
        """,
        "the sibling canvas stopped showing probe ok"
      )
    end)
  end

  defp canvas_url(story_id, scenario_id) do
    VanillaWeb.Endpoint.url() <>
      "/dev/fablebook/canvas/vanilla/#{URI.encode_www_form(story_id)}/#{URI.encode_www_form(scenario_id)}"
  end

  defp open_canvas_page(context_id, url) do
    {:ok, %{main_frame: %{guid: frame_id}}} =
      PlaywrightEx.BrowserContext.new_page(context_id, timeout: 10_000)

    {:ok, _} =
      PlaywrightEx.Frame.goto(frame_id, url: url, wait_until: "load", timeout: 10_000)

    frame_id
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

  # The canvas iframe loads once unsigned, then again token-signed on connect.
  # Wait for the signed document's own ready message before interacting.
  defp assert_canvas_ready_signed(conn) do
    wait_for_canvas(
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

  defp wait_for_canvas(conn, expression, description) do
    case PlaywrightEx.Frame.wait_for_function(conn.frame_id,
           expression: expression,
           is_function: true,
           timeout: 15_000
         ) do
      {:ok, _} -> :ok
      {:error, error} -> flunk("#{description}: #{inspect(error)}")
    end
  end

  defp wait_for_frame(frame_id, expression, description) do
    case PlaywrightEx.Frame.wait_for_function(frame_id,
           expression: expression,
           is_function: true,
           timeout: 15_000
         ) do
      {:ok, _} -> :ok
      {:error, error} -> flunk("#{description}: #{inspect(error)}")
    end
  end

  defp frame_eval(frame_id, expression) do
    {:ok, value} =
      PlaywrightEx.Frame.evaluate(frame_id,
        expression: expression,
        is_function: true,
        timeout: 10_000
      )

    value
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
