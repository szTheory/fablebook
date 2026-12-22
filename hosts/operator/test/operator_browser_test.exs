defmodule OperatorHost.OperatorBrowserTest do
  @moduledoc """
  Phase 29: the operator-host browser leg. A fresh full page load proves the
  catalog chrome, the Foundations view and the operator board geometry with
  computed values, fonts ready and zero console or page errors.
  """
  use PhoenixTest.Playwright.Case, async: false

  import PhoenixTest

  @moduletag browser: :chromium

  @book_path "/admin/dev/fablebook/book/operator"
  @foundations "#{@book_path}?view=foundations"
  @board "#{@book_path}/journey/dispatch_board?scenario=dispatch_board"

  @css_hash Fablebook.Assets.current_hash(:css)

  setup do
    Agent.update(OperatorHost.E2e.Errors, fn _ -> [] end)
    :ok
  end

  test "the chrome and shipped stylesheet are applied on a fresh full page load", %{conn: conn} do
    conn = visit(conn, @foundations)
    assert_has(conn, "h1", text: "Foundations")

    data =
      js(conn, """
      () => {
        const read = (selector) => {
          const el = document.querySelector(selector)
          if (!el) return null
          const style = getComputedStyle(el)
          return {
            position: style.position,
            backgroundColor: style.backgroundColor,
            borderRightWidth: style.borderRightWidth,
            borderRightColor: style.borderRightColor,
            paddingTop: style.paddingTop,
            paddingLeft: style.paddingLeft,
            paddingBottom: style.paddingBottom
          }
        }
        const sheets = Array.from(document.styleSheets).map((sheet) => {
          let rules = -1
          try { rules = sheet.cssRules.length } catch (error) { rules = -1 }
          return { href: sheet.href, rules }
        })
        return { sidebar: read(".catalog-sidebar"), main: read(".catalog-main"), sheets }
      }
      """)

    assert data["sidebar"]["position"] == "sticky"
    assert data["sidebar"]["backgroundColor"] == "rgb(255, 255, 255)"
    assert data["sidebar"]["borderRightWidth"] == "1px"
    assert data["sidebar"]["borderRightColor"] == "rgb(217, 214, 206)"

    assert data["main"]["paddingTop"] == "32px"
    assert data["main"]["paddingLeft"] == "32px"
    assert data["main"]["paddingBottom"] == "48px"
    assert data["main"]["backgroundColor"] == "rgb(255, 255, 255)"

    assert Enum.any?(data["sheets"], fn sheet ->
             String.ends_with?(sheet["href"] || "", "/assets/css-#{@css_hash}") and
               sheet["rules"] > 0
           end)

    assert_no_errors()
  end

  test "Foundations renders every canon section with its counts and statuses", %{conn: conn} do
    conn = visit(conn, @foundations)
    assert_has(conn, "h1", text: "Foundations")

    data =
      js(conn, """
      () => {
        const text = (el) => (el ? el.textContent.trim().replace(/\\s+/g, " ") : null)
        const headings = Array.from(document.querySelectorAll(".foundations-section h2")).map(text)
        const status = (id) => {
          const badge = document.querySelector("#" + id + " .foundations-status")
          return badge ? badge.getAttribute("data-status") : null
        }
        const shipmentRow = Array.from(document.querySelectorAll(".foundations-glossary-row"))
          .find((row) => text(row.querySelector("td")) === "Shipment")
        return {
          headings: headings,
          swatches: document.querySelectorAll(".foundations-swatch").length,
          specimens: document.querySelectorAll(".foundations-type-specimen").length,
          roleRows: document.querySelectorAll(".foundations-role-row").length,
          glossaryRows: document.querySelectorAll(".foundations-glossary-row").length,
          personas: document.querySelectorAll('[data-kind="persona"]').length,
          jobs: document.querySelectorAll('[data-kind="job"]').length,
          contrastRows: document.querySelectorAll(".foundations-contrast-row").length,
          differenceRows: document.querySelectorAll(".foundations-difference-row").length,
          proposalNote: !!document.querySelector(".foundations-proposal-note"),
          personaStatus: status("canon-persona-dispatcher"),
          jobStatus: status("canon-job-dispatcher"),
          shipmentAvoid: shipmentRow ? text(shipmentRow.querySelectorAll("td")[2]) : null,
          provenance: text(document.querySelector(".foundations-provenance"))
        }
      }
      """)

    assert data["headings"] == [
             "Tokens",
             "Glossary",
             "Personas",
             "Jobs",
             "Contrast pairs",
             "Provenance",
             "Known source differences"
           ]

    assert data["swatches"] == 34
    assert data["specimens"] == 6
    assert data["roleRows"] == 7
    assert data["glossaryRows"] == 12
    assert data["personas"] == 2
    assert data["jobs"] == 2
    assert data["contrastRows"] == 8
    assert data["differenceRows"] == 24
    assert data["proposalNote"] == true
    assert data["personaStatus"] == "proposal"
    assert data["jobStatus"] == "proposal"
    assert data["shipmentAvoid"] == "order, package, load"
    assert data["provenance"] =~ "6189eb2f013496644ece948f287d69a6695c1156"

    assert_no_errors()
  end

  @tag browser_context_opts: [viewport: %{width: 1280, height: 720}]
  test "Foundations has no page overflow at 1280 by 720", %{conn: conn} do
    conn = visit(conn, @foundations)
    assert_has(conn, "h1", text: "Foundations")

    assert js(
             conn,
             "() => document.documentElement.scrollWidth <= document.documentElement.clientWidth"
           ) == true

    assert_no_errors()
  end

  @tag browser_context_opts: [viewport: %{width: 320, height: 800}]
  test "Foundations has no page overflow at 320 by 800", %{conn: conn} do
    conn = visit(conn, @foundations)
    assert_has(conn, "h1", text: "Foundations")

    assert js(
             conn,
             "() => document.documentElement.scrollWidth <= document.documentElement.clientWidth"
           ) == true

    assert_no_errors()
  end

  @tag browser_context_opts: [viewport: %{width: 768, height: 1024}]
  test "Foundations has no page overflow at 768 by 1024 and every table wrapper scrolls", %{conn: conn} do
    conn = visit(conn, @foundations)
    assert_has(conn, "h1", text: "Foundations")

    assert js(
             conn,
             "() => document.documentElement.scrollWidth <= document.documentElement.clientWidth"
           ) == true

    assert js(
             conn,
             """
             () => Array.from(document.querySelectorAll(".foundations-table-scroll"))
               .filter((el) => el.querySelector("table"))
               .every((el) => el.scrollWidth > el.clientWidth)
             """
           ) == true

    assert_no_errors()
  end

  test "fonts are ready and the canon families load inside the canvas", %{conn: conn} do
    conn = visit(conn, @board)
    wait_for_canvas(conn, ".lx-board")

    assert js(conn, "() => document.fonts.ready.then(() => document.fonts.status)") == "loaded"

    data =
      js(conn, """
      () => {
        const frame = document.querySelector("iframe#book-canvas")
        const doc = frame && frame.contentDocument
        if (!doc) return null
        return doc.fonts.ready.then(() => ({
          status: doc.fonts.status,
          archivo: doc.fonts.check('13px Archivo'),
          mono: doc.fonts.check('13px "Red Hat Mono"')
        }))
      }
      """)

    assert data == %{"status" => "loaded", "archivo" => true, "mono" => true}
    assert_no_errors()
  end

  test "the operator board keeps its geometry inside the canvas iframe", %{conn: conn} do
    conn = visit(conn, @board)
    wait_for_canvas(conn, ".lx-board")

    data =
      js(conn, """
      () => {
        const frame = document.querySelector("iframe#book-canvas")
        const doc = frame && frame.contentDocument
        if (!doc) return null
        const win = frame.contentWindow
        const style = (selector) => {
          const el = doc.querySelector(selector)
          if (!el) return null
          const computed = win.getComputedStyle(el)
          return { height: computed.height, width: computed.width, fontSize: computed.fontSize }
        }
        const board = doc.querySelector(".lx-board")
        return {
          topbar: style(".lx-topbar"),
          rail: style(".lx-rail"),
          row: style(".lx-row[aria-selected]"),
          boardOverflow: board.scrollWidth <= board.clientWidth,
          documentOverflow: doc.documentElement.scrollWidth <= doc.documentElement.clientWidth
        }
      }
      """)

    assert data["topbar"]["height"] == "44px"
    assert data["rail"]["width"] == "156px"
    assert data["row"]["height"] == "32px"
    assert data["row"]["fontSize"] == "13px"
    assert data["boardOverflow"] == true
    assert data["documentOverflow"] == true

    assert_no_errors()
  end

  defp assert_no_errors do
    assert Agent.get(OperatorHost.E2e.Errors, & &1) == []
  end

  defp wait_for_canvas(conn, selector) do
    wait_for_function(
      conn,
      """
      () => {
        const frame = document.querySelector("iframe#book-canvas")
        return !!(frame && frame.contentDocument && frame.contentDocument.querySelector("#{selector}"))
      }
      """,
      "the canvas iframe never loaded #{selector}"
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

  defp js(conn, expression, opts \\ []) do
    {:ok, value} =
      PlaywrightEx.Frame.evaluate(
        conn.frame_id,
        Keyword.merge([expression: expression, is_function: true, timeout: 10_000], opts)
      )

    value
  end
end
