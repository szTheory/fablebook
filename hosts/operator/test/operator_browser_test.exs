defmodule OperatorHost.OperatorBrowserTest do
  @moduledoc """
  The operator-host browser leg. A fresh full page load proves the catalog
  chrome, the Foundations view, the Journeys listing and detail, the operator
  board and driver geometry, fonts ready and zero console or page errors.
  """
  use PhoenixTest.Playwright.Case, async: false

  import PhoenixTest

  @moduletag browser: :chromium

  @book_path "/admin/dev/fablebook/book/operator"
  @overview "#{@book_path}?view=overview"
  @foundations "#{@book_path}?view=foundations"
  @journeys "#{@book_path}?view=journeys"
  @journey_detail "#{@book_path}/journeys/dispatcher-recovery"
  @board "#{@book_path}/journey/dispatch_board?scenario=dispatch_board"
  @driver_next "#{@book_path}/journey/driver_app?scenario=driver_next_stop"
  @driver_failed "#{@book_path}/journey/driver_app?scenario=driver_failed_stop"

  @css_hash Fablebook.Assets.current_hash(:css)

  @plate_roots Enum.with_index(
                 ~w(.lx-board .lx-driver-screen .lx-board .lx-board .lx-driver-screen),
                 1
               )

  setup do
    Agent.update(OperatorHost.E2e.Errors, fn _ -> [] end)
    :ok
  end

  test "the chrome and shipped stylesheet are applied on a fresh full page load", %{conn: conn} do
    conn = visit(conn, @overview)
    assert_has(conn, "h1", text: "Logistify")

    data =
      js(conn, """
      () => {
        const read = (selector) => {
          const el = document.querySelector(selector)
          if (!el) return null
          const style = getComputedStyle(el)
          return {
            font: style.fontFamily,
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
    assert data["sidebar"]["font"] =~ "Archivo"
    assert data["sidebar"]["backgroundColor"] == "rgb(244, 246, 248)"
    assert data["sidebar"]["borderRightWidth"] == "1px"
    assert data["sidebar"]["borderRightColor"] == "rgb(201, 209, 218)"

    assert data["main"]["paddingTop"] == "32px"
    assert data["main"]["paddingLeft"] == "32px"
    assert data["main"]["paddingBottom"] == "48px"
    assert data["main"]["backgroundColor"] == "rgb(255, 255, 255)"

    assert Enum.any?(data["sheets"], &String.ends_with?(&1["href"] || "", "/assets/logistify-catalog.css"))

    assert Enum.any?(data["sheets"], fn sheet ->
             String.ends_with?(sheet["href"] || "", "/assets/css-#{@css_hash}") and
               sheet["rules"] > 0
           end)

    assert_no_errors()
  end

  test "the board fills the Canvas with no clipped screen and no outer frame", %{conn: conn} do
    conn = visit(conn, @board)
    conn = wait_for_canvas(conn, ".lx-board")

    data =
      js(conn, """
      () => {
        const frame = document.querySelector("iframe#book-canvas")
        const doc = frame.contentDocument
        const board = doc.querySelector(".lx-board")
        const style = doc.defaultView.getComputedStyle(board)
        return {
          catalogStyles: doc.querySelectorAll("link[href$='logistify-catalog.css']").length,
          boardHeight: board.getBoundingClientRect().height,
          frameHeight: frame.getBoundingClientRect().height,
          overflow: doc.documentElement.scrollHeight - doc.documentElement.clientHeight,
          borderWidth: style.borderTopWidth,
          radius: style.borderTopLeftRadius
        }
      }
      """)

    assert data["catalogStyles"] == 0
    assert data["boardHeight"] >= data["frameHeight"] - 1
    assert data["overflow"] <= 0
    assert data["borderWidth"] == "0px"
    assert data["radius"] == "0px"

    assert_no_errors()
  end

  test "the appearance picker repaints the demo app inside the Canvas", %{conn: conn} do
    conn = visit(conn, @board)
    conn = wait_for_canvas(conn, ".lx-board")

    read = fn conn ->
      js(conn, """
      () => {
        const frame = document.querySelector("iframe#book-canvas")
        const doc = frame && frame.contentDocument
        const board = doc && doc.querySelector(".lx-board")
        return {
          chrome: document.documentElement.getAttribute("data-fablebook-theme"),
          canvas: doc && doc.documentElement.getAttribute("data-fablebook-theme"),
          board: board ? getComputedStyle(board).backgroundColor : null
        }
      }
      """)
    end

    light = read.(conn)
    assert light["chrome"] == "light"
    assert light["canvas"] == "light"
    assert light["board"] == "rgb(244, 246, 248)"

    choose_dark(conn)

    wait_for_function(
      conn,
      """
      () => {
        const frame = document.querySelector("iframe#book-canvas")
        const doc = frame && frame.contentDocument
        return !!doc && doc.documentElement.getAttribute("data-fablebook-theme") === "dark"
      }
      """,
      "the Canvas never took the dark theme"
    )

    dark = read.(conn)
    assert dark["chrome"] == "dark"
    assert dark["canvas"] == "dark"
    assert dark["board"] == "rgb(14, 18, 23)"

    assert_no_errors()
  end

  test "Design system presents color, type, spacing and contrast without source bookkeeping", %{conn: conn} do
    conn = visit(conn, @foundations)
    assert_has(conn, "h1", text: "Design system")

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
          .find((row) => text(row.querySelector(".foundations-glossary-word")) === "Shipment")
        return {
          headings: headings,
          colorTokens: new Set(Array.from(document.querySelectorAll("[data-token]"))
            .map((el) => el.dataset.token)).size,
          specimens: document.querySelectorAll(".foundations-type-specimen").length,
          barWidths: Array.from(document.querySelectorAll(".foundations-space-bar rect"))
            .map((el) => el.getBoundingClientRect().width),
          cornerRadii: Array.from(document.querySelectorAll(".foundations-corner rect"))
            .map((el) => getComputedStyle(el).rx),
          glossaryRows: document.querySelectorAll(".foundations-glossary-row").length,
          personas: document.querySelectorAll('[data-kind="persona"]').length,
          jobs: document.querySelectorAll('[data-kind="job"]').length,
          contrastRows: document.querySelectorAll(".foundations-contrast-row").length,
          contrastMarks: Array.from(document.querySelectorAll(".foundations-contrast-mark"))
            .map(text),
          differenceRows: document.querySelectorAll(".foundations-difference-row").length,
          proposalNote: !!document.querySelector(".foundations-proposal-note"),
          personaStatus: status("canon-persona-dispatcher"),
          jobStatus: status("canon-job-dispatcher"),
          provenance: text(document.querySelector(".foundations-provenance"))
        }
      }
      """)

    assert data["headings"] == [
             "Palette",
             "Typography",
             "Spacing, corners and motion",
             "Look book",
             "Contrast"
           ]

    assert data["colorTokens"] == 34
    assert data["specimens"] == 6
    assert data["barWidths"] == [4, 8, 12, 16]
    assert data["cornerRadii"] == ["4px", "6px", "8px"]
    assert data["glossaryRows"] == 0
    assert data["personas"] == 0
    assert data["jobs"] == 0
    assert data["contrastRows"] == 8
    assert data["contrastMarks"] == List.duplicate("Pass", 16)
    assert data["differenceRows"] == 0
    assert data["proposalNote"] == false
    assert data["personaStatus"] == nil
    assert data["jobStatus"] == nil
    assert data["provenance"] == nil

    assert_no_errors()
  end

  test "the motion demo plays when motion is allowed", %{conn: conn} do
    conn = visit(conn, @foundations)
    assert_has(conn, "h1", text: "Design system")

    assert motion(conn) == %{
             "reduced" => false,
             "animation" => "foundations-appear",
             "live" => true,
             "still" => false
           }

    assert_no_errors()
  end

  @tag browser_context_opts: [reduced_motion: "reduce"]
  test "the motion demo rests under reduced motion", %{conn: conn} do
    conn = visit(conn, @foundations)
    assert_has(conn, "h1", text: "Design system")

    assert motion(conn) == %{
             "reduced" => true,
             "animation" => "none",
             "live" => false,
             "still" => true
           }

    assert_no_errors()
  end

  test "the look book loads five real Scenarios and repaints them with Appearance", %{conn: conn} do
    conn = visit(conn, @foundations)

    for {root, index} <- @plate_roots do
      wait_for_frame(conn, plate_frame(index), root)
    end

    assert plate_themes(conn) == List.duplicate("light", 5)

    choose_dark(conn)

    wait_for_function(
      conn,
      """
      () => Array.from(document.querySelectorAll(".foundations-plate-frame"))
        .every((frame) => frame.contentDocument.documentElement.dataset.fablebookTheme === "dark")
      """,
      "a look book plate never took the dark theme"
    )

    assert plate_themes(conn) == List.duplicate("dark", 5)
    assert_no_errors()
  end

  @tag browser_context_opts: [viewport: %{width: 1280, height: 720}]
  test "no look book plate cuts its screen off at 1280 by 720", %{conn: conn} do
    conn = visit(conn, @foundations)
    load_plates(conn)

    assert clipped_plates(conn) == []
    assert_no_errors()
  end

  test "keyboard focus inside a look book plate scrolls it into view", %{conn: conn} do
    conn = visit(conn, @foundations)
    wait_for_frame(conn, plate_frame(1), ".phx-connected #canvas-screen")
    js(conn, "() => window.scrollTo(0, 0)")

    assert js(conn, """
           () => document.querySelector("#{plate_frame(1)}").getBoundingClientRect().top >
             window.innerHeight
           """),
           "the first plate must start below the viewport for this proof"

    press(conn, ".foundations-tokens summary", "Tab")

    wait_for_function(
      conn,
      """
      () => {
        const frame = document.activeElement
        if (frame.tagName !== "IFRAME") return false
        const control = frame.contentDocument.activeElement
        if (control.tagName !== "BUTTON") return false
        const top = frame.getBoundingClientRect().top + control.getBoundingClientRect().top
        return top >= 0 && top < window.innerHeight
      }
      """,
      "the focused control inside the first plate stayed off screen"
    )

    assert_no_errors()
  end

  @tag browser_context_opts: [viewport: %{width: 844, height: 320}]
  test "keyboard focus reaches a control low in a plate taller than the viewport", %{conn: conn} do
    conn = visit(conn, @foundations)
    wait_for_frame(conn, plate_frame(1), ".phx-connected #canvas-screen")
    add_low_control(conn, "button")
    js(conn, "() => window.scrollTo(0, 0)")

    press(conn, "#{inside_plate(1)} button >> nth=-2", "Tab")
    assert_focused_control_visible(conn, 1)

    press(conn, "#{inside_plate(1)} #low-control", "Shift+Tab")
    assert_focused_control_visible(conn, 1)
    assert_no_errors()
  end

  test "a click in a partly visible plate does not move the page", %{conn: conn} do
    conn = visit(conn, @foundations)
    wait_for_frame(conn, plate_frame(1), ".phx-connected #canvas-screen")
    add_low_control(conn, "input")

    point =
      js(conn, """
      () => {
        const frame = document.querySelector("#{plate_frame(1)}")
        const control = frame.contentDocument.getElementById("low-control")
        const box = control.getBoundingClientRect()
        const top = () => frame.getBoundingClientRect().top + frame.clientTop + box.top
        window.scrollBy(0, top() - window.innerHeight + 12)
        return {
          x: frame.getBoundingClientRect().left + frame.clientLeft + box.left + 8,
          y: window.innerHeight - 6,
          scrollY: window.scrollY
        }
      }
      """)

    click_at(conn, point["x"], point["y"])

    wait_for_function(
      conn,
      """
      () => document.querySelector("#{plate_frame(1)}")
        .contentDocument.activeElement.id === "low-control"
      """,
      "the click never focused the low control"
    )

    assert js(conn, "() => new Promise((done) => setTimeout(() => done(window.scrollY), 100))") ==
             point["scrollY"]

    assert_no_errors()
  end

  test "a plate with no control shows a focus ring as its own tab stop", %{conn: conn} do
    conn = visit(conn, @foundations)
    connect_plates(conn)
    js(conn, "() => window.scrollTo(0, 0)")

    press(conn, "#{inside_plate(1)} button >> nth=-1", "Tab")
    assert_frame_ringed(conn, 2)

    for index <- 3..5 do
      press(conn, "#{inside_plate(index - 1)} body", "Tab")
      assert_frame_ringed(conn, index)
    end

    # Each press starts in the plate that has focus, so it moves one stop back.
    for index <- 4..2//-1 do
      press(conn, "#{inside_plate(index + 1)} body", "Shift+Tab")
      assert_frame_ringed(conn, index)
    end

    press(conn, "#{inside_plate(2)} body", "Shift+Tab")

    wait_for_function(
      conn,
      """
      () => document.activeElement === document.querySelector("#{plate_frame(1)}") &&
        document.activeElement.contentDocument.activeElement.tagName === "BUTTON" &&
        Array.from(document.querySelectorAll(".foundations-plate-frame"))
          .every((frame) => getComputedStyle(frame).outlineStyle === "none")
      """,
      "a focus ring stayed on a frame after a control took focus"
    )

    assert_no_errors()
  end

  test "a click on a plate with no control draws no focus ring", %{conn: conn} do
    conn = visit(conn, @foundations)
    connect_plates(conn)

    point =
      js(conn, """
      () => {
        const frame = document.querySelector("#{plate_frame(2)}")
        frame.scrollIntoView({block: "center"})
        const box = frame.getBoundingClientRect()
        return {x: box.left + box.width / 2, y: box.top + 40}
      }
      """)

    click_at(conn, point["x"], point["y"])

    wait_for_function(
      conn,
      """
      () => document.activeElement === document.querySelector("#{plate_frame(2)}")
      """,
      "the click never focused the plate"
    )

    assert js(conn, """
           () => new Promise((done) => setTimeout(() => done(
             getComputedStyle(document.querySelector("#{plate_frame(2)}")).outlineStyle), 100))
           """) == "none"

    assert_no_errors()
  end

  test "the Book view Canvas draws its ring inside the shell that would clip it", %{conn: conn} do
    conn = visit(conn, "#{@book_path}/screen/dispatch_board?scenario=board_empty")
    wait_for_canvas(conn, ".phx-connected #canvas-screen")

    js(conn, """
    () => {
      const frame = document.querySelector("#book-canvas")
      Array.from(document.querySelectorAll("a[href], button:not([disabled]), input, select"))
        .filter((el) => el.tabIndex >= 0 && el.getClientRects().length &&
          el.compareDocumentPosition(frame) & Node.DOCUMENT_POSITION_FOLLOWING)
        .at(-1).id ||= "before-canvas"
    }
    """)

    press(conn, "#before-canvas", "Tab")

    wait_for_function(
      conn,
      """
      () => {
        const style = getComputedStyle(document.querySelector("#book-canvas"))
        return document.activeElement.id === "book-canvas" && style.outlineStyle === "solid" &&
          style.outlineWidth === "2px" && style.outlineOffset === "-2px"
      }
      """,
      "the Book view Canvas showed no focus ring"
    )

    assert_no_errors()
  end

  @tag browser_context_opts: [viewport: %{width: 320, height: 480}]
  test "a plate loaded after Appearance turns dark takes it on load", %{conn: conn} do
    conn = visit(conn, @foundations)
    assert_has(conn, "h1", text: "Design system")

    assert js(conn, """
           () => Array.from(document.querySelectorAll(".foundations-plate-frame")).slice(-2)
             .every((frame) => !frame.contentDocument.querySelector(".lx-board, .lx-driver-screen"))
           """),
           "the last two plates loaded before they were near the viewport"

    assert_has(conn, "#catalog-navigation-toggle")
    js(conn, ~s|() => document.getElementById("catalog-navigation-toggle").click()|)
    choose_dark(conn)

    for {root, index} <- @plate_roots do
      wait_for_frame(conn, plate_frame(index), root)

      wait_for_function(
        conn,
        """
        () => document.querySelector("#{plate_frame(index)}")
          .contentDocument.documentElement.dataset.fablebookTheme === "dark"
        """,
        "plate #{index} did not take the dark theme on load"
      )
    end

    assert_no_errors()
  end

  test "arrow keys step through the Story's Scenarios", %{conn: conn} do
    conn = visit(conn, "#{@book_path}/screen/driver_app?scenario=driver_next_stop")
    assert_has(conn, ".phx-connected button[data-scenario-step=previous][disabled]")

    assert js(conn, """
           () => document.body.dispatchEvent(new KeyboardEvent("keydown",
             { key: "ArrowRight", shiftKey: true, bubbles: true, cancelable: true }))
           """),
           "the stepping handler claimed a Shift+ArrowRight"

    press(conn, "body", "ArrowRight")

    wait_for_function(
      conn,
      ~s|() => location.search.includes("scenario=driver_completed")|,
      "ArrowRight did not move to the second Scenario"
    )

    assert_has(conn, "a[data-scenario-step=previous]")
    press(conn, "body", "ArrowLeft")

    wait_for_function(
      conn,
      ~s|() => location.search.includes("scenario=driver_next_stop")|,
      "ArrowLeft did not return to the first Scenario"
    )

    assert_no_errors()
  end

  @tag browser_context_opts: [viewport: %{width: 390, height: 844}]
  test "driver state descriptions stay inside the scrolling strip", %{conn: conn} do
    conn = visit(conn, "#{@book_path}/screen/driver_app?scenario=driver_next_stop")
    assert_has(conn, ".screen-states ul")

    assert js(conn, """
           () => {
             const strip = document.querySelector(".screen-states ul")
             const page = document.documentElement
             return strip.scrollWidth > strip.clientWidth && page.scrollWidth <= page.clientWidth
           }
           """) == true

    assert_no_errors()
  end

  @tag browser_context_opts: [viewport: %{width: 1280, height: 720}]
  test "Foundations has no page overflow at 1280 by 720", %{conn: conn} do
    conn = visit(conn, @foundations)
    assert_has(conn, ".phx-connected .foundations")
    load_plates(conn)

    assert bindings_and_inline_styles(conn) == []

    assert js(
             conn,
             "() => document.documentElement.scrollWidth <= document.documentElement.clientWidth"
           ) == true

    assert gamut(conn) == %{"bands" => 2, "fullWidth" => true, "names" => 10}
    assert gamut_faults(conn) == []

    assert_no_errors()
  end

  @tag browser_context_opts: [viewport: %{width: 320, height: 800}]
  test "Foundations has no page overflow at 320 by 800", %{conn: conn} do
    conn = visit(conn, @foundations)
    assert_has(conn, "h1", text: "Design system")
    load_plates(conn)

    assert js(
             conn,
             "() => document.documentElement.scrollWidth <= document.documentElement.clientWidth"
           ) == true

    assert gamut(conn) == %{"bands" => 2, "fullWidth" => true, "names" => 10}
    assert gamut_faults(conn) == []

    assert js(conn, """
           () => new Set(Array.from(document.querySelectorAll(".foundations-space-bar"))
             .map((el) => el.getBoundingClientRect().top)).size
           """) == 1

    assert_no_errors()
  end

  @tag browser_context_opts: [viewport: %{width: 768, height: 1024}]
  test "Foundations has no page overflow at 768 by 1024 and every table wrapper scrolls", %{
    conn: conn
  } do
    conn = visit(conn, @foundations)
    assert_has(conn, "h1", text: "Design system")
    load_plates(conn)
    assert gamut_faults(conn) == []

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

  test "the Journeys listing renders the canon Journey card", %{conn: conn} do
    conn = visit(conn, @journeys)
    assert_has(conn, "h1", text: "Journeys")

    data =
      js(conn, """
      () => {
        const text = (el) => (el ? el.textContent.trim().replace(/\\s+/g, " ") : null)
        const cards = Array.from(document.querySelectorAll(".journey-entry-card"))
        const card = cards.find(
          (entry) => text(entry.querySelector(".journey-entry-title")) === "Dispatcher recovery"
        )
        return {
          count: cards.length,
          title: card ? text(card.querySelector(".journey-entry-title")) : null,
          steps: card ? card.querySelectorAll(".journey-step-index a").length : 0,
          href: card ? card.querySelector(".journey-entry-title a").getAttribute("href") : null
        }
      }
      """)

    assert data["count"] == 1
    assert data["title"] == "Dispatcher recovery"
    assert data["steps"] == 5
    assert data["href"] == @journey_detail
    js(conn, ~s|() => document.querySelector('.journey-step-index a[href$="#journey-step-3"]').click()|)
    assert_has(conn, "h1", text: "Dispatcher recovery")
    assert_step_in_view(conn, 3)

    assert_no_errors()
  end

  test "the Journey detail renders five steps with their scenarios", %{
    conn: conn
  } do
    conn = visit(conn, @journey_detail)
    assert_has(conn, "h1", text: "Dispatcher recovery")

    data =
      js(conn, """
      () => {
        const text = (el) => (el ? el.textContent.trim().replace(/\\s+/g, " ") : null)
        const steps = Array.from(document.querySelectorAll(".journey-step"))
        const heading = (step) => step.querySelector("h3")
        return {
          h1: text(document.querySelector("h1")),
          stepCount: steps.length,
          headingIds: steps.map((step) => (heading(step) ? heading(step).id : null)),
          tabindexes: steps.map((step) =>
            heading(step) ? heading(step).getAttribute("tabindex") : null
          ),
          gaps: document.querySelectorAll(".journey-step-gap").length,
          descriptions: document.querySelectorAll(".journey-step-description").length,
          srcs: Array.from(document.querySelectorAll(".journey-step-frame")).map((frame) =>
            frame.getAttribute("src")
          )
        }
      }
      """)

    assert data["h1"] == "Dispatcher recovery"
    assert data["stepCount"] == 5
    assert data["headingIds"] == Enum.map(1..5, &"journey-step-#{&1}")
    assert data["tabindexes"] == List.duplicate("-1", 5)
    assert data["gaps"] == 0
    assert data["descriptions"] == 5

    assert length(data["srcs"]) == 5
    assert Enum.at(data["srcs"], 0) =~ "driver_next_stop"
    assert Enum.at(data["srcs"], 1) =~ "driver_failed_stop"
    assert Enum.at(data["srcs"], 2) =~ "board_failed_shipment"
    assert Enum.at(data["srcs"], 3) =~ "board_bulk_selected"
    assert Enum.at(data["srcs"], 4) =~ "board_bulk_done"

    assert_no_errors()
  end

  test "the sidebar tracks the selected Journey step through fragment navigation", %{conn: conn} do
    conn = visit(conn, @journey_detail <> "#journey-step-1")
    current = ~s(.journey-step-index a[aria-current="step"])
    assert_has(conn, current <> ~s([href$="#journey-step-1"]))

    js(
      conn,
      ~s|() => document.querySelector('.journey-step-index a[href$="#journey-step-2"]').click()|
    )

    assert_has(conn, current <> ~s([href$="#journey-step-2"]))
    assert_step_in_view(conn, 2)

    assert js(conn, "() => document.querySelectorAll('.journey-step-index a[aria-current]').length") ==
             1

    js(conn, "() => history.back()")
    assert_has(conn, current <> ~s([href$="#journey-step-1"]))
    assert_step_in_view(conn, 1)
    assert_no_errors()
  end

  test "all five Journey screens appear in order and load as you scroll", %{conn: conn} do
    conn = visit(conn, @journey_detail)

    for index <- 1..5 do
      wait_for_journey_step(conn, index)
      expected_border = if index <= 2, do: "0px", else: "1px"

      assert js(conn, """
             () => getComputedStyle(document.querySelector(".journey-step:nth-child(#{index}) iframe")).borderWidth
             """) == expected_border
    end

    wait_for_function(
      conn,
      """
      () => {
        const expected = ["Report a problem", "Nobody was there", "Reassign", "Reassign", null]
        return Array.from(document.querySelectorAll(".journey-step-frame")).every((frame, index) => {
          const marked = frame.contentDocument.querySelectorAll("[data-fablebook-journey-action]")
          if (!expected[index]) return marked.length === 0
          return marked.length === 1 && marked[0].textContent.trim() === expected[index]
        })
      }
      """,
      "each Journey Canvas should highlight only the declared action"
    )

    assert_no_errors()
  end

  test "the driver next stop screen keeps its geometry inside the canvas iframe", %{conn: conn} do
    conn = visit(conn, @driver_next)
    wait_for_canvas(conn, ".lx-driver-screen")
    assert js(conn, """
           () => document.querySelector("iframe#book-canvas").contentDocument
             .querySelector("[data-fablebook-journey-action]") === null
           """)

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
          return { width: computed.width, height: computed.height, fontSize: computed.fontSize }
        }
        return {
          screen: style(".lx-driver-screen"),
          primary: style(".lx-driver-primary"),
          title: style(".lx-driver-title"),
          instruction: style(".lx-driver-instruction")
        }
      }
      """)

    screen_width = data["screen"]["width"] |> Float.parse() |> elem(0)

    assert screen_width <= 440
    assert data["primary"]["height"] == "56px"
    assert data["primary"]["fontSize"] == "17px"
    assert data["title"]["fontSize"] == "24px"
    assert data["instruction"]["fontSize"] == "20px"

    assert_no_errors()
  end

  test "the driver failed reason screen keeps its geometry inside the canvas iframe", %{
    conn: conn
  } do
    conn = visit(conn, @driver_failed)
    wait_for_canvas(conn, ".lx-driver-screen")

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
          return { width: computed.width, fontSize: computed.fontSize }
        }
        return { screen: style(".lx-driver-screen"), title: style(".lx-driver-title") }
      }
      """)

    failed_screen_width = data["screen"]["width"] |> Float.parse() |> elem(0)

    assert failed_screen_width <= 440
    assert data["title"]["fontSize"] == "24px"

    assert_no_errors()
  end

  @tag browser_context_opts: [viewport: %{width: 320, height: 800}]
  test "the Journey detail keeps its headings and step descriptions inside the page at 320 by 800", %{
    conn: conn
  } do
    conn = visit(conn, @journey_detail)
    assert_has(conn, "h1", text: "Dispatcher recovery")

    data =
      js(conn, """
      () => {
        const fits = (el) =>
          getComputedStyle(el).overflowWrap === "anywhere" && el.scrollWidth <= el.clientWidth + 1
        const headings = Array.from(document.querySelectorAll(".journey-step-list h3"))
        const descriptions = Array.from(document.querySelectorAll(".journey-step-description"))
        return {
          pageOverflow: document.documentElement.scrollWidth <= document.documentElement.clientWidth,
          headings: headings.length,
          headingsFit: headings.every(fits),
          descriptions: descriptions.length,
          descriptionsFit: descriptions.every(fits)
        }
      }
      """)

    assert data["pageOverflow"] == true
    assert data["headings"] == 5
    assert data["headingsFit"] == true
    assert data["descriptions"] == 5
    assert data["descriptionsFit"] == true

    assert_no_errors()
  end

  test "fonts are ready in the parent and every Journey frame", %{conn: conn} do
    conn = visit(conn, @journey_detail)

    parent =
      js(conn, """
      () => document.fonts.ready.then(() => ({
        status: document.fonts.status,
        archivo: document.fonts.check('13px Archivo')
      }))
      """)

    assert parent == %{"status" => "loaded", "archivo" => true}

    for index <- 1..5 do
      wait_for_journey_step(conn, index)

      fonts =
        js(conn, """
        () => {
          const doc = document.querySelector(".journey-step:nth-child(#{index}) iframe").contentDocument
          return doc.fonts.ready.then(() => ({
            status: doc.fonts.status,
            archivo: doc.fonts.check('13px Archivo'),
            mono: doc.fonts.check('13px "Red Hat Mono"')
          }))
        }
        """)

      assert fonts["status"] == "loaded"
      assert fonts["archivo"]
      if index > 2, do: assert(fonts["mono"])
    end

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

  defp gamut(conn) do
    js(conn, """
    () => {
      const bands = Array.from(document.querySelectorAll(".foundations-gamut-band"))
      return {
        bands: bands.length,
        fullWidth: bands.every((band) => Math.abs(
          band.getBoundingClientRect().width - band.parentElement.getBoundingClientRect().width) < 1),
        names: Array.from(document.querySelectorAll(".foundations-gamut .foundations-gamut-name"))
          .filter((name) => name.getBoundingClientRect().width > 0).length
      }
    }
    """)
  end

  # Every annotation stays in its Scheme block, an inside one in its own segment, and none
  # touches another or a leader line that is not its own.
  defp gamut_faults(conn) do
    js(conn, """
    () => Array.from(document.querySelectorAll(".foundations-gamut")).flatMap((gamut) => {
      const box = (el) => el.getBoundingClientRect()
      const meet = (a, b) => a.left < b.right - 0.5 && b.left < a.right - 0.5 &&
        a.top < b.bottom - 0.5 && b.top < a.bottom - 0.5
      const within = (a, b) => a.left >= b.left - 0.5 && a.right <= b.right + 0.5
      const texts = Array.from(gamut.querySelectorAll("svg text"))
      const segments = Array.from(gamut.querySelectorAll("rect[data-token]"))
      const leaders = Array.from(gamut.querySelectorAll(".foundations-callout path"))

      return texts.flatMap((text, index) => {
        const name = `${gamut.dataset.scheme}: ${text.textContent.trim().replace(/\\s+/g, " ")}`
        const faults = []
        if (!within(box(text), box(gamut))) faults.push(`${name} leaves the block`)
        if (texts.slice(index + 1).some((other) => meet(box(text), box(other))))
          faults.push(`${name} overlaps another annotation`)
        if (leaders.some((path) => path.parentElement !== text.parentElement &&
            meet(box(text), box(path))))
          faults.push(`${name} crosses a leader line`)
        const inside = text.closest(".foundations-gamut-inside")
        if (inside) {
          const left = box(text).left - 8
          const segment = segments.find((rect) => Math.abs(box(rect).left - left) < 2)
          if (!segment || !within(box(text), box(segment))) faults.push(`${name} leaves its segment`)
        }
        return faults
      })
    })
    """)
  end

  defp motion(conn) do
    js(conn, """
    () => {
      const style = (selector) => getComputedStyle(document.querySelector(selector))
      return {
        reduced: window.matchMedia("(prefers-reduced-motion: reduce)").matches,
        animation: style(".foundations-motion-block").animationName,
        live: style(".foundations-motion-live").display !== "none",
        still: style(".foundations-motion-still").display !== "none"
      }
    }
    """)
  end

  defp assert_no_errors do
    assert Agent.get(OperatorHost.E2e.Errors, & &1) == []
  end

  defp wait_for_canvas(conn, selector), do: wait_for_frame(conn, "iframe#book-canvas", selector)

  defp choose_dark(conn) do
    assert_has(conn, ".phx-connected [data-theme-value=dark]")
    js(conn, ~s|() => document.querySelector('[data-theme-value="dark"] svg').closest("button").click()|)
    assert_has(conn, ~s([data-theme-value="dark"][aria-pressed="true"]))
  end

  defp clipped_plates(conn) do
    js(conn, """
    () => Array.from(document.querySelectorAll(".foundations-plate-frame")).flatMap((frame) => {
      const doc = frame.contentDocument
      const clips = (el) => el === doc.documentElement ||
        frame.contentWindow.getComputedStyle(el).overflowY !== "visible"
      return [doc.documentElement, ...doc.querySelectorAll("*")]
        .filter((el) => clips(el) && el.clientHeight > 1 && el.scrollHeight - el.clientHeight > 1)
        .map((el) => `${frame.title}: ${el.className || el.tagName} hides ${el.scrollHeight - el.clientHeight}px`)
    })
    """)
  end

  defp load_plates(conn) do
    for {root, index} <- @plate_roots do
      wait_for_frame(conn, plate_frame(index), root)
    end

    wait_for_function(
      conn,
      """
      () => Array.from(document.querySelectorAll(".foundations-plate-frame"))
        .every((frame) => frame.contentDocument.readyState === "complete" &&
          frame.contentDocument.fonts.status === "loaded")
      """,
      "a look book plate never finished loading"
    )
  end

  defp bindings_and_inline_styles(conn) do
    js(conn, """
    () => Array.from(document.querySelectorAll(".foundations, .foundations *")).flatMap((el) =>
      el.getAttributeNames()
        .filter((name) => name === "style" || name.startsWith("phx-"))
        .map((name) => `${el.tagName}[${name}]`))
    """)
  end

  defp plate_frame(index), do: ".foundations-lookbook > li:nth-child(#{index}) iframe"

  defp inside_plate(index), do: "#{plate_frame(index)} >> internal:control=enter-frame >>"

  # The operator plates keep their controls near the top, so these proofs add a low one.
  defp add_low_control(conn, tag) do
    js(conn, """
    () => {
      const doc = document.querySelector("#{plate_frame(1)}").contentDocument
      const control = doc.createElement("#{tag}")
      control.id = "low-control"
      control.textContent = "#{tag}" === "button" ? "Low control" : ""
      Object.assign(control.style, {position: "fixed", left: "8px", bottom: "8px", height: "32px"})
      doc.getElementById("canvas-screen").append(control)
    }
    """)
  end

  defp assert_focused_control_visible(conn, index) do
    wait_for_function(
      conn,
      """
      () => {
        const frame = document.querySelector("#{plate_frame(index)}")
        const control = frame.contentDocument.activeElement
        if (document.activeElement !== frame || control.tagName !== "BUTTON") return false
        const box = control.getBoundingClientRect()
        const top = frame.getBoundingClientRect().top + frame.clientTop + box.top
        return top >= 0 && top + box.height <= window.innerHeight
      }
      """,
      "the focused control inside plate #{index} stayed off screen"
    )
  end

  defp connect_plates(conn) do
    for index <- 1..5 do
      wait_for_frame(conn, plate_frame(index), ".phx-connected #canvas-screen")
    end
  end

  defp assert_frame_ringed(conn, index) do
    wait_for_function(
      conn,
      """
      () => {
        const frame = document.querySelector("#{plate_frame(index)}")
        const ringed = Array.from(document.querySelectorAll(".foundations-plate-frame"))
          .filter((other) => getComputedStyle(other).outlineStyle !== "none")
        const box = frame.getBoundingClientRect()
        return document.activeElement === frame && ringed.length === 1 && ringed[0] === frame &&
          getComputedStyle(frame).outlineWidth === "2px" &&
          box.top >= 6 && box.bottom <= window.innerHeight - 6
      }
      """,
      "plate #{index} was a tab stop with no visible focus"
    )
  end

  defp click_at(conn, x, y) do
    {:ok, _} = PlaywrightEx.Page.mouse_move(conn.page_id, x: x, y: y, timeout: 5_000)
    {:ok, _} = PlaywrightEx.Page.mouse_down(conn.page_id, timeout: 5_000)
    {:ok, _} = PlaywrightEx.Page.mouse_up(conn.page_id, timeout: 5_000)
  end

  defp plate_themes(conn) do
    js(conn, """
    () => Array.from(document.querySelectorAll(".foundations-plate-frame"))
      .map((frame) => frame.contentDocument.documentElement.dataset.fablebookTheme)
    """)
  end

  defp assert_step_in_view(conn, index) do
    wait_for_function(
      conn,
      """
      () => {
        const heading = document.getElementById("journey-step-#{index}")
        const top = heading.getBoundingClientRect().top
        return top >= 0 && top < 80
      }
      """,
      "step #{index} did not scroll into view"
    )
  end

  defp wait_for_journey_step(conn, index) do
    assert_has(conn, ".journey-step:nth-child(#{index}) #journey-step-#{index}")
    selector = if index <= 2, do: ".lx-driver-screen", else: ".lx-board"
    wait_for_frame(conn, ".journey-step:nth-child(#{index}) iframe", selector)
  end

  defp wait_for_frame(conn, frame_selector, selector) do
    wait_for_function(
      conn,
      """
      () => {
        const frame = document.querySelector("#{frame_selector}")
        if (!frame) return false
        frame.scrollIntoView()
        return !!(frame.contentDocument && frame.contentDocument.querySelector("#{selector}"))
      }
      """,
      "the #{frame_selector} frame never loaded #{selector}"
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
