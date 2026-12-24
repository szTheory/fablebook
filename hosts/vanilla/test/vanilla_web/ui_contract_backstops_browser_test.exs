defmodule VanillaWeb.UIContractBackstopsBrowserTest do
  @moduledoc """
  Phase 26 backstops proved in the browser lane: the catalog has no horizontal
  overflow at 320px, the sidebar scrolls independently at a short desktop
  viewport, and long Book, Journey, Scenario, component and Step names wrap
  without truncating or widening the page.
  """
  use PhoenixTest.Playwright.Case, async: false

  import PhoenixTest

  @moduletag browser: :chromium

  @workbench "/dev/fablebook"
  @long_book "/dev/fablebook-long"
  @journey "/dev/fablebook-long/book/long_names/journeys/long-names"

  @tag browser_context_opts: [viewport: %{width: 320, height: 800}]
  test "the catalog and the long-name catalog have no horizontal overflow at 320px", %{
    conn: conn
  } do
    for path <- [@workbench, @long_book] do
      conn = conn |> visit(path) |> assert_has(".catalog-sidebar")

      data = js(conn, viewport_metrics())

      assert data["documentScrollWidth"] <= data["innerWidth"],
             "#{path} overflows horizontally: #{inspect(data)}"

      assert data["sidebarScrollHeight"] <= data["sidebarClientHeight"] + 1,
             "#{path} clips sidebar content: #{inspect(data)}"

      canvas =
        js(conn, """
        () => {
          const canvas = document.querySelector("#book-canvas")
          if (!canvas) return null
          const rect = canvas.getBoundingClientRect()
          return { top: rect.top, bottom: rect.bottom, height: rect.height, innerHeight: window.innerHeight }
        }
        """)

      assert canvas["height"] > 0, "#{path} renders no canvas: #{inspect(canvas)}"

      scroll_y =
        js(conn, """
        () => {
          window.scrollTo(0, document.documentElement.scrollHeight)
          return window.scrollY
        }
        """)

      assert canvas["bottom"] <= canvas["innerHeight"] + 1 or scroll_y > 0,
             "#{path} neither fits its canvas nor scrolls to it: #{inspect(canvas)}"
    end
  end

  @tag browser_context_opts: [viewport: %{width: 1280, height: 400}]
  test "the sidebar scrolls independently at a short desktop viewport", %{conn: conn} do
    conn = conn |> visit(@long_book) |> assert_has(".catalog-sidebar")

    data = js(conn, viewport_metrics())

    assert data["sidebarOverflowY"] == "auto"
    assert data["sidebarPosition"] == "sticky"
    assert data["sidebarScrollHeight"] > data["sidebarClientHeight"]
    assert data["documentScrollWidth"] <= data["innerWidth"]

    scroll =
      js(conn, """
      () => {
        const sidebar = document.querySelector(".catalog-sidebar")
        sidebar.scrollTop = 100
        return {sidebarScrollTop: sidebar.scrollTop, windowScrollY: window.scrollY}
      }
      """)

    assert scroll["sidebarScrollTop"] > 0
    assert scroll["windowScrollY"] == 0
  end

  @tag browser_context_opts: [viewport: %{width: 320, height: 800}]
  test "long Book, Journey, Scenario and component names wrap without truncation", %{conn: conn} do
    conn = conn |> visit(@long_book) |> assert_has(".catalog-sidebar")

    data =
      js(conn, """
      () => {
        const read = (selector) => {
          const el = document.querySelector(selector)
          if (!el) return null
          const style = getComputedStyle(el)
          return {
            text: el.textContent.trim(),
            scrollWidth: el.scrollWidth,
            clientWidth: el.clientWidth,
            whiteSpace: style.whiteSpace,
            textOverflow: style.textOverflow
          }
        }
        return {
          book: read(".book-link"),
          journey: read(".journey-link"),
          component: read(".component-entry .component-name"),
          innerWidth: window.innerWidth,
          documentScrollWidth: document.documentElement.scrollWidth
        }
      }
      """)

    for key <- ["book", "journey", "component"] do
      entry = data[key]

      assert entry, "the long-name catalog has no #{key} element"
      assert String.length(entry["text"]) > 40, "#{key} name is too short to prove wrapping"

      assert entry["scrollWidth"] <= entry["clientWidth"] + 1,
             "#{key} truncates: #{inspect(entry)}"

      assert entry["whiteSpace"] != "nowrap", "#{key} forbids wrapping: #{inspect(entry)}"

      assert entry["textOverflow"] != "ellipsis",
             "#{key} truncates with an ellipsis: #{inspect(entry)}"
    end

    assert data["documentScrollWidth"] <= data["innerWidth"],
           "long names widened the page: #{inspect(data)}"

    conn = conn |> visit(@journey) |> assert_has("h3#journey-step-1")

    detail =
      js(conn, """
      () => {
        const read = (selector) => {
          const el = document.querySelector(selector)
          if (!el) return null
          const style = getComputedStyle(el)
          return {
            text: el.textContent.trim(),
            scrollWidth: el.scrollWidth,
            clientWidth: el.clientWidth,
            whiteSpace: style.whiteSpace,
            textOverflow: style.textOverflow,
            tabindex: el.getAttribute("tabindex")
          }
        }
        return {
          scenario: read(".journey-step-scenario-link"),
          step: read("h3#journey-step-1"),
          innerWidth: window.innerWidth,
          documentScrollWidth: document.documentElement.scrollWidth
        }
      }
      """)

    for key <- ["scenario", "step"] do
      entry = detail[key]

      assert entry, "the long-name Journey detail has no #{key} element"
      assert String.length(entry["text"]) > 40, "#{key} name is too short to prove wrapping"

      assert entry["scrollWidth"] <= entry["clientWidth"] + 1,
             "#{key} truncates: #{inspect(entry)}"

      assert entry["whiteSpace"] != "nowrap", "#{key} forbids wrapping: #{inspect(entry)}"

      assert entry["textOverflow"] != "ellipsis",
             "#{key} truncates with an ellipsis: #{inspect(entry)}"
    end

    assert detail["step"]["text"] =~ "deliberately long enough to wrap"
    assert detail["step"]["tabindex"] == "-1"

    assert detail["documentScrollWidth"] <= detail["innerWidth"],
           "long step names widened the page: #{inspect(detail)}"
  end

  defp viewport_metrics do
    """
    () => {
      const sidebar = document.querySelector(".catalog-sidebar")
      const style = getComputedStyle(sidebar)
      return {
        documentScrollWidth: document.documentElement.scrollWidth,
        innerWidth: window.innerWidth,
        sidebarScrollHeight: sidebar.scrollHeight,
        sidebarClientHeight: sidebar.clientHeight,
        sidebarOverflowY: style.overflowY,
        sidebarPosition: style.position
      }
    }
    """
  end

  defp js(conn, expression) do
    {:ok, value} =
      PlaywrightEx.Frame.evaluate(
        conn.frame_id,
        expression: expression,
        is_function: true,
        timeout: 10_000
      )

    value
  end
end
