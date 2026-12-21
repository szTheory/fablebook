defmodule OperatorHost.DispatchBoardTest do
  use ExUnit.Case, async: false

  import Phoenix.ConnTest
  import Phoenix.LiveViewTest

  alias Fablebook.{Catalog, Render}

  @endpoint OperatorHost.Endpoint
  @root "/admin/dev/fablebook"
  @board_scenario "/admin/dev/fablebook/canvas/operator/dispatch_board/dispatch_board"
  @source_file "records/logistify/logistify-records.json"
  @source_commit "6189eb2f013496644ece948f287d69a6695c1156"
  @source_url "https://github.com/szTheory/logistify-brand/blob/#{@source_commit}/#{@source_file}"
  @board_source Path.expand("../storybook/dispatch_board.ex", __DIR__)
  @app_css Path.expand("../priv/static/assets/app.css", __DIR__)
  @fonts_dir Path.expand("../priv/static/assets/fonts/logistify", __DIR__)
  @notice "The Logistify name is a fictional demo name and is not cleared for real-world use. " <>
            "Records and actions are illustrative; no live dispatch or external changes."

  @rows [
    %{
      status: "Failed",
      id: "LGX-0417-DE",
      route: "Hamburg to Lyon",
      driver: "M. Keller",
      window: "Today, 14:00 to 16:00 CET",
      weight: "412 kg",
      selected: "true"
    },
    %{
      status: "In transit",
      id: "LGX-0421-DE",
      route: "Hamburg to Dijon",
      driver: "S. Brandt",
      window: "Today, 15:00 to 17:00 CET",
      weight: "1,280 kg",
      selected: "true"
    },
    %{
      status: "Delayed",
      id: "LGX-0398-FR",
      route: "Lyon to Basel",
      driver: "A. Moreau",
      window: "Today, 13:00 to 15:00 CET",
      weight: "96 kg",
      selected: "false"
    },
    %{
      status: "Delivered",
      id: "LGX-0377-DE",
      route: "Bremen to Hamburg",
      driver: "S. Brandt",
      window: "Today, 09:00 to 11:00 CET",
      weight: "2,040 kg",
      selected: "false"
    },
    %{
      status: "In transit",
      id: "LGX-0430-FR",
      route: "Strasbourg to Lyon",
      driver: "J. Weber",
      window: "Tomorrow, 08:00 to 10:00 CET",
      weight: "740 kg",
      selected: "false"
    }
  ]

  test "the compiled catalog lists the dispatch board first" do
    assert {:ok, catalog} = Catalog.build(OperatorHost.Book)
    [story | _rest] = catalog.stories
    [scenario | _scenarios] = story.scenarios

    assert story.id == "dispatch_board"
    assert scenario.id == "dispatch_board"
    assert scenario.title == "The dispatch board"
    assert scenario.state == :happy
    assert scenario.group == "Board"
    assert scenario.tags == ["case-console-board"]

    assert Enum.any?(catalog.components, fn component ->
             component.id == "dispatch_board" and
               component.module == OperatorHost.Components.DispatchBoard and
               component.function == :board
           end)
  end

  test "the UI catalog opens the dispatch board as its first Canvas" do
    body = get(build_conn(), @root) |> html_response(200)

    assert body =~ "aria-label=\"Scenarios in Dispatch board\""
    assert body =~ "The dispatch board"
    assert body =~ "src=\"#{@board_scenario}\""
  end

  test "the board Canvas renders the source rows with two selected" do
    body = get(build_conn(), @board_scenario) |> html_response(200)

    assert body =~ "data-canvas-document"
    assert body =~ ~s(data-case-id="case-console-board")
    assert body =~ ~s(data-scheme="light")
    assert body =~ ~s(data-source-ref="/cases/0")

    assert length(Regex.scan(~r/aria-selected="true"/, body)) == 2
    assert length(Regex.scan(~r/aria-selected="false"/, body)) == 3
    assert length(Regex.scan(~r/data-shipment-id="/, body)) == 5
  end

  test "the Scenario data carries the /cases/0 citation inside attrs" do
    assert %{attrs: %{citations: [citation]}} =
             OperatorHost.Book.DispatchBoard.dispatch_board()

    assert citation.path == @source_file
    assert citation.pointer == "/cases/0"
    assert citation.section == "Dispatch board — JSON Pointer /cases/0"
    assert citation.url == @source_url
    refute Map.has_key?(OperatorHost.Book.DispatchBoard.dispatch_board(), :citations)
  end

  test "the board renders the five literal source rows in source order" do
    fragment = render_board()
    chunks = fragment |> String.split(~s(data-shipment-id=")) |> tl()

    assert length(chunks) == 5

    for {chunk, row} <- Enum.zip(chunks, @rows) do
      assert String.starts_with?(chunk, row.id <> "\"")
      assert chunk =~ ~s(aria-selected="#{row.selected}")

      for field <- [row.status, row.route, row.driver, row.window, row.weight] do
        assert chunk =~ field
      end
    end

    for text <- ["Status", "Shipment", "Route", "Driver", "Window", "Weight"] do
      assert fragment =~ text
    end
  end

  test "the board exposes the approved grid semantics without duplicate markup" do
    fragment = render_board()

    assert fragment =~ ~s(role="grid")
    assert fragment =~ ~s(aria-readonly="true")
    assert fragment =~ ~s(aria-multiselectable="true")
    assert fragment =~ ~s(aria-rowcount="6")
    assert fragment =~ ~s(aria-colcount="7")
    assert fragment =~ ~s(aria-label="Dispatch board, 5 shipments")
    assert length(Regex.scan(~r/role="row"/, fragment)) == 6
    assert length(Regex.scan(~r/role="columnheader"/, fragment)) == 6
    assert length(Regex.scan(~r/role="gridcell"/, fragment)) == 30
    assert length(Regex.scan(~r/class="lx-check" aria-hidden="true"/, fragment)) == 5
    assert length(Regex.scan(~r/class="lx-board"/, fragment)) == 1
    assert length(Regex.scan(~r/aria-selected="/, fragment)) == 5
  end

  test "the grid label reports the actual row count" do
    attrs = OperatorHost.Book.DispatchBoard.dispatch_board().attrs

    empty = render_component(&OperatorHost.Components.DispatchBoard.board/1, %{attrs | rows: []})
    assert empty =~ ~s(aria-label="Dispatch board, 0 shipments")

    single =
      render_component(&OperatorHost.Components.DispatchBoard.board/1, %{
        attrs
        | rows: Enum.take(attrs.rows, 1)
      })

    assert single =~ ~s(aria-label="Dispatch board, 1 shipment")
  end

  test "the board renders the fixed chrome copy and the raised bulk bar" do
    fragment = render_board()

    for text <- [
          "Logistify",
          "Search shipments",
          "J. Okafor",
          "Dispatch board",
          "Today",
          "Depot Hamburg",
          "Status Any",
          "Dispatch",
          "Shipments",
          "Drivers",
          "Settings",
          "All shipments",
          "Roster",
          "Depots",
          "2 selected",
          "Reassign",
          "Retry",
          "Export"
        ] do
      assert fragment =~ text
    end

    assert fragment =~ ~s(aria-current="page">Board)
    assert length(Regex.scan(~r/<button type="button"/, fragment)) == 3
  end

  test "the board renders the name-not-cleared notice footer exactly once" do
    fragment = render_board()

    footer_pattern =
      ~r/<footer\b(?=[^>]*\brole="contentinfo")(?=[^>]*\bclass="illustrative-notice")[^>]*>(.*?)<\/footer>/s

    assert length(Regex.scan(footer_pattern, fragment)) == 1
    assert [_, footer_content] = Regex.run(footer_pattern, fragment)

    footer_text =
      footer_content
      |> String.replace(~r/<[^>]+>/, "")
      |> String.replace(~r/\s+/, " ")
      |> String.trim()

    assert footer_text == @notice
  end

  test "the board declares the canon spacing and radius roles and uses them" do
    css = board_css()

    assert css_declaration(css, ".lx-board", "--lx-space-1") == "4px"
    assert css_declaration(css, ".lx-board", "--lx-space-2") == "8px"
    assert css_declaration(css, ".lx-board", "--lx-space-3") == "12px"
    assert css_declaration(css, ".lx-board", "--lx-space-4") == "16px"
    assert css_declaration(css, ".lx-board", "--lx-radius-console") == "4px"

    assert css_declaration(css, ".lx-topbar", "padding") == "0 var(--lx-space-4)"
    assert css_declaration(css, ".lx-rail", "padding") == "var(--lx-space-4) var(--lx-space-3)"
    assert css_declaration(css, ".lx-main", "padding") == "var(--lx-space-4)"

    assert css_declaration(css, ".lx-rail-item", "padding") ==
             "var(--lx-space-1) var(--lx-space-2)"

    assert css_declaration(css, ".lx-chip", "padding") == "var(--lx-space-1) var(--lx-space-2)"
    assert css_declaration(css, ".lx-bulk", "padding") == "var(--lx-space-2) var(--lx-space-3)"
    assert css_declaration(css, ".lx-bulk", "gap") == "var(--lx-space-2)"
    assert css_declaration(css, ".lx-bulk", "margin-top") == "var(--lx-space-3)"

    assert css_declaration(css, ".lx-bulk-button", "padding") ==
             "var(--lx-space-1) var(--lx-space-3)"

    assert css_declaration(css, ".lx-row", "column-gap") == "var(--lx-space-3)"
    assert css_declaration(css, ".lx-row", "padding") == "0 var(--lx-space-3)"
    assert css_declaration(css, ".lx-filters", "gap") == "var(--lx-space-2)"
    assert css_declaration(css, ".lx-filters", "margin-bottom") == "var(--lx-space-3)"
    assert css_declaration(css, ".lx-title", "margin") == "0 0 var(--lx-space-3)"

    assert css_declaration(css, ".lx-rail-group", "margin") ==
             "var(--lx-space-3) 0 var(--lx-space-1)"

    assert css_declaration(css, ".lx-board .illustrative-notice", "padding") ==
             "var(--lx-space-2) var(--lx-space-3)"

    assert css_declaration(css, ".lx-board", "border-radius") == "var(--lx-radius-console)"
  end

  test "the board matches the approved geometry and typography" do
    css = board_css()

    assert css_declaration(css, ".lx-board", "container") == "lx-board / inline-size"

    assert css_declaration(css, ".lx-board", "font-family") ==
             ~s("Archivo", system-ui, sans-serif)

    assert css_declaration(css, ".lx-board", "font-size") == "13px"
    assert css_declaration(css, ".lx-board", "line-height") == "1.4"
    assert css_declaration(css, ".lx-board", "overflow") == "hidden"

    assert css_declaration(css, ".lx-topbar", "height") == "44px"
    assert css_declaration(css, ".lx-rail", "width") == "156px"
    assert css_declaration(css, ".lx-head", "height") == "28px"
    assert css_declaration(css, ".lx-row[aria-selected]", "height") == "32px"
    assert css_declaration(css, ".lx-check", "width") == "14px"
    assert css_declaration(css, ".lx-check", "height") == "14px"
    assert css_declaration(css, ".lx-check", "border-radius") == "3px"

    assert "20px 88px 112px minmax(0, 1fr) 88px minmax(0, 1.3fr) 64px" in css_declarations(
             css,
             ".lx-row",
             "grid-template-columns"
           )

    assert "20px 80px minmax(0, 1fr) 64px" in css_declarations(
             css,
             ".lx-row",
             "grid-template-columns"
           )

    assert css_declaration(css, ".lx-wordmark", "font-size") == "22px"
    assert css_declaration(css, ".lx-wordmark", "font-weight") == "700"
    assert css_declaration(css, ".lx-wordmark", "line-height") == "22px"

    assert css_declaration(css, ".lx-title", "font-size") == "28px"
    assert css_declaration(css, ".lx-title", "line-height") == "34px"
    assert css_declaration(css, ".lx-title", "font-weight") == "600"
    assert css_declaration(css, ".lx-title", "letter-spacing") == "-0.005em"

    assert css_declaration(css, ".lx-head", "font-size") == "12px"
    assert css_declaration(css, ".lx-head", "font-weight") == "600"
    assert css_declaration(css, ".lx-head", "line-height") == "14px"
    assert css_declaration(css, ".lx-head", "letter-spacing") == "0.12em"
    assert css_declaration(css, ".lx-head", "text-transform") == "uppercase"

    assert css_declaration(css, ".lx-rail-group", "font-size") == "12px"
    assert css_declaration(css, ".lx-rail-group", "font-weight") == "600"
    assert css_declaration(css, ".lx-rail-group", "letter-spacing") == "0.12em"

    assert css_declaration(css, ".lx-row[aria-selected]", "font-size") == "13px"
    assert css_declaration(css, ".lx-row[aria-selected]", "line-height") == "18px"

    assert css_declaration(css, ".lx-id", "font-family") ==
             ~s("Red Hat Mono", ui-monospace, monospace)

    assert css_declaration(css, ".lx-id", "white-space") == "nowrap"
    assert css_declaration(css, ".lx-window", "font-stretch") == "88%"
    assert css_declaration(css, ".lx-window", "white-space") == "nowrap"
    assert css_declaration(css, ".lx-weight", "text-align") == "right"
    assert css_declaration(css, ".lx-weight", "font-variant-numeric") == "tabular-nums"
    assert css_declaration(css, ".lx-chip", "font-weight") == "600"
    assert css_declaration(css, ".lx-chip", "letter-spacing") == "0"
    assert css_declaration(css, ".lx-chip", "white-space") == "nowrap"
    assert css_declaration(css, ".lx-search", "padding") == "6px 10px"
    assert css_declaration(css, ".lx-filter", "padding") == "var(--lx-space-1) 10px"
  end

  test "the board adapts with container queries and hides the narrow columns" do
    css = board_css()

    assert css =~ "@container lx-board (width < 900px)"
    assert css =~ "@container lx-board (width < 560px)"
    refute css =~ "@media"

    assert css =~
             ~r/\.lx-route,\s*\.lx-driver,\s*\.lx-window\s*\{[^}]*position:\s*absolute[^}]*clip-path:\s*inset\(50%\)/s

    refute css =~
             ~r/\.lx-route,\s*\.lx-driver,\s*\.lx-window[^{]*\{[^}]*display:\s*none/s

    assert css_declaration(css, ".lx-search", "display") == "none"
    assert css_declaration(css, ".lx-user", "display") == "none"
    assert "none" in css_declarations(css, ".lx-rail", "display")
    assert css_declaration(css, ".lx-bulk", "flex-wrap") == "wrap"
  end

  test "the board keeps every color literal in the role declaration blocks" do
    css = board_css()
    {light, dark} = declaration_blocks(css)
    rules = css |> String.replace(light, "") |> String.replace(dark, "")

    refute rules =~ ~r/#[0-9a-fA-F]{3,6}\b/
    refute css =~ "--fb-"
    refute css =~ ~r/#f0501e/i
    refute css =~ ~r/#ff6a3d/i
  end

  test "the four status chip pairs meet 4.5:1 in both schemes" do
    {light, dark} = declaration_blocks(board_css())

    pairs = [
      {"--lx-status-failed-text", "--lx-status-failed-chip"},
      {"--lx-status-delayed-text", "--lx-status-delayed-chip"},
      {"--lx-status-delivered-text", "--lx-status-delivered-chip"},
      {"--lx-status-neutral-text", "--lx-status-neutral-chip"}
    ]

    for block <- [light, dark], {text_role, chip_role} <- pairs do
      assert contrast_ratio(block_color(block, text_role), block_color(block, chip_role)) >= 4.5
    end
  end

  test "the two board fonts load same-origin from the copied subsets" do
    css = File.read!(@app_css)

    for file <- ["Archivo-normal-400-700.woff2", "RedHatMono-normal-400.woff2"] do
      assert File.exists?(Path.join(@fonts_dir, file))
    end

    assert css =~
             ~s|src: url("/assets/fonts/logistify/Archivo-normal-400-700.woff2") format("woff2")|

    assert css =~
             ~s|src: url("/assets/fonts/logistify/RedHatMono-normal-400.woff2") format("woff2")|
  end

  test "the board module and fragment carry no inline style, binding, chrome token or signal" do
    source = File.read!(@board_source)
    fragment = render_board()

    for text <- [source, fragment] do
      refute text =~ ~r/\bstyle\s*=/
      refute text =~ ~r/\bphx-[a-z]/
      refute text =~ "--fb-"
      refute text =~ ~r/#f0501e/i
      refute text =~ ~r/#ff6a3d/i
      refute text =~ ~r/\bJS\./
    end

    refute source =~ ~r/#[0-9a-fA-F]{6}\b/
    refute source =~ "raw("
  end

  test "a hostile shipment label renders escaped through the public component" do
    attrs = OperatorHost.Book.DispatchBoard.dispatch_board().attrs
    [first | rest] = attrs.rows
    hostile = Map.put(first, :route, ~s|<script>alert("x")</script>|)

    fragment =
      render_component(&OperatorHost.Components.DispatchBoard.board/1, %{
        attrs
        | rows: [hostile | rest]
      })

    assert fragment =~ "&lt;script&gt;alert(&quot;x&quot;)&lt;/script&gt;"
    refute fragment =~ "<script>alert"
  end

  test "the happy board renders no empty, loading or error markup" do
    fragment = render_board()

    refute fragment =~ "No shipments match these filters."
    refute fragment =~ "Clear a filter or widen the dates."
    refute fragment =~ "Could not load shipments."
    refute fragment =~ "Try again"
    refute fragment =~ "lx-skeleton"
    refute fragment =~ "aria-busy"
    refute fragment =~ ~s(role="alert")
    refute fragment =~ ~s(role="status")
    refute fragment =~ "Not provided"
  end

  test "the empty board renders the dark empty state from its Scenario" do
    fragment = render_scenario("board_empty")

    assert fragment =~ ~s(data-state="empty")
    assert fragment =~ ~s(data-scheme="dark")
    assert fragment =~ ~s(data-case-id="case-console-empty")
    assert fragment =~ ~s(data-source-ref="/cases/1")
  end

  test "the empty board keeps the header and renders the reserved copy in one spanning cell" do
    fragment = render_scenario("board_empty")

    assert length(Regex.scan(~r/data-shipment-id="/, fragment)) == 0
    assert length(Regex.scan(~r/role="columnheader"/, fragment)) == 6
    assert length(Regex.scan(~r/aria-colspan="7"/, fragment)) == 1
    assert length(Regex.scan(~r/role="gridcell"/, fragment)) == 1

    assert fragment =~ "No shipments match these filters."
    assert fragment =~ "Clear a filter or widen the dates."
    assert fragment =~ "Clear filters"
    assert fragment =~ ~s(aria-rowcount="2")
    assert fragment =~ ~s(aria-label="Dispatch board, 0 shipments")
  end

  test "the empty board carries no live role, no bulk bar and an inert action" do
    fragment = render_scenario("board_empty")

    refute fragment =~ ~s(role="status")
    refute fragment =~ ~s(role="alert")
    refute fragment =~ "aria-live"
    refute fragment =~ "lx-bulk"

    assert fragment =~
             ~r/<button type="button" class="lx-state-action" tabindex="-1" aria-disabled="true">\s*Clear filters\s*<\/button>/
  end

  test "the happy board keeps five rows, two selected and the light scheme" do
    fragment = render_board()

    assert fragment =~ ~s(data-state="happy")
    assert fragment =~ ~s(data-scheme="light")
    assert length(Regex.scan(~r/data-shipment-id="/, fragment)) == 5
    assert length(Regex.scan(~r/aria-selected="true"/, fragment)) == 2
    refute fragment =~ "No shipments match these filters."
  end

  @board_state_ids [
    "board_empty",
    "board_loading",
    "board_error",
    "board_long",
    "board_many",
    "board_boundary",
    "board_failed_shipment",
    "board_bulk_selected",
    "board_bulk_done"
  ]

  test "the loading board renders five hidden skeleton rows and an aria-busy grid" do
    fragment = render_scenario("board_loading")

    assert fragment =~ ~s(data-state="loading")
    assert fragment =~ ~s(aria-busy="true")
    assert fragment =~ ~s(aria-rowcount="6")
    assert fragment =~ ~s(aria-label="Dispatch board, 0 shipments")
    assert length(Regex.scan(~r/class="lx-row lx-skeleton-row"/, fragment)) == 5
    assert length(Regex.scan(~r/role="gridcell"/, fragment)) == 35
    assert fragment =~ "Loading"
    assert length(Regex.scan(~r/<button /, fragment)) == 0
  end

  test "the error board renders an alert block with the exact copy" do
    fragment = render_scenario("board_error")

    assert fragment =~ ~s(data-state="error")
    assert fragment =~ ~s(aria-rowcount="2")
    assert fragment =~ ~s(aria-label="Dispatch board, 0 shipments")
    assert fragment =~ ~s(role="alert")
    assert fragment =~ "Could not load shipments."
    assert fragment =~ "The board was last updated at 14:20 CET."

    assert fragment =~
             ~r/<button type="button" class="lx-state-action" tabindex="-1" aria-disabled="true">\s*Try again\s*<\/button>/
  end

  test "the long board renders one row and four language-tagged notes in source order" do
    fragment = render_scenario("board_long")

    assert fragment =~ ~s(data-state="long")
    assert fragment =~ ~s(aria-rowcount="3")
    assert fragment =~ ~s(aria-label="Dispatch board, 1 shipment")
    assert length(Regex.scan(~r/data-shipment-id="/, fragment)) == 1
    assert length(Regex.scan(~r/aria-selected="false"/, fragment)) == 1
    refute fragment =~ ~s(aria-selected="true")

    notes = [
      {"de", "Zustellfenster überschritten"},
      {"de", "Rückfrage beim Disponenten offen"},
      {"fr", "Livraison reportée d’une heure"},
      {"fr", "Destinataire prévenu"}
    ]

    positions =
      Enum.map(notes, fn {lang, text} ->
        assert fragment =~ ~s(lang="#{lang}")

        case :binary.match(fragment, text) do
          {position, _length} -> position
          :nomatch -> flunk("the note #{inspect(text)} is missing")
        end
      end)

    assert positions == Enum.sort(positions)
  end

  test "the many board renders four rows and the pager with Previous disabled" do
    fragment = render_scenario("board_many")

    assert fragment =~ ~s(data-state="many")
    assert fragment =~ ~s(aria-rowcount="5")
    assert fragment =~ ~s(aria-label="Dispatch board, 4 shipments")

    chunks = fragment |> String.split(~s(data-shipment-id=")) |> tl()
    ids = ["LGX-0417-DE", "LGX-0421-DE", "LGX-0398-FR", "LGX-0377-DE"]
    assert length(chunks) == 4

    for {chunk, id} <- Enum.zip(chunks, ids) do
      assert String.starts_with?(chunk, id <> "\"")
    end

    assert fragment =~ "1 to 50 of 1,284"
    assert fragment =~ ~r/class="lx-pager-button lx-pager-button-disabled"[^>]*>\s*Previous/
    assert fragment =~ ~r/class="lx-pager-button"[^>]*>\s*Next/
    assert length(Regex.scan(~r/tabindex="-1" aria-disabled="true"/, fragment)) == 2
  end

  test "the boundary board renders the last-page pager and the selection cap" do
    fragment = render_scenario("board_boundary")

    assert fragment =~ ~s(data-state="boundary")
    assert fragment =~ ~s(aria-rowcount="2")
    assert fragment =~ ~s(aria-label="Dispatch board, 1 shipment")
    assert fragment =~ "1,251 to 1,284 of 1,284"
    assert fragment =~ ~r/class="lx-pager-button"[^>]*>\s*Previous/
    assert fragment =~ ~r/class="lx-pager-button lx-pager-button-disabled"[^>]*>\s*Next/
    assert fragment =~ "500 selected, the most at once."
    assert length(Regex.scan(~r/class="lx-bulk"/, fragment)) == 1
    assert length(Regex.scan(~r/<button /, fragment)) == 2
  end

  test "the failed board renders the selected row and the in-place recovery note" do
    fragment = render_scenario("board_failed_shipment")

    assert fragment =~ ~s(data-state="failed")
    assert fragment =~ ~s(aria-rowcount="3")
    assert fragment =~ ~s(aria-label="Dispatch board, 1 shipment")
    assert length(Regex.scan(~r/aria-selected="true"/, fragment)) == 1
    assert fragment =~ "Nobody was at the dock."

    assert fragment =~
             ~r/<button type="button" class="lx-note-action" tabindex="-1" aria-disabled="true">\s*Reassign\s*<\/button>/

    assert fragment =~
             ~r/<button type="button" class="lx-note-action" tabindex="-1" aria-disabled="true">\s*Try again\s*<\/button>/

    refute fragment =~ "lx-bulk"
  end

  test "the bulk-selected board renders two selected rows and the bulk bar" do
    fragment = render_scenario("board_bulk_selected")

    assert fragment =~ ~s(data-state="bulk_selected")
    assert fragment =~ ~s(aria-rowcount="3")
    assert fragment =~ ~s(aria-label="Dispatch board, 2 shipments")
    assert length(Regex.scan(~r/aria-selected="true"/, fragment)) == 2
    assert fragment =~ "12 selected"

    for label <- ["Reassign", "Retry", "Export"] do
      assert fragment =~ label
    end

    assert fragment =~ ~r/class="lx-bulk-button lx-bulk-main" aria-disabled="true">\s*Reassign/
    assert length(Regex.scan(~r/class="lx-bulk-button/, fragment)) == 3
  end

  test "the bulk-done board renders the assigned row, the result bar and no buttons" do
    fragment = render_scenario("board_bulk_done")

    assert fragment =~ ~s(data-state="bulk_done")
    assert fragment =~ ~s(aria-rowcount="2")
    assert fragment =~ ~s(aria-label="Dispatch board, 1 shipment")
    assert fragment =~ ~s(aria-selected="false")
    assert fragment =~ ~s(<span class="lx-chip lx-chip-neutral">Assigned</span>)
    assert fragment =~ "Not provided"
    assert fragment =~ "12 shipments reassigned."
    assert length(Regex.scan(~r/<button /, fragment)) == 0
    refute fragment =~ ~s(role="status")
    refute fragment =~ ~s(role="alert")
    refute fragment =~ "aria-live"
  end

  test "the error board carries no bulk bar" do
    refute render_scenario("board_error") =~ "lx-bulk"
  end

  test "the single-row states render only unselected rows" do
    for id <- ["board_long", "board_many", "board_boundary", "board_bulk_done"] do
      fragment = render_scenario(id)
      rows = length(Regex.scan(~r/data-shipment-id="/, fragment))
      assert length(Regex.scan(~r/aria-selected="false"/, fragment)) == rows
      refute fragment =~ ~s(aria-selected="true"), "#{id} selected a row"
    end
  end

  test "every state carries the notice footer once and no inline style, binding or signal" do
    footer_pattern =
      ~r/<footer\b(?=[^>]*\brole="contentinfo")(?=[^>]*\bclass="illustrative-notice")[^>]*>(.*?)<\/footer>/s

    for id <- @board_state_ids do
      fragment = render_scenario(id)
      assert length(Regex.scan(footer_pattern, fragment)) == 1, "#{id} footer"
      refute fragment =~ ~r/\bstyle\s*=/, id
      refute fragment =~ ~r/\bphx-[a-z]/, id
      refute fragment =~ ~r/#f0501e/i, id
      refute fragment =~ ~r/#ff6a3d/i, id
      refute fragment =~ ~r/\bJS\./, id
    end
  end

  test "the state CSS matches the approved geometry and uses only existing roles" do
    css = board_css()

    assert state_declaration(css, ".lx-state", "padding") == "var(--lx-space-4)"
    assert state_declaration(css, ".lx-state", "gap") == "var(--lx-space-2)"
    assert state_declaration(css, ".lx-state-title", "font-size") == "28px"
    assert state_declaration(css, ".lx-state-title", "line-height") == "34px"
    assert state_declaration(css, ".lx-state-title", "font-weight") == "600"
    assert state_declaration(css, ".lx-state-body", "font-size") == "13px"
    assert state_declaration(css, ".lx-state-body", "line-height") == "18px"
    assert state_declaration(css, ".lx-state-body", "color") == "var(--lx-secondary)"

    assert state_declaration(css, ".lx-state-action", "padding") ==
             "var(--lx-space-1) var(--lx-space-3)"

    assert state_declaration(css, ".lx-state-action", "border") ==
             "1px solid var(--lx-control-edge)"

    assert state_declaration(css, ".lx-state-action", "border-radius") ==
             "var(--lx-radius-console)"

    assert state_declaration(css, ".lx-state-action", "font-weight") == "600"
    assert state_declaration(css, ".lx-state-action", "color") == "var(--lx-ink)"

    assert state_declaration(css, ".lx-state-action[aria-disabled=\"true\"]", "border") ==
             "1px dashed var(--lx-control-edge)"

    assert state_declaration(css, ".lx-state-action[aria-disabled=\"true\"]", "color") ==
             "var(--lx-secondary)"

    assert state_declaration(css, ".lx-skeleton-row", "height") == "32px"
    assert state_declaration(css, ".lx-skeleton", "height") == "10px"
    assert state_declaration(css, ".lx-skeleton", "border-radius") == "2px"
    assert state_declaration(css, ".lx-skeleton", "background") == "var(--lx-hairline)"

    assert state_declaration(css, ".lx-note", "min-height") == "36px"
    assert state_declaration(css, ".lx-note", "padding") == "var(--lx-space-2) var(--lx-space-3)"

    assert state_declaration(css, ".lx-note-row", "grid-template-columns") ==
             "minmax(0, 1fr) auto"

    assert state_declaration(css, ".lx-note-row", "gap") == "var(--lx-space-2)"
    assert state_declaration(css, ".lx-note-long", "gap") == "var(--lx-space-1)"
    assert state_declaration(css, ".lx-note-long", "font-stretch") == "88%"
    assert state_declaration(css, ".lx-note-line", "font-stretch") == "88%"

    assert state_declaration(css, ".lx-pager", "gap") == "var(--lx-space-2)"
    assert state_declaration(css, ".lx-pager", "margin-top") == "var(--lx-space-1)"
    assert state_declaration(css, ".lx-pager-count", "margin-right") == "auto"

    assert state_declaration(css, ".lx-pager-button", "padding") ==
             "var(--lx-space-1) var(--lx-space-3)"

    assert state_declaration(css, ".lx-pager-button", "border") ==
             "1px solid var(--lx-control-edge)"

    assert state_declaration(css, ".lx-pager-button", "border-radius") ==
             "var(--lx-radius-console)"

    assert css =~
             ~r/@container lx-board \(width < 560px\) \{.*?\.lx-note-row\s*\{[^}]*grid-template-columns:\s*minmax\(0, 1fr\)/s
  end

  test "no two operator Scenarios render identically under an identity-stripped hash" do
    assert {:ok, catalog} = Catalog.build(OperatorHost.Book)

    scenarios =
      for story <- catalog.stories,
          story.section == "Operator console",
          scenario <- story.scenarios,
          do: scenario

    assert length(scenarios) == 12

    hashes =
      Enum.map(scenarios, fn scenario ->
        assert {:ok, iodata} = Render.render(scenario, %{}, :canvas)
        markup = iodata |> IO.iodata_to_binary() |> strip_identity()
        key = scenario.story_id <> "/" <> scenario.id
        {key, Base.encode16(:crypto.hash(:sha256, markup), case: :lower)}
      end)

    values = Enum.map(hashes, &elem(&1, 1))
    assert length(Enum.uniq(values)) == length(values)

    by_key = Map.new(hashes)

    assert by_key["dispatch_board/board_bulk_selected"] !=
             by_key["dispatch_board/board_bulk_done"]
  end

  test "operator coverage reports no gaps, the one waiver and the dispatcher citations" do
    assert {:ok, catalog} = Catalog.build(OperatorHost.Book)

    assert catalog.coverage.citations.status == :ok
    assert catalog.coverage.citations.waived == 2
    assert catalog.coverage.orphan_personas == ["persona-driver"]
    assert catalog.coverage.uncovered_jobs == ["job-driver"]

    assert [operator] =
             Enum.filter(catalog.coverage.sections, &(&1.section == "Operator console"))

    assert operator.gaps == []
    assert :one in operator.waived

    operator_scenarios =
      for story <- catalog.stories,
          story.section == "Operator console",
          scenario <- story.scenarios,
          do: scenario

    assert operator_scenarios != []

    for scenario <- operator_scenarios do
      citations = MapSet.new(scenario.citations, &{&1.kind, &1.id})
      assert MapSet.member?(citations, {:persona, "persona-dispatcher"}), scenario.id
      assert MapSet.member?(citations, {:job, "job-dispatcher"}), scenario.id
    end
  end

  test "operator coverage is equal under reversed Story and Scenario order" do
    assert {:ok, catalog} = Catalog.build(OperatorHost.Book)

    reversed =
      catalog.stories
      |> Enum.reverse()
      |> Enum.map(&%{&1 | scenarios: Enum.reverse(&1.scenarios)})

    assert Catalog.coverage(catalog.stories, catalog.canon) ==
             Catalog.coverage(reversed, catalog.canon)
  end

  defp strip_identity(markup) do
    Regex.replace(~r/\sdata-(?:case-id|state|source-ref|screen)="[^"]*"/, markup, "")
  end

  defp state_declaration(css, selector, property) do
    rule_pattern = Regex.compile!("#{Regex.escape(selector)}\\s*\\{([^{}]*)\\}", "s")

    declaration_pattern =
      Regex.compile!("(?:^|[;\\n])\\s*#{Regex.escape(property)}\\s*:\\s*([^;]+);")

    with [_, declarations] <- Regex.run(rule_pattern, css),
         [_, value] <- Regex.run(declaration_pattern, declarations) do
      String.trim(value)
    else
      _ -> nil
    end
  end

  defp render_scenario(id) do
    attrs = apply(OperatorHost.Book.DispatchBoard, String.to_atom(id), []).attrs
    render_component(&OperatorHost.Components.DispatchBoard.board/1, attrs)
  end

  defp render_board do
    attrs = OperatorHost.Book.DispatchBoard.dispatch_board().attrs
    render_component(&OperatorHost.Components.DispatchBoard.board/1, attrs)
  end

  defp board_css do
    [_before, board] = String.split(File.read!(@app_css), ".lx-board {", parts: 2)
    ".lx-board {" <> board
  end

  defp declaration_blocks(css) do
    [light] = Regex.run(~r/\.lx-board \{([^{}]*)\}/s, css, capture: :all_but_first)

    [dark] =
      Regex.run(~r/\.lx-board\[data-scheme="dark"\] \{([^{}]*)\}/s, css, capture: :all_but_first)

    {light, dark}
  end

  defp block_declaration(block, name) do
    [_, value] =
      Regex.run(~r/(?:^|[;\n])\s*#{Regex.escape(name)}\s*:\s*([^;]+);/, block)

    String.trim(value)
  end

  defp block_color(block, name) do
    value = block_declaration(block, name)

    case Regex.run(~r/\Avar\((--lx-[a-z0-9-]+)\)\z/, value) do
      [_, reference] -> block_color(block, reference)
      nil -> css_hex_color(value)
    end
  end

  defp css_declarations(css, selector, property) do
    rule_pattern = Regex.compile!("#{Regex.escape(selector)}[^{}]*\\{([^{}]*)\\}", "s")

    declaration_pattern =
      Regex.compile!("(?:^|[;\\n])\\s*#{Regex.escape(property)}\\s*:\\s*([^;]+);")

    Regex.scan(rule_pattern, css)
    |> Enum.flat_map(fn [_, declarations] ->
      Regex.scan(declaration_pattern, declarations, capture: :all_but_first)
      |> List.flatten()
    end)
    |> Enum.map(&String.trim/1)
  end

  defp css_declaration(css, selector, property) do
    css_declarations(css, selector, property) |> List.first()
  end

  defp css_hex_color(value) do
    [color] = Regex.run(~r/#(?:[0-9a-f]{6}|[0-9a-f]{3})\b/i, value)

    case String.downcase(color) do
      <<"#", red::binary-size(1), green::binary-size(1), blue::binary-size(1)>> ->
        "##{red}#{red}#{green}#{green}#{blue}#{blue}"

      full_color ->
        full_color
    end
  end

  defp contrast_ratio(foreground, background) do
    foreground_luminance = relative_luminance(foreground)
    background_luminance = relative_luminance(background)
    brightest = max(foreground_luminance, background_luminance)
    darkest = min(foreground_luminance, background_luminance)

    (brightest + 0.05) / (darkest + 0.05)
  end

  defp relative_luminance(hex) do
    channels =
      hex
      |> String.trim_leading("#")
      |> String.graphemes()
      |> Enum.chunk_every(2)
      |> Enum.map(fn channel -> String.to_integer(Enum.join(channel), 16) / 255 end)
      |> Enum.map(fn channel ->
        if channel <= 0.04045 do
          channel / 12.92
        else
          :math.pow((channel + 0.055) / 1.055, 2.4)
        end
      end)

    Enum.zip([0.2126, 0.7152, 0.0722], channels)
    |> Enum.reduce(0.0, fn {weight, channel}, luminance -> luminance + weight * channel end)
  end
end
