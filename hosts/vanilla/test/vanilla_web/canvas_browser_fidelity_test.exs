defmodule VanillaWeb.CanvasBrowserFidelityTest do
  @moduledoc """
  FIDEL-03: a browser opens the default canvas and sees the host's parsed
  stylesheet, the `browser_proofs` h1's computed utility styles, the host font
  stack and zero `securitypolicyviolation` entries; a nonce-less inline script
  is blocked and recorded.
  """
  use PhoenixTest.Playwright.Case, async: false

  import PhoenixTest

  @moduletag browser: :chromium

  @workbench "/dev/fablebook"
  @canvas_selector "iframe#book-canvas >> internal:control=enter-frame"

  @csp_collector """
  (() => {
    window.__fablebookCspViolations = window.__fablebookCspViolations || []
    document.addEventListener("securitypolicyviolation", (event) => {
      window.__fablebookCspViolations.push({
        directive: event.effectiveDirective || event.violatedDirective,
        blockedURI: event.blockedURI,
        disposition: event.disposition
      })
    }, true)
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

  test "the canvas renders the host stylesheet, utilities and fonts with no CSP violations", %{
    conn: conn
  } do
    conn = install_init_scripts(conn)
    conn = conn |> visit(@workbench) |> assert_has("iframe#book-canvas")

    assert_canvas_ready(conn)

    within(conn, @canvas_selector, fn canvas_conn ->
      assert_has(canvas_conn, "#canvas-screen")
      assert_has(canvas_conn, "#canvas-screen h1", text: "browser proofs")
    end)

    wait_for_stylesheet(conn)

    data =
      js(conn, """
      () => {
        const frame = document.querySelector("#book-canvas")
        const doc = frame && frame.contentDocument
        const h1 = doc && doc.querySelector("#canvas-screen h1")
        const h1Style = h1 ? doc.defaultView.getComputedStyle(h1) : null
        const bodyStyle = doc && doc.body ? doc.defaultView.getComputedStyle(doc.body) : null
        const parentBody = getComputedStyle(document.body)
        const sheets = doc
          ? Array.from(doc.styleSheets).map((sheet) => {
              let rules = -1
              try { rules = sheet.cssRules.length } catch (error) { rules = -1 }
              return { href: sheet.href, rules }
            })
          : []
        return {
          canvas: !!doc,
          sheets,
          fontSize: h1Style && h1Style.fontSize,
          fontWeight: h1Style && h1Style.fontWeight,
          canvasFont: bodyStyle && bodyStyle.fontFamily,
          parentFont: parentBody.fontFamily
        }
      }
      """)

    assert data["canvas"]

    assert Enum.any?(data["sheets"], fn sheet ->
             String.ends_with?(sheet["href"] || "", "/assets/css/app.css") and sheet["rules"] > 0
           end)

    assert data["fontSize"] == "18px"
    assert data["fontWeight"] == "600"
    assert data["canvasFont"] == data["parentFont"]

    assert js(conn, """
           () => document.querySelector("#book-canvas").contentWindow.__fablebookCspViolations
           """) == []

    assert_positive_control(conn)
  end

  test "the real hook ready message and an independent canvas event reach the signed-topic log", %{
    conn: conn
  } do
    conn = install_init_scripts(conn)
    conn = conn |> visit(@workbench) |> assert_has("iframe#book-canvas")

    assert_canvas_ready_signed(conn)

    ready =
      js(conn, """
      () => (window.__fablebookMessages || []).filter(
        (message) => message.type === "fablebook:canvas" && message.state === "ready" &&
          message.screen === "browser_proofs" && message.search.includes("fbt="))
      """)

    assert [_ | _] = ready

    within(conn, @canvas_selector, fn canvas_conn ->
      click(canvas_conn, "#canvas-probe", "Probe")
    end)

    wait_for_workbench_log(conn, "Event recorded: canvas_probe")

    log =
      js(conn, """
      () => {
        const region = document.querySelector("#workbench-event-log")
        return region ? region.textContent : ""
      }
      """)

    assert log =~ "Event recorded: canvas_probe"
  end

  defp install_init_scripts(conn) do
    PhoenixTest.Playwright.unwrap(conn, fn %{context_id: context_id} ->
      {:ok, _} =
        PlaywrightEx.BrowserContext.add_init_script(context_id,
          source: @csp_collector,
          timeout: 10_000
        )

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

  # The workbench first renders the canvas without a token, then re-signs the
  # src on connect, so the canvas reloads once. Wait for the signed document's
  # own ready message (source URL carries `fbt=`) before any interaction.
  defp assert_canvas_ready_signed(conn) do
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

  defp wait_for_workbench_log(conn, text) do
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

  defp wait_for_stylesheet(conn) do
    PhoenixTest.Playwright.unwrap(conn, fn %{frame_id: frame_id} ->
      expression = """
      () => {
        const frame = document.querySelector("#book-canvas")
        const doc = frame && frame.contentDocument
        if (!doc) return false
        const sheet = Array.from(doc.styleSheets).find(
          (candidate) => candidate.href && candidate.href.endsWith("/assets/css/app.css"))
        if (!sheet) return false
        try { return sheet.cssRules.length > 0 } catch (error) { return false }
      }
      """

      case PlaywrightEx.Frame.wait_for_function(frame_id,
             expression: expression,
             is_function: true,
             timeout: 10_000
           ) do
        {:ok, _} ->
          :ok

        {:error, error} ->
          flunk("the host app.css was not parsed in the canvas: #{inspect(error)}")
      end
    end)
  end

  defp assert_positive_control(conn) do
    js(conn, """
    () => {
      const frame = document.querySelector("#book-canvas")
      const doc = frame.contentDocument
      const script = doc.createElement("script")
      script.textContent = "window.__fablebookPositiveControl = true"
      doc.head.appendChild(script)
      return true
    }
    """)

    PhoenixTest.Playwright.unwrap(conn, fn %{frame_id: frame_id} ->
      expression = """
      () => {
        const frame = document.querySelector("#book-canvas")
        const violations = frame && frame.contentWindow && frame.contentWindow.__fablebookCspViolations
        return Array.isArray(violations) && violations.some(
          (violation) => typeof violation.directive === "string" &&
            violation.directive.startsWith("script-src"))
      }
      """

      case PlaywrightEx.Frame.wait_for_function(frame_id,
             expression: expression,
             is_function: true,
             timeout: 10_000
           ) do
        {:ok, _} -> :ok
        {:error, error} -> flunk("a nonce-less inline script was not blocked: #{inspect(error)}")
      end
    end)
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
