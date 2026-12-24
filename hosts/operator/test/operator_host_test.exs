defmodule OperatorHost.OperatorBookTest do
  use ExUnit.Case, async: false
  import Plug.Conn
  import Phoenix.ConnTest

  @endpoint OperatorHost.Endpoint
  @root "/admin/dev/fablebook"
  @book_path "#{@root}/book/operator"
  @commit "6189eb2f013496644ece948f287d69a6695c1156"
  @scenario "/admin/dev/fablebook/canvas/operator/dispatcher_recovery/failed_shipment"
  @board_scenario "/admin/dev/fablebook/canvas/operator/dispatch_board/dispatch_board"
  @app_css Path.expand("../priv/static/assets/app.css", __DIR__)
  @shipped_css Path.expand("../../../priv/static/fablebook.css", __DIR__)
  @source_manifest Path.expand(
                     "../../../.planning/milestones/v0.7-phases/08-first-inspectable-book-and-local-host-path/08-LOGISTIFY-SOURCE.json",
                     __DIR__
                   )
  @source_records Path.expand(
                    "../../../.cache/brand_sources/logistify-brand/records/logistify/logistify-records.json",
                    __DIR__
                  )

  @source_expectations %{
    "failed_shipment" => %{
      title: "A failed shipment",
      description:
        "A failed driver stop reaches the dispatcher, who sees the shipment as Failed.",
      status: "Failed",
      summary: "Nobody was at the dock.",
      facts: [
        {"Shipment", "LGX-0417-DE"},
        {"Route", "Hamburg to Lyon"},
        {"Driver", "M. Keller"},
        {"Window", "Today, 14:00 to 16:00 CET"},
        {"Weight", "412 kg"},
        {"Status since", "Today, 14:20 CET"}
      ],
      actions: ["Reassign", "Try again"],
      pointers: [
        "/flows/1",
        "/cases/9",
        "/shipments/0",
        "/drivers/0",
        "/events/2",
        "/copy/console-failed-note",
        "/copy/console-failed-reassign",
        "/copy/console-failed-retry"
      ],
      text: [
        {"A failed shipment", "/cases/9"},
        {"Failed", "/shipments/0"},
        {"Nobody was at the dock.", "/copy/console-failed-note"},
        {"LGX-0417-DE", "/shipments/0"},
        {"Hamburg to Lyon", "/shipments/0"},
        {"M. Keller", "/drivers/0"},
        {"Today, 14:00 to 16:00 CET", "/shipments/0"},
        {"412 kg", "/shipments/0"},
        {"Today, 14:20 CET", "/events/2"},
        {"Reassign", "/copy/console-failed-reassign"},
        {"Try again", "/copy/console-failed-retry"}
      ]
    },
    "bulk_reassignment" => %{
      title: "Twelve shipments reassigned",
      description: "The dispatcher sees the bulk reassignment result.",
      status: "Assigned",
      summary: "12 shipments reassigned.",
      facts: [
        {"Action", "Reassign"},
        {"Selected", "12 selected"},
        {"Shipments", "LGX-0417-DE, LGX-0398-FR"}
      ],
      actions: [],
      pointers: [
        "/flows/1",
        "/cases/7",
        "/cases/8",
        "/copy/console-bulk-count",
        "/copy/console-bulk-reassign"
      ],
      text: [
        {"Twelve shipments reassigned", "/cases/8"},
        {"12 shipments reassigned.", "/cases/8"},
        {"Assigned", "/flows/1"},
        {"Reassign", "/copy/console-bulk-reassign"},
        {"12 selected", "/copy/console-bulk-count"},
        {"LGX-0417-DE", "/cases/7"},
        {"LGX-0398-FR", "/cases/7"}
      ]
    }
  }

  test "the UI catalog opens the first Scenario beside its sidebar tree" do
    conn = get(build_conn(), @root)
    body = html_response(conn, 200)

    assert body =~ ~r{<a[^>]*id="catalog-book-title"[^>]*>\s*Logistify\s*</a>}
    refute body =~ ">Books</h2>"
    refute body =~ ~s(class="catalog-brand")
    assert body =~ "Dispatch board"
    assert body =~ "The dispatch board"
    assert body =~ "Journeys"
    assert body =~ ">Screens</h2>"
    assert body =~ ~s(<nav id="catalog-navigation")
    assert body =~ "aria-current=\"page\""
    assert body =~ "aria-label=\"Breadcrumb\""
    assert body =~ ~s(aria-labelledby="scenario-navigation-heading")
    assert body =~ "Journeys"
    refute body =~ ">Story</span>"
    assert length(Regex.scan(~r/href="#{Regex.escape(@book_path)}\?view=overview"/, body)) == 2

    assert body =~
             "href=\"#{@root}/book/operator/journey/dispatch_board?scenario=dispatch_board\""

    assert body =~ "src=\"#{@board_scenario}\""
    refute body =~ "Open operator Book"
    assert body =~ "data-operator-root"
    assert get_resp_header(conn, "content-security-policy") != []
  end

  test "Book parent route renders the overview and puts Fablebook first in the title" do
    conn = get(build_conn(), "#{@book_path}?view=overview")
    body = html_response(conn, 200)

    assert body =~ ~s(data-prefix="Fablebook — ")

    assert Regex.match?(
             ~r{<title[^>]*>\s*Fablebook — Logistify\s*</title>},
             body
           )

    assert body =~ "<h1>Logistify</h1>"
    assert body =~ "Journeys"
    assert body =~ ">Screens</h2>"
    refute body =~ ">Areas</h2>"
    refute body =~ ">Patterns</h2>"
    refute body =~ ">Primitives</h2>"
    assert body =~ "href=\"#{@book_path}/journeys/dispatcher-recovery\""
    refute body =~ "data-canvas-frame"
  end

  test "the catalog explains when no Book is compiled" do
    {:ok, socket} = Fablebook.BookLive.mount(%{}, %{}, %Phoenix.LiveView.Socket{})
    socket = Phoenix.Component.assign(socket, :live_action, :catalog)

    {:noreply, socket} =
      Fablebook.BookLive.handle_params(%{}, "http://localhost/admin/dev/fablebook", socket)

    html =
      socket.assigns
      |> Fablebook.BookLive.render()
      |> Phoenix.HTML.Safe.to_iodata()
      |> IO.iodata_to_binary()

    assert html =~ ~s(alt="Fablebook UI catalog")
    refute html =~ ~s(id="catalog-navigation-toggle")
    assert html =~ "No Book is available"
    assert html =~ "This development host has no compiled Book to display."
    refute html =~ "data-canvas-frame"
  end

  test "the Journeys collection is a browsable page inside the current Book" do
    body = get(build_conn(), "#{@book_path}?view=journeys") |> html_response(200)

    assert body =~ ~s(<h1 id="book-overview-journeys-heading">Journeys</h1>)
    assert body =~ "Fablebook — Logistify — Journeys"

    [collection] =
      Regex.run(~r{<ul class="journey-entry-list">(.*?)</ul>}s, body, capture: :all_but_first)

    assert collection =~ ~s(href="#{@book_path}/journeys/dispatcher-recovery")
    assert collection =~ "Dispatcher recovery"
    assert collection =~ "Job: Run the dispatch day"
    refute collection =~ "A failed shipment"
    refute body =~ ~s(class="book-component-overview")
    refute body =~ "data-canvas-frame"
  end

  test "the fixed Scenario resolves through the actual host Canvas" do
    conn = get(build_conn(), @scenario)
    body = html_response(conn, 200)

    assert body =~ "data-canvas-document"
    assert body =~ "data-screen=\"failed_shipment\""
    assert body =~ "LGX-0417-DE"
    assert body =~ "Hamburg to Lyon"
    assert body =~ "Nobody was at the dock."
    refute body =~ "fictional demo name"
    refute body =~ "records/logistify/logistify-records.json"
    refute body =~ "JSON Pointer"
    refute body =~ "https://github.com/szTheory/logistify-brand/blob/#{@commit}/"
    assert body =~ "data-operator-root"
    assert get_resp_header(conn, "x-frame-options") == ["SAMEORIGIN"]
    assert get_resp_header(conn, "content-security-policy") != []

    assert Regex.match?(
             ~r{<title[^>]*>\s*Fablebook — Logistify — A failed shipment\s*</title>},
             body
           )

    refute Regex.match?(~r{<title[^>]*>\s*[^<]*— Fablebook\s*</title>}, body)
  end

  test "both fixed Scenarios render without the demo-name notice footer" do
    for scenario_id <- ["failed_shipment", "bulk_reassignment"] do
      body =
        get(
          build_conn(),
          "#{@root}/canvas/operator/dispatcher_recovery/#{scenario_id}"
        )
        |> html_response(200)

      refute body =~ "fictional demo name"
      refute body =~ ~s(class="illustrative-notice")
    end
  end

  test "catalog chrome meets the approved contrast, target, type, and spacing scales" do
    css = File.read!(@shipped_css)
    host_css = File.read!(@app_css)
    declared_colors = ["#f6f4ef", "#ffffff", "#17181c", "#d9d6ce", "#b42318"]

    contrast_boundaries = [
      {".component-fallback select", "border", ".component-fallback select", "background"}
    ]

    for {selector, border_property, background_selector, background_property} <-
          contrast_boundaries do
      border_color = css_declaration(css, selector, border_property) |> css_hex_color(css)

      background_color =
        css_declaration(css, background_selector, background_property) |> css_hex_color(css)

      assert border_color in declared_colors
      assert contrast_ratio(border_color, background_color) >= 3
    end

    active_markers = [
      ".journey-link[aria-current=\"page\"]::before",
      ".scenario-link[aria-current=\"page\"]::before",
      ".component-entry > a.component-name[aria-current=\"page\"]::before"
    ]

    sidebar_background =
      css_declaration(css, ".catalog-sidebar", "background") |> css_hex_color(css)

    for selector <- active_markers do
      marker_color = css_declaration(css, selector, "background") |> css_hex_color(css)

      assert marker_color in declared_colors
      assert contrast_ratio(marker_color, sidebar_background) >= 3
    end

    quiet_boundaries = [
      {".catalog-sidebar", "border-right"},
      {".catalog-sidebar", "border-bottom"},
      {".journey-scenario-card", "border"},
      {".empty-journey", "border"},
      {".empty-state", "border"},
      {".unavailable-state", "border"},
      {".canvas-shell", "border"}
    ]

    for {selector, border_property} <- quiet_boundaries do
      border_color = css_declaration(css, selector, border_property) |> css_hex_color(css)

      assert border_color == "#d9d6ce"
    end

    focus_color =
      css_declaration(host_css, "a:focus-visible", "outline") |> css_hex_color(host_css)

    focus_backgrounds = [".catalog-sidebar", ".catalog-main"]

    assert css_declaration(host_css, "a:focus-visible", "outline-offset") == "4px"

    for selector <- focus_backgrounds do
      background_color = css_declaration(css, selector, "background") |> css_hex_color(css)
      assert contrast_ratio(focus_color, background_color) >= 3
    end

    assert css_declaration(css, ".catalog-brand", "min-height") == "44px"
    assert css_declaration(css, ".catalog-navigation-toggle", "min-height") == "44px"
    assert css_declaration(css, ".catalog-navigation-toggle", "display") == "none"
    assert css_declaration(css, ".scenario-option", "min-height") == "28px"
    assert css_declaration(css, ".journey-scenario-title", "text-decoration") == "underline"
    assert css_declaration(css, ".group-label", "font-size") == "13px"
    assert css_declaration(css, ".group-label", "line-height") == "1.4"
    assert css_declaration(css, ".component-tier + .component-tier", "margin-top") == "24px"

    catalog_css =
      css
      |> String.split(".operator-preview {", parts: 2)
      |> hd()
      |> then(&Regex.replace(~r/@font-face\s*\{[^}]*\}/s, &1, ""))
      |> then(&Regex.replace(~r/\.visually-hidden\s*\{[^}]*\}/s, &1, ""))

    sizes =
      Regex.scan(~r/\bfont-size:\s*([^;]+);/, catalog_css, capture: :all_but_first)
      |> List.flatten()
      |> Enum.map(&String.trim/1)

    weights =
      Regex.scan(~r/\bfont-weight:\s*([^;]+);/, catalog_css, capture: :all_but_first)
      |> List.flatten()
      |> Enum.map(&String.trim/1)

    assert Enum.all?(sizes, &(&1 in ["13px", "14px", "16px", "20px", "24px"]))
    assert Enum.all?(weights, &(&1 in ["400", "600"]))

    for selector <- [
          ".scenario-group-heading",
          ".journey-scenario-description",
          "#canvas-status"
        ] do
      muted_color = css_declaration(css, selector, "color") |> css_hex_color(css)
      assert muted_color in declared_colors
    end

    mobile_css =
      case Regex.run(~r/@media\s*\(max-width:\s*767px\)\s*\{(.*?)\n\}/s, css,
             capture: :all_but_first
           ) do
        [media_css] -> media_css
        _ -> flunk("mobile catalog rules were not found")
      end

    spacing_declarations =
      [catalog_css, mobile_css]
      |> Enum.flat_map(fn source ->
        Regex.scan(
          ~r/(?:^|[;{])\s*(?:gap|row-gap|column-gap|margin(?:-[a-z-]+)?|padding(?:-[a-z-]+)?)\s*:\s*([^;}]+)/m,
          source
        )
        |> Enum.map(fn [_, value] -> String.trim(value) end)
      end)

    for declaration <- spacing_declarations do
      refute Regex.match?(~r/\b(?:2|6|10)px\b|\b\d+(?:\.\d+)?vw\b/, declaration)

      for [_, amount, unit] <- Regex.scan(~r/(-?\d+(?:\.\d+)?)(px|vw|vh|rem|em|%)/, declaration) do
        assert unit == "px"
        assert rem(String.to_integer(amount), 4) == 0
      end
    end

    assert "minmax(0, 1fr)" in css_declarations(css, ".ui-catalog", "grid-template-columns")
    assert "wrap" in css_declarations(css, ".breadcrumbs ol", "flex-wrap")
    assert "nowrap" in css_declarations(css, ".scenario-navigation > ul", "flex-wrap")
    assert "nowrap" in css_declarations(css, ".scenario-option", "white-space")

    for selector <- [".catalog-sidebar", ".catalog-main", ".canvas-shell"] do
      assert "0" in css_declarations(css, selector, "min-width")
    end

    assert "8px 16px 16px" in css_declarations(css, ".catalog-main", "padding")
    assert "0" in css_declarations(css, ".canvas-shell", "padding")
    assert "4px 12px" in css_declarations(css, ".scenario-option", "padding")
  end

  test "the Canvas status stays accessible without a visible label or loading line" do
    body =
      get(
        build_conn(),
        "#{@root}/book/operator/screen/dispatcher_screen"
      )
      |> html_response(200)

    refute body =~ ~r/<h2[^>]*>\s*Canvas\s*<\/h2>/
    assert body =~ ~s(aria-label="Preview: A failed shipment")

    assert body =~
             ~r/<p\b(?=[^>]*\bid=\"canvas-status\")(?=[^>]*\bclass=\"visually-hidden\")(?=[^>]*\brole=\"status\")(?=[^>]*\baria-live=\"polite\")[^>]*>/

    assert body =~ "Loading screen: A failed shipment…"

    css = File.read!(@shipped_css)
    assert css =~ ~r/\.visually-hidden\s*\{[^}]*clip:\s*rect\(0,\s*0,\s*0,\s*0\)/s

    app_js = File.read!(Path.expand("../priv/static/assets/app.js", __DIR__))
    assert app_js =~ "status.classList.toggle(\"visually-hidden\", state !== \"failed\")"
  end

  test "a source-backed Canvas renders the same cited screen on repeat visits" do
    bodies =
      for _visit <- 1..2 do
        get(build_conn(), @scenario) |> html_response(200)
      end

    [first, second] =
      Enum.map(bodies, fn body ->
        [article | _] = Regex.run(~r/(<article class="operator-content".*?<\/article>)/s, body)
        article
      end)

    assert first == second
  end

  test "an empty source collection keeps the screen citation and names the empty state" do
    scenario = %{
      id: "empty_source",
      title: "No source rows",
      status: "Pending",
      summary: nil,
      facts: [],
      action: [],
      citations: [
        %{
          path: "records/logistify/logistify-records.json",
          section: "Empty source fixture",
          url:
            "https://github.com/szTheory/logistify-brand/blob/#{@commit}/records/logistify/logistify-records.json"
        }
      ]
    }

    html =
      Fablebook.BookLive.render(%{
        live_action: :canvas,
        scenario_result: scenario,
        scenario_id: scenario.id,
        unavailable: false
      })
      |> Phoenix.HTML.Safe.to_iodata()
      |> IO.iodata_to_binary()

    assert html =~ "No details to show yet."
    refute html =~ "records/logistify/logistify-records.json"
    refute html =~ "JSON Pointer"
    assert [citation] = scenario.citations
    assert citation.path == "records/logistify/logistify-records.json"
    assert citation.section == "Empty source fixture"
    refute html =~ "Illustrative"
  end

  test "scenario fact collections preserve zero, one, and many long rows" do
    long_label = String.duplicate("Shipment identity ", 16)
    long_id = "LGX" <> String.duplicate("X", 160)

    collections = [
      [],
      [%{label: long_label, value: long_id}],
      [
        %{label: "Route", value: "Hamburg to Lyon"},
        %{label: "Status", value: "Reassigned"},
        %{label: "Shipment", value: long_id}
      ]
    ]

    rendered =
      for facts <- collections do
        html =
          Fablebook.BookLive.render(%{
            live_action: :canvas,
            scenario_result: %{
              id: "row-counts",
              title: "A source-grounded screen",
              status: "Pending",
              summary: nil,
              facts: facts,
              action: []
            },
            scenario_id: "row-counts",
            unavailable: false
          })
          |> Phoenix.HTML.Safe.to_iodata()
          |> IO.iodata_to_binary()

        assert length(Regex.scan(~r/<dt>/, html)) == length(facts)
        assert length(Regex.scan(~r/<dd>/, html)) == length(facts)

        if facts == [] do
          refute html =~ "<dl class=\"record-facts\">"
          assert html =~ "No details to show yet."
        else
          assert html =~ "<dl class=\"record-facts\">"
          refute html =~ "No details to show yet."
        end

        html
      end

    assert Enum.at(rendered, 1) =~ long_label
    assert Enum.at(rendered, 1) =~ long_id
    assert Enum.at(rendered, 2) =~ long_id

    css = File.read!(@app_css)
    assert css =~ ~r/\.operator-preview\s*\{[^}]*overflow-wrap:\s*anywhere/s
    assert css =~ ~r/\.record-facts dd\s*\{[^}]*overflow-wrap:\s*anywhere/s
  end

  test "the Story-route Journey lists its authored Screen states and renders no steps" do
    route = "#{@book_path}/journey/dispatcher_recovery"
    body = get(build_conn(), route) |> html_response(200)

    assert body =~ ~s(class="journey-view")
    assert body =~ "<h1>Dispatcher recovery</h1>"
    assert body =~ ~s(<h2 id="journey-scenarios-heading">Available states</h2>)
    assert length(Regex.scan(~r{class="journey-scenario-card"}, body)) == 2

    assert body =~ ~s(href="#{@book_path}/journey/dispatcher_recovery?scenario=failed_shipment")
    assert body =~ ~s(href="#{@book_path}/journey/dispatcher_recovery?scenario=bulk_reassignment")
    refute body =~ ~r{id="journey-step-}
    refute body =~ ~r{class="journey-step-frame"}
    refute body =~ "Screen preview not available."
    refute body =~ ~s(class="screen-states")
  end

  test "the chrome ships a dark theme that keeps ink legible on its surface" do
    css = File.read!(@shipped_css)

    [_, dark] =
      Regex.run(~r/html\[data-fablebook-theme="dark"\] \.ui-catalog \{(.*?)\n\}/s, css)

    assert css =~ ~r/@media \(prefers-color-scheme: dark\)/
    assert dark =~ "color-scheme: dark;"

    ink = Regex.run(~r/--fb-ink:\s*(#[0-9a-f]{6});/, dark) |> List.last()
    surface = Regex.run(~r/--fb-surface:\s*(#[0-9a-f]{6});/, dark) |> List.last()
    line = Regex.run(~r/--fb-line:\s*(#[0-9a-f]{6});/, dark) |> List.last()

    assert contrast_ratio(ink, surface) >= 4.5
    assert contrast_ratio(line, surface) >= 1.5
  end

  test "a dark system preference never overrides an explicit Light choice" do
    css = File.read!(@shipped_css)

    [_, fallback] =
      Regex.run(~r/@media \(prefers-color-scheme: dark\) \{(.*?)\n\}/s, css)

    [_, selectors] = Regex.run(~r/\A(.*?)\{/s, fallback)

    selectors =
      selectors
      |> String.split(",")
      |> Enum.map(&String.trim/1)
      |> Enum.reject(&(&1 == ""))

    assert selectors != []

    for selector <- selectors do
      assert selector =~ ~s|html:not([data-fablebook-theme="light"])|,
             "the dark fallback must stand down when Light is chosen, got: #{selector}"
    end
  end

  test "the chrome keyboard opens Controls and the theme picker persists" do
    js = File.read!(Path.expand("../../../priv/static/fablebook.js", __DIR__))

    assert js =~ "FablebookTheme"
    assert js =~ ~s|document.getElementById("scenario-attrs-toggle")|
    assert js =~ ~s(document.documentElement.dataset.fablebookTheme)
    assert js =~ "localStorage.setItem(themeKey"
  end

  test "the appearance picker carries its scheme into the Canvas and the demo apps" do
    js = File.read!(Path.expand("../../../priv/static/fablebook.js", __DIR__))
    css = File.read!(@shipped_css)
    host_css = File.read!(@app_css)

    assert js =~ "contentDocument"
    assert js =~ ~s(frame.contentDocument)
    assert css =~ ~r/html\[data-fablebook-theme="dark"\] \.canvas-document/
    assert host_css =~ ~r/html\[data-fablebook-theme="dark"\] \.lx-board/
    assert host_css =~ ~r/html\[data-fablebook-theme="dark"\] \.lx-driver-screen/
    assert host_css =~ ~r/html\[data-fablebook-theme="light"\] \.lx-board/
  end

  test "the canvas shows the app surface edge to edge inside a hairline frame" do
    css = File.read!(@shipped_css)

    assert css =~ ~r/\.catalog-main\s*\{[^}]*background:\s*var\(--fb-surface\);/s
    assert css =~ ~r/\.canvas-document\s*\{[^}]*background:\s*#fff;/s
    assert css =~ ~r/\.canvas-shell\s*\{[^}]*padding:\s*0;/s
    assert css =~ ~r/\.canvas-shell\s*\{[^}]*overflow:\s*hidden;/s
    assert css =~ ~r{\.journey-link\[aria-current="page"\]::before}
    assert css =~ ~r{\.scenario-link\[aria-current="page"\]::before}

    [_, marker] =
      Regex.run(
        ~r/\.journey-link\[aria-current="page"\]::before,[^{]*\{([^}]*)\}/s,
        css
      )

    assert marker =~ "width: 2px;"
    assert marker =~ "background: var(--fb-ink);"
  end

  test "a Story-route Scenario keeps the parent breadcrumbs and opens its Canvas" do
    body =
      get(
        build_conn(),
        "#{@root}/book/operator/journey/dispatcher_recovery?scenario=bulk_reassignment"
      )
      |> html_response(200)

    [breadcrumbs] =
      Regex.run(~r{<nav[^>]*aria-label="Breadcrumb"[^>]*>(.*?)</nav>}s, body,
        capture: :all_but_first
      )

    assert Regex.match?(
             ~r{<a[^>]*href="#{Regex.escape(@book_path)}\?view=overview"[^>]*>\s*Logistify\s*</a>},
             breadcrumbs
           )

    assert breadcrumbs =~
             ~r{<a[^>]*href="#{Regex.escape(@book_path)}\?view=journeys"[^>]*>Journeys</a>}

    assert breadcrumbs =~ "aria-current=\"page\">Twelve shipments reassigned</h1>"
    assert body =~ ">Twelve shipments reassigned</h1>"
    assert body =~ ~s(src="#{@root}/canvas/operator/dispatcher_recovery/bulk_reassignment")
    refute body =~ ">Story</span>"

    book_body =
      get(build_conn(), "#{@root}/book/operator")
      |> html_response(200)

    assert book_body =~ "src=\"#{@board_scenario}\""
  end

  test "unknown and missing selections show the safe unavailable path" do
    for path <- [
          "#{@root}/book",
          "#{@root}/book/Operator",
          "#{@root}/book/operator/journey/unknown",
          "#{@root}/book/operator/journey/%64ispatcher_recovery",
          "#{@root}/book/operator?scenario=%66ailed_shipment",
          "#{@root}/canvas/operator/dispatcher_recovery/unknown",
          "#{@root}/canvas/operator/dispatcher_recovery/%66ailed_shipment",
          "#{@root}/canvas"
        ] do
      body = get(build_conn(), path) |> html_response(200)

      assert body =~
               "This screen is unavailable in this Book. Choose an available Scenario from the sidebar.",
             "expected the unavailable response for #{path}"

      assert body =~ "Return to Books"
      assert body =~ "href=\"#{@root}\""

      if String.contains?(path, "/canvas/") do
        assert body =~ ~r{<main class="unavailable-page">\s*<section class="unavailable-state"}s
      end
    end
  end

  test "the bulk Scenario shows the reassignment result without source-gap rows" do
    path = "/admin/dev/fablebook/canvas/operator/dispatcher_recovery/bulk_reassignment"
    body = get(build_conn(), path) |> html_response(200)

    assert body =~ "12 selected"
    assert body =~ "12 shipments reassigned."
    assert body =~ "LGX-0417-DE, LGX-0398-FR"
    assert body =~ ~s(data-tone="neutral")
    refute body =~ "Not provided in source"
    refute body =~ "Illustrative"
  end

  test "displayed Scenario facts stay pinned without exposing raw source pointers" do
    manifest = @source_manifest |> File.read!() |> Jason.decode!()
    records = @source_records |> File.read!() |> Jason.decode!()

    manifest_pointers =
      manifest["sources"]
      |> Enum.find(&(&1["path"] == "records/logistify/logistify-records.json"))
      |> Map.fetch!("excerpts")
      |> Map.new(&{&1["citation"], &1})

    {:ok, catalog} = Fablebook.Catalog.build(OperatorHost.Book)

    scenarios =
      for(story <- catalog.stories, scenario <- story.scenarios, do: scenario)
      |> Map.new(&{&1.id, &1})

    for {scenario_id, expected} <- @source_expectations do
      scenario_entry = Map.fetch!(scenarios, scenario_id)
      scenario = apply(scenario_entry.module, scenario_entry.function, [])
      body = get(build_conn(), scenario_path(scenario_id)) |> html_response(200)

      book_body =
        get(
          build_conn(),
          "#{@root}/book/operator/journey/#{scenario_entry.story_id}?scenario=#{scenario_id}"
        )
        |> html_response(200)

      assert scenario_entry.title == expected.title
      assert scenario_entry.description == expected.description
      assert scenario.title == expected.title
      assert scenario.status == expected.status
      assert scenario.summary == expected.summary
      assert Enum.map(scenario.facts, &{&1.label, &1.value}) == expected.facts
      assert scenario.action == expected.actions
      assert body =~ expected.title
      assert body =~ expected.status
      assert body =~ expected.summary
      refute body =~ "records/logistify/logistify-records.json"
      refute body =~ "JSON Pointer"
      assert book_body =~ ~s(title="Logistify — #{expected.title}")
      assert book_body =~ ~s(src="#{scenario_path(scenario_id)}")

      actual_pointers =
        scenario.citations
        |> Enum.map(fn citation ->
          [pointer] =
            Regex.run(~r/JSON Pointer (\/[^ ]+)/, citation.section, capture: :all_but_first)

          pointer
        end)

      assert MapSet.new(actual_pointers) == MapSet.new(expected.pointers)

      for pointer <- expected.pointers do
        excerpt = Map.fetch!(manifest_pointers, "pointer: #{pointer}")
        source_value = resolve_pointer(records, pointer)
        assert source_value != :missing

        excerpt_value = excerpt |> Map.fetch!("base64") |> Base.decode64!() |> Jason.decode!()
        assert excerpt_value == source_value

        assert is_binary(excerpt["claim"]) and excerpt["claim"] != ""
      end

      for {text, pointer} <- expected.text do
        source_value = resolve_pointer(records, pointer)

        assert source_value_matches_display?(text, pointer, source_value, records),
               "#{inspect(text)} is not supported by JSON Pointer #{pointer}"

        assert body =~ text
        assert Enum.member?(actual_pointers, pointer)
      end
    end
  end

  test "the compiled catalog compares route IDs exactly" do
    assert {:ok, catalog} = Fablebook.Catalog.build(OperatorHost.Book)

    assert {:ok, %{function: :failed_shipment}} =
             Fablebook.Catalog.resolve(
               catalog,
               "operator",
               "dispatcher_recovery",
               "failed_shipment"
             )

    assert :error =
             Fablebook.Catalog.resolve(
               catalog,
               "Operator",
               "dispatcher_recovery",
               "failed_shipment"
             )

    assert :error =
             Fablebook.Catalog.resolve(
               catalog,
               "operator",
               "Dispatcher_Recovery",
               "failed_shipment"
             )

    assert :error =
             Fablebook.Catalog.resolve(
               catalog,
               "operator",
               "dispatcher_recovery",
               "failed%5Fshipment"
             )

    assert :error = Fablebook.Catalog.resolve(catalog, "operator", "dispatcher_recovery", "")
  end

  test "Scenario selection carries the Journey when function names repeat" do
    {:ok, socket} =
      Fablebook.BookLive.mount(
        %{},
        %{"book" => OperatorHost.Book.MultiJourneyFixture},
        %Phoenix.LiveView.Socket{}
      )

    socket = Phoenix.Component.assign(socket, :live_action, :journey)

    scenario_uri =
      "http://localhost#{@root}/book/multi_journey_fixture/journey/second_journey?scenario=default"

    {:noreply, selected_socket} =
      Fablebook.BookLive.handle_params(
        %{
          "book_id" => "multi_journey_fixture",
          "story_id" => "second_journey",
          "scenario" => "default"
        },
        scenario_uri,
        socket
      )

    assert selected_socket.assigns.selected_story.id == "second_journey"
    assert selected_socket.assigns.selected_entry.story_id == "second_journey"

    ambiguous_socket = Phoenix.Component.assign(socket, :live_action, :book)

    {:noreply, ambiguous_socket} =
      Fablebook.BookLive.handle_params(
        %{"book_id" => "multi_journey_fixture", "scenario" => "default"},
        "http://localhost#{@root}/book/multi_journey_fixture?scenario=default",
        ambiguous_socket
      )

    assert ambiguous_socket.assigns.unavailable
    assert is_nil(ambiguous_socket.assigns.selected_entry)
  end

  test "the host serves same-origin assets used by the root layout" do
    css_asset = "/admin/dev/fablebook/assets/css-#{Fablebook.Assets.current_hash(:css)}"
    js_asset = "/admin/dev/fablebook/assets/js-#{Fablebook.Assets.current_hash(:js)}"

    for path <- [
          "/assets/app.css",
          "/assets/app.js",
          "/phoenix/phoenix.js",
          "/phoenix_live_view/phoenix_live_view.js",
          css_asset,
          js_asset
        ] do
      conn = get(build_conn(), path)
      assert conn.status == 200
      assert get_resp_header(conn, "content-type") != []
    end

    catalog_conn = get(build_conn(), @root)
    catalog = html_response(catalog_conn, 200)
    [policy] = get_resp_header(catalog_conn, "content-security-policy")
    [_, nonce] = Regex.run(~r/'nonce-([^']+)'/, policy)
    assert catalog =~ css_asset
    assert catalog =~ js_asset
    assert catalog =~ ~s(nonce="#{nonce}")
  end

  test "unknown host paths return a normal local 404" do
    conn =
      build_conn()
      |> Plug.Conn.put_req_header("accept", "text/html")
      |> get("/this-route-does-not-exist")

    assert conn.status == 404
    assert html_response(conn, 404) =~ "Not Found"
    assert conn.resp_body =~ "data-operator-root"
    refute conn.resp_body =~ "data-canvas-document"
  end

  defp resolve_pointer(value, pointer) do
    Enum.reduce(String.split(String.trim_leading(pointer, "/"), "/"), value, fn segment,
                                                                                current ->
      case current do
        map when is_map(map) ->
          Map.get(map, segment, :missing)

        list when is_list(list) ->
          case Integer.parse(segment) do
            {index, ""} -> Enum.at(list, index, :missing)
            _ -> :missing
          end

        _ ->
          :missing
      end
    end)
  end

  defp source_value_matches_display?(text, "/events/2", %{"at" => timestamp}, _records) do
    display_instant(timestamp, timestamp) == text
  end

  defp source_value_matches_display?(
         "Today, 14:00 to 16:00 CET",
         "/shipments/0",
         shipment,
         records
       ) do
    event = resolve_pointer(records, "/events/2")

    display_window(shipment["window"], event["at"]) == "Today, 14:00 to 16:00 CET"
  end

  defp source_value_matches_display?("412 kg", "/shipments/0", shipment, _records) do
    display_weight(shipment["weightKg"]) == "412 kg"
  end

  defp source_value_matches_display?(
         "Twelve shipments reassigned",
         "/cases/8",
         completed_case,
         records
       ) do
    flow = resolve_pointer(records, "/flows/1")
    reassignment = Enum.find(flow["steps"], &(&1["order"] == 4))
    count = get_in(reassignment, ["outcome", "reassignedCount"])

    completed_case["title"] == "Twelve reassigned" and count == 12 and
      String.contains?(completed_case["description"], "#{count} shipments reassigned")
  end

  defp source_value_matches_display?(
         "12 shipments reassigned.",
         "/cases/8",
         completed_case,
         _records
       ) do
    String.contains?(completed_case["description"], "12 shipments reassigned.")
  end

  defp source_value_matches_display?("Assigned", "/flows/1", %{"steps" => steps}, _records) do
    reassignment = Enum.find(steps, &(&1["order"] == 4))

    get_in(reassignment, ["outcome", "shipmentStatus"]) == "Assigned"
  end

  defp source_value_matches_display?(text, _pointer, source_value, _records) do
    source_value_contains?(source_value, text)
  end

  defp source_value_contains?(value, text) when is_binary(value),
    do: value == text or String.contains?(value, text)

  defp source_value_contains?(value, text) when is_map(value),
    do: Enum.any?(Map.values(value), &source_value_contains?(&1, text))

  defp source_value_contains?(value, text) when is_list(value),
    do: Enum.any?(value, &source_value_contains?(&1, text))

  defp source_value_contains?(_value, _text), do: false

  defp display_window(%{"start" => start, "end" => finish}, reference) do
    with {:ok, start} <- parse_instant(start),
         {:ok, finish} <- parse_instant(finish),
         {:ok, reference} <- parse_instant(reference) do
      "#{day_label(start.date, reference.date)}, #{start.time} to #{finish.time} CET"
    end
  end

  defp display_instant(instant, reference) do
    with {:ok, instant} <- parse_instant(instant),
         {:ok, reference} <- parse_instant(reference) do
      "#{day_label(instant.date, reference.date)}, #{instant.time} CET"
    end
  end

  defp display_weight(kilograms) do
    thousands =
      kilograms
      |> Integer.to_string()
      |> String.reverse()
      |> String.replace(~r/(\d{3})(?=\d)/, "\\1,")
      |> String.reverse()

    "#{thousands} kg"
  end

  defp day_label(date, date), do: "Today"
  defp day_label(_date, _reference), do: nil

  defp parse_instant(instant) do
    case Regex.run(~r/\A(\d{4}-\d{2}-\d{2})T(\d{2}:\d{2}):\d{2}\+01:00\z/, instant) do
      [_, date, time] -> {:ok, %{date: date, time: time}}
      _ -> :error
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

  defp css_hex_color(value, css) do
    [color] =
      value
      |> resolve_css_variable(css)
      |> then(&Regex.run(~r/#(?:[0-9a-f]{6}|[0-9a-f]{3})\b/i, &1))

    case String.downcase(color) do
      <<"#", red::binary-size(1), green::binary-size(1), blue::binary-size(1)>> ->
        "##{red}#{red}#{green}#{green}#{blue}#{blue}"

      full_color ->
        full_color
    end
  end

  defp resolve_css_variable(value, css) do
    case Regex.run(~r/var\(\s*(--[a-z-]+)\s*\)/, value) do
      [_, name] ->
        [_, definition] =
          Regex.run(~r/#{Regex.escape(name)}\s*:\s*([^;]+);/, css)

        definition

      nil ->
        value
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

  defp scenario_path(scenario_id),
    do: "/admin/dev/fablebook/canvas/operator/dispatcher_recovery/#{scenario_id}"
end

defmodule OperatorHost.Book.MultiJourneyFixture do
  @moduledoc false

  def __fablebook_book__ do
    %{
      id: "multi_journey_fixture",
      title: "Multi-journey fixture",
      description: "A fixed test Book with repeated Scenario function names.",
      path: "/admin/dev/fablebook",
      story_modules: [
        OperatorHost.Book.MultiJourneyFixture.FirstJourney,
        OperatorHost.Book.MultiJourneyFixture.SecondJourney
      ]
    }
  end
end

defmodule OperatorHost.Book.MultiJourneyFixture.FirstJourney do
  use Fablebook.Story,
    subject: &OperatorHost.Book.MultiJourneyFixture.FirstSubject.render/1,
    tier: :primitive

  @scenario title: "First default", desc: "The default Scenario in the first Journey."
  def default, do: %{id: "first_default", title: "First default"}
end

defmodule OperatorHost.Book.MultiJourneyFixture.SecondJourney do
  use Fablebook.Story,
    subject: &OperatorHost.Book.MultiJourneyFixture.SecondSubject.render/1,
    tier: :primitive

  @scenario title: "Second default", desc: "The default Scenario in the second Journey."
  def default, do: %{id: "second_default", title: "Second default"}
end

defmodule OperatorHost.Book.MultiJourneyFixture.FirstSubject do
  use Phoenix.Component

  attr(:label, :string, default: "First")
  def render(assigns), do: ~H"<span>{@label}</span>"
end

defmodule OperatorHost.Book.MultiJourneyFixture.SecondSubject do
  use Phoenix.Component

  attr(:label, :string, default: "Second")
  def render(assigns), do: ~H"<span>{@label}</span>"
end
