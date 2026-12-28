defmodule VanillaWeb.HostConsumptionBrowserTest do
  @moduledoc """
  ASSET-08: a fresh `hosts/vanilla` full page load consumes the shipped
  stylesheet and classic hook bundle. The proof reads the shipped stylesheet's
  computed chrome values, confirms all three hooks are registered and that the
  Canvas and copy hooks mount on elements rendered by `BookLive` (the Journey
  hook's only consumer is retired), and asserts the browser reported no console
  or page errors across the navigation path.
  """
  use PhoenixTest.Playwright.Case, async: false

  import PhoenixTest

  @moduletag browser: :chromium

  @workbench "/dev/fablebook"
  @journey "/dev/fablebook-long/book/long_names/journeys/long-names#journey-step-1"

  @css_hash Fablebook.Assets.current_hash(:css)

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
          search: (event.source && event.source.location && event.source.location.search) || ""
        })
      }
    })
  })()
  """

  setup do
    Agent.update(VanillaWeb.E2e.Errors, fn _ -> [] end)
    :ok
  end

  test "the shipped stylesheet and hooks are applied on a fresh full page load", %{conn: conn} do
    conn = record_canvas_messages(conn)
    conn = conn |> visit(@workbench) |> assert_has("iframe#book-canvas")

    assert_shipped_styles(conn)
    assert_hook_registration(conn)
    assert_canvas_mounts(conn)
    assert_copy_hook_mounts(conn)

    conn = conn |> visit(@journey)
    assert_step_fragment_focus(conn)

    assert js(conn, "() => true")
    assert Agent.get(VanillaWeb.E2e.Errors, & &1) == []
  end

  test "the unavailable page is styled and links back to this host's catalog", %{conn: conn} do
    conn = conn |> visit("/dev/fablebook/book")

    assert_has(conn, ".unavailable-state h1", text: "Screen unavailable")

    data =
      js(conn, """
      () => {
        const heading = document.querySelector(".unavailable-state h1")
        const link = document.querySelector(".unavailable-state a.text-link")
        if (!heading || !link) return null
        const style = getComputedStyle(heading)
        return {fontSize: style.fontSize, fontWeight: style.fontWeight, href: link.getAttribute("href")}
      }
      """)

    assert %{"fontSize" => "24px", "fontWeight" => "600", "href" => "/dev/fablebook"} = data

    assert js(conn, "() => true")
    assert Agent.get(VanillaWeb.E2e.Errors, & &1) == []
  end

  defp assert_shipped_styles(conn) do
    data =
      js(conn, """
      () => {
        const read = (selector) => {
          const el = document.querySelector(selector)
          if (!el) return null
          const style = getComputedStyle(el)
          return {
            display: style.display,
            gridTemplateColumns: style.gridTemplateColumns,
            position: style.position,
            backgroundColor: style.backgroundColor,
            borderRightWidth: style.borderRightWidth,
            borderRightColor: style.borderRightColor,
            borderTopWidth: style.borderTopWidth,
            padding: style.padding,
            paddingTop: style.paddingTop,
            paddingLeft: style.paddingLeft,
            minHeight: style.minHeight
          }
        }
        const sheets = Array.from(document.styleSheets).map((sheet) => {
          let rules = -1
          try { rules = sheet.cssRules.length } catch (error) { rules = -1 }
          return { href: sheet.href, rules }
        })
        return {
          catalog: read(".ui-catalog"),
          sidebar: read(".catalog-sidebar"),
          main: read(".catalog-main"),
          shell: read(".canvas-shell"),
          canvas: read("#book-canvas"),
          sheets
        }
      }
      """)

    assert data["catalog"]["display"] == "grid"
    assert data["catalog"]["gridTemplateColumns"] |> String.split(" ") |> hd() == "256px"

    assert data["sidebar"]["position"] == "sticky"
    assert data["sidebar"]["backgroundColor"] == "rgb(246, 244, 239)"
    assert data["sidebar"]["borderRightWidth"] == "1px"
    assert data["sidebar"]["borderRightColor"] == "rgb(217, 214, 206)"

    assert data["main"]["paddingTop"] == "32px"
    assert data["main"]["paddingLeft"] == "32px"
    assert data["main"]["backgroundColor"] == "rgb(255, 255, 255)"

    assert data["shell"]["padding"] == "0px"
    assert data["shell"]["borderTopWidth"] == "1px"

    assert data["canvas"]["minHeight"] == "0px"

    assert Enum.any?(data["sheets"], fn sheet ->
             String.ends_with?(sheet["href"] || "", "/dev/fablebook/assets/css-#{@css_hash}") and
               sheet["rules"] > 0
           end)
  end

  defp assert_hook_registration(conn) do
    keys = js(conn, "() => Object.keys(window.FablebookHooks || {}).sort()")

    assert keys == [
             "FablebookCanvas",
             "FablebookCopyScenario",
             "FablebookJourneySteps",
             "FablebookStates",
             "FablebookTheme"
           ]
  end

  defp assert_canvas_mounts(conn) do
    wait_for_function(
      conn,
      """
      () => (window.__fablebookMessages || []).some(
        (message) => message.type === "fablebook:canvas" && message.state === "ready")
      """,
      "canvas never announced ready"
    )

    message_screen =
      js(conn, """
      () => {
        const message = (window.__fablebookMessages || []).find(
          (m) => m.type === "fablebook:canvas" && m.state === "ready")
        return message && message.screen
      }
      """)

    canvas_screen = js(conn, "() => document.querySelector('#book-canvas').dataset.screen")

    assert is_binary(message_screen)
    assert message_screen == canvas_screen
  end

  defp assert_copy_hook_mounts(conn) do
    conn = click(conn, "#scenario-attrs-toggle")
    conn = click(conn, "#scenario-copy-action", "Copy as scenario")

    wait_for_function(
      conn,
      """
      () => !!document.querySelector(".scenario-copy-success, .scenario-copy-failure")
      """,
      "the copy action never reached a terminal outcome"
    )
  end

  defp assert_step_fragment_focus(conn) do
    wait_for_function(
      conn,
      """
      () => {
        const step = document.querySelector("h3#journey-step-1")
        return !!step &&
          document.activeElement === step &&
          step.getAttribute("tabindex") === "-1"
      }
      """,
      "the Journey step heading never received fragment focus"
    )
  end

  defp wait_for_function(conn, expression, description) do
    PhoenixTest.Playwright.unwrap(conn, fn %{frame_id: frame_id} ->
      case PlaywrightEx.Frame.wait_for_function(frame_id,
             expression: expression,
             is_function: true,
             timeout: 15_000
           ) do
        {:ok, _} -> :ok
        {:error, error} -> flunk("#{description}: #{inspect(error)}")
      end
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

  defp js(conn, expression, opts \\ []) do
    {:ok, value} =
      PlaywrightEx.Frame.evaluate(
        conn.frame_id,
        Keyword.merge([expression: expression, is_function: true, timeout: 10_000], opts)
      )

    value
  end
end
