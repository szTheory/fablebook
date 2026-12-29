defmodule OperatorHost.CatalogUITestComponents do
  use Phoenix.Component

  attr(:label, :string, default: "Default candidate")
  def primitive(assigns), do: ~H"<span>{@label}</span>"

  attr(:label, :string, required: true, examples: ["Example candidate"])
  def pattern(assigns), do: ~H"<span>{@label}</span>"

  attr(:label, :string, required: true, values: ["Values candidate"])
  def area(assigns), do: ~H"<span>{@label}</span>"

  attr(:label, :string, required: true)
  def screen(assigns), do: ~H"<span>{@label}</span>"
end

defmodule OperatorHost.CatalogUITestBook do
  def __fablebook_book__ do
    %{
      id: "ui_test",
      title: "Catalog UI test",
      description: "Catalog UI fixtures.",
      path: "/admin/dev/fablebook",
      story_modules: [OperatorHost.CatalogUITestBook.Workflow],
      components: [
        component("primitive", :primitive, :primitive, "Basics"),
        component("pattern", :pattern, :pattern, "Navigation"),
        component("area", :area, :area, "Dispatch"),
        component("screen", :screen, :screen, "Dispatch")
      ]
    }
  end

  defp component(id, function, tier, section) do
    %{
      id: id,
      subject: %{module: OperatorHost.CatalogUITestComponents, function: function, arity: 1},
      tier: tier,
      section: section
    }
  end
end

defmodule OperatorHost.CatalogUITestBook.Workflow do
  use Fablebook.Story,
    subject: &Fablebook.Render.operator_content/1,
    tier: :screen

  @scenario title: "Primary state", desc: "The first authored state.", group: "First group"
  def primary, do: %{attrs: %{label: "Primary"}}

  @scenario title: "Secondary state", desc: "The second authored state.", group: "Second group"
  def secondary, do: %{attrs: %{label: "Secondary"}}
end

defmodule OperatorHost.EmptyComponentsBook do
  def __fablebook_book__ do
    %{
      id: "empty_components",
      title: "Empty components",
      description: "No components.",
      path: "/admin/dev/fablebook",
      story_modules: []
    }
  end
end

defmodule OperatorHost.EmptyJourneyBook do
  def __fablebook_book__ do
    %{
      id: "empty_journey",
      title: "Empty Journey",
      description: "A Journey without Scenarios.",
      path: "/admin/dev/fablebook",
      story_modules: [
        OperatorHost.EmptyJourneyBook.Workflow,
        OperatorHost.EmptyJourneyBook.OtherWorkflow
      ]
    }
  end
end

defmodule OperatorHost.EmptyJourneyBook.Workflow do
  use Fablebook.Story,
    subject: &Fablebook.Render.operator_content/1,
    tier: :screen
end

defmodule OperatorHost.EmptyJourneyBook.OtherWorkflow do
  use Fablebook.Story,
    subject: &Fablebook.Render.operator_content/1,
    tier: :screen
end

defmodule OperatorHost.CatalogUIFallbackComponent do
  use Phoenix.Component

  attr(:tone, :string, default: "Neutral")
  def badge(assigns), do: ~H"<span data-tone={@tone}>{@tone}</span>"
end

defmodule OperatorHost.CatalogUIFallbackSubject do
  def __components__ do
    if Application.get_env(:operator_host, :catalog_ui_reflection_failure, false) do
      raise "injected component metadata failure"
    end

    OperatorHost.CatalogUIFallbackComponent.__components__()
  end

  def badge(assigns), do: OperatorHost.CatalogUIFallbackComponent.badge(assigns)
end

defmodule OperatorHost.CatalogUIFallbackBook do
  def __fablebook_book__ do
    %{
      id: "fallback_test",
      title: "Fallback test",
      description: "Fallback controls are isolated to one component.",
      path: "/admin/dev/fablebook",
      story_modules: [],
      components: [
        %{
          id: "status_badge",
          subject: %{module: OperatorHost.CatalogUIFallbackSubject, function: :badge, arity: 1},
          tier: :primitive,
          section: "Status",
          fallback: %{
            controls: [
              %{
                name: :tone,
                label: "Status badge tone",
                type: :select,
                values: ["Neutral", "Warning"]
              }
            ]
          }
        },
        %{
          id: "normal_primitive",
          subject: %{module: OperatorHost.CatalogUITestComponents, function: :primitive, arity: 1},
          tier: :primitive,
          section: "Status"
        }
      ]
    }
  end
end

defmodule OperatorHost.CatalogUIFallbackLive do
  use Phoenix.LiveView

  @impl Phoenix.LiveView
  def mount(params, session, socket) do
    {:ok, socket} = Fablebook.BookLive.mount(params, session, socket)
    socket = Phoenix.Component.assign(socket, :live_action, :catalog)

    {:noreply, socket} =
      Fablebook.BookLive.handle_params(%{}, "http://localhost/admin/dev/fablebook", socket)

    {:ok, socket}
  end

  @impl Phoenix.LiveView
  def handle_event(event, params, socket),
    do: Fablebook.BookLive.handle_event(event, params, socket)

  @impl Phoenix.LiveView
  def render(assigns), do: Fablebook.BookLive.render(assigns)
end

defmodule OperatorHost.CatalogUINoFallbackBook do
  def __fablebook_book__ do
    %{
      id: "no_fallback_test",
      title: "No fallback test",
      description: "No manual fallback is declared.",
      path: "/admin/dev/fablebook",
      story_modules: [],
      components: [
        %{
          id: "status_badge",
          subject: %{module: OperatorHost.CatalogUIFallbackComponent, function: :badge, arity: 1},
          tier: :primitive,
          section: "Status"
        }
      ]
    }
  end
end

defmodule OperatorHost.CatalogUIEmptyFallbackBook do
  def __fablebook_book__ do
    %{
      id: "empty_fallback_test",
      title: "Empty fallback test",
      description: "A control with no candidates.",
      path: "/admin/dev/fablebook",
      story_modules: [],
      components: [
        %{
          id: "status_badge",
          subject: %{module: OperatorHost.CatalogUIFallbackComponent, function: :badge, arity: 1},
          tier: :primitive,
          section: "Status",
          fallback: %{
            controls: [%{name: :tone, label: "Status badge tone", type: :select, values: []}]
          }
        }
      ]
    }
  end
end

defmodule OperatorHost.CatalogUIIdCollisionBook do
  def __fablebook_book__ do
    fallback = fn control_name, label ->
      %{
        controls: [
          %{name: control_name, label: label, type: :select, values: ["Neutral", "Warning"]}
        ]
      }
    end

    %{
      id: "id_collision_test",
      title: "Identifier collision test",
      description: "Distinct control pairs must produce distinct HTML IDs.",
      path: "/admin/dev/fablebook",
      story_modules: [],
      components: [
        %{
          id: "status-badge",
          subject: %{module: OperatorHost.CatalogUIFallbackSubject, function: :badge, arity: 1},
          tier: :primitive,
          section: "Status",
          fallback: fallback.(:tone, "Tone")
        },
        %{
          id: "status",
          subject: %{module: OperatorHost.CatalogUIFallbackSubject, function: :badge, arity: 1},
          tier: :primitive,
          section: "Status",
          fallback: fallback.(:"badge-tone", "Badge tone")
        }
      ]
    }
  end
end

defmodule OperatorHost.CatalogUITest do
  use ExUnit.Case, async: false
  import Phoenix.ConnTest
  import Phoenix.LiveViewTest

  alias Fablebook.{Catalog, CatalogComponents}

  @patch_guard_ms 30_000
  @endpoint OperatorHost.Endpoint
  @root "/admin/dev/fablebook"
  @book_path "/admin/dev/fablebook/book/operator"

  def handle_catalog_ui_event(event, _measurements, metadata, owner) do
    send(owner, {:catalog_ui_event, self(), event, metadata.build_id})
  end

  test "the real operator Book leads with Journeys and keeps the first Scenario and Canvas" do
    body = get(build_conn(), @root) |> html_response(200)

    assert body =~ ~s(aria-controls="catalog-navigation" aria-expanded="false")

    assert body =~
             ~s(<nav id="catalog-navigation" class="book-tree" aria-labelledby="catalog-book-title">)

    refute body =~ ~s(class="tree-kind")
    refute body =~ "<details"
    assert body =~ "Dispatcher"
    assert body =~ ">Screens</h2>"
    assert body =~ "Board"
    assert index(body, ~s(id="journeys-heading")) < index(body, ">Screens</h2>")

    assert index(body, "<h1") <
             index(
               body,
               ~s(<h2 id="scenario-navigation-heading" class="scenario-navigation-label visually-hidden">)
             )

    assert index(
             body,
             ~s(<h2 id="scenario-navigation-heading" class="scenario-navigation-label visually-hidden">)
           ) <
             index(body, ~s(class="scenario-option-group visually-hidden">Board</h3>))

    refute body =~ ~s(<h3 class="scenario-group-heading">Exceptions</h3>)
    assert body =~ ~s(class="scenario-option-group visually-hidden">Board</h3>)
    assert body =~ "href=\"#{@book_path}?view=overview\""
    assert body =~ "href=\"#{@book_path}/journey/dispatch_board?scenario=dispatch_board\""
    assert body =~ "src=\"#{@root}/canvas/operator/dispatch_board/dispatch_board\""
    assert body =~ "aria-current=\"page\""
    refute body =~ "role=\"tree\""

    assert body =~
             ~r{<a[^>]*href="#{@book_path}/screen/dispatcher_screen"[^>]*>\s*Dispatcher\b}
  end

  test "the sidebar carries the appearance picker for system, light and dark" do
    body = get(build_conn(), @root) |> html_response(200)

    assert body =~ ~s(id="catalog-appearance")
    assert body =~ ~s(phx-hook="FablebookTheme")
    assert body =~ ~s(aria-labelledby="catalog-appearance-label")
    assert body =~ ">Appearance</p>"

    for value <- ["system", "light", "dark"] do
      assert body =~ ~s(data-theme-value="#{value}")
      assert body =~ ~r/data-theme-value="#{value}"[^>]*>\s*<svg/
    end

    assert length(Regex.scan(~r/data-theme-value="/, body)) == 3
  end

  test "the Book's own views carry no breadcrumb" do
    for view <- ["overview", "journeys", "foundations"] do
      body = get(build_conn(), "#{@book_path}?view=#{view}") |> html_response(200)
      refute body =~ ~s(aria-label="Breadcrumb"), "#{view} still renders a breadcrumb"
    end
  end

  test "every screen is a flat leaf under the Screens group" do
    body = get(build_conn(), @root) |> html_response(200)

    refute body =~ "<h3>Dispatcher console</h3>"
    refute body =~ "<h3>Board</h3>"
    refute body =~ "<h3>Dispatcher</h3>"

    overview =
      render_live_state(
        OperatorHost.Book,
        :book,
        %{"book_id" => "operator", "view" => "overview"},
        "http://localhost#{@book_path}?view=overview"
      )

    [navigation] = Regex.run(~r{<nav id="catalog-navigation".*?</nav>}s, overview)
    refute navigation =~ "<h3>Dispatcher console</h3>"
    refute navigation =~ "<h3>Dispatcher</h3>"
  end

  test "the catalog presents plural tiers high-to-low and declared Unstoried candidates" do
    assert {:ok, catalog} = Catalog.build(OperatorHost.CatalogUITestBook)
    html = render_components(catalog)

    assert index(html, ">Screens<") < index(html, ">Areas<")
    assert index(html, ">Areas<") < index(html, ">Patterns<")
    assert index(html, ">Patterns<") < index(html, ">Primitives<")

    overview = render_component_overview(catalog)
    assert index(overview, ">Screens<") < index(overview, ">Areas<")
    assert index(overview, ">Areas<") < index(overview, ">Patterns<")
    assert index(overview, ">Patterns<") < index(overview, ">Primitives<")
    assert html =~ "Default candidate"
    assert html =~ "Example candidate"
    assert html =~ "Values candidate"
    assert html =~ "Needs a story."
    refute html =~ "<a "
    refute html =~ "<input"
    refute html =~ "<select"
  end

  test "a Book without component declarations gets the exact empty Components state" do
    assert {:ok, catalog} = Catalog.build(OperatorHost.EmptyComponentsBook)
    html = render_components(catalog)

    assert html =~ "No components are listed for this Book."
    assert html =~ "Add components to the Book's components list to browse them here."

    assert html =~
             ~s(<h2 class="components-empty-heading">No components are listed for this Book.</h2>)

    refute html =~ "<h2>Screens</h2>"
    refute html =~ "<h2>Areas</h3>"
    refute html =~ "<h2>Patterns</h3>"
    refute html =~ "<h2>Primitives</h3>"
  end

  test "Book folder links open the matching overview while default and leaf routes stay stable" do
    overview_uri = "http://localhost#{@book_path}?view=overview"

    overview =
      render_live_state(
        OperatorHost.Book,
        :book,
        %{"book_id" => "operator", "view" => "overview"},
        overview_uri
      )

    default =
      render_live_state(
        OperatorHost.Book,
        :book,
        %{"book_id" => "operator"},
        "http://localhost#{@book_path}"
      )

    scenario =
      render_live_state(
        OperatorHost.Book,
        :book,
        %{"book_id" => "operator", "scenario" => "failed_shipment"},
        "http://localhost#{@book_path}?scenario=failed_shipment"
      )

    overview_content =
      String.split(overview, ~s(<section class="book-view">), parts: 2) |> List.last()

    assert overview =~ ~s(<h1>Logistify</h1>)
    assert overview =~ ~s(aria-current="page")
    assert index(overview_content, ">Journeys</h2>") < index(overview_content, ">Screens</h2>")
    refute overview_content =~ ">Areas</h2>"
    refute overview_content =~ ">Patterns</h2>"
    refute overview_content =~ ">Primitives</h2>"
    assert overview =~ "href=\"#{@book_path}/journeys/dispatcher-recovery\""
    assert overview =~ "href=\"#{@book_path}/screen/dispatcher_screen\""

    refute overview =~ "data-canvas-frame"

    assert default =~ "src=\"#{@root}/canvas/operator/dispatch_board/dispatch_board\""
    assert scenario =~ "src=\"#{@root}/canvas/operator/dispatcher_recovery/failed_shipment\""
  end

  test "zero-Scenario Books and Journeys have distinct empty states on their canonical routes" do
    root =
      render_live_state(
        OperatorHost.EmptyComponentsBook,
        :catalog,
        %{},
        "http://localhost#{@root}"
      )

    book =
      render_live_state(
        OperatorHost.EmptyComponentsBook,
        :book,
        %{"book_id" => "empty_components"},
        "http://localhost#{@root}/book/empty_components"
      )

    journey =
      render_live_state(
        OperatorHost.EmptyJourneyBook,
        :journey,
        %{"book_id" => "empty_journey", "story_id" => "workflow"},
        "http://localhost#{@root}/book/empty_journey/journey/workflow"
      )

    for html <- [root, book] do
      assert html =~ "No Scenarios in this Book yet."
      assert html =~ "Explore this Book’s navigation, or add a Scenario to a Story."
      assert html =~ "Browse"
      assert html =~ "No components are listed for this Book."
      refute html =~ "data-canvas-frame"
    end

    assert journey =~ "No Scenarios are declared for this Journey."
    assert journey =~ "Add a Scenario function to the compiled Story to list it here."
    refute journey =~ "data-canvas-frame"
  end

  test "reflection failures expose only declared fallback controls and socket-local previews" do
    reader = &reflection_failure_reader/1
    assert {:ok, catalog} = Catalog.build(OperatorHost.CatalogUIFallbackBook, reader)

    [faulty, normal] = catalog.components
    assert faulty.status == :reflection_failed_with_fallback
    assert normal.status == :normal

    html = render_components(catalog)

    assert html =~
             "Component metadata could not be read. Manual controls are shown for this component."

    assert html =~ "Status badge tone"
    assert html =~ "name=\"option\""
    assert html =~ "data-tone=\"Neutral\""
    assert length(Regex.scan(~r/class="component-reflection-error"/, html)) == 1

    first_socket = preview_socket(catalog)
    second_socket = preview_socket(catalog)

    {:noreply, selected_socket} =
      Fablebook.BookLive.handle_event(
        "catalog_component_preview",
        %{"component" => "status_badge", "control" => "tone", "option" => "1"},
        first_socket
      )

    preview_html = render_components(catalog, selected_socket.assigns.component_previews)
    assert preview_html =~ "data-tone=\"Warning\""
    refute preview_html =~ "<select name=\"tone\""
    assert second_socket.assigns.component_previews == %{}

    for forged <- [
          %{"component" => "unknown", "control" => "tone", "option" => "1"},
          %{"component" => "status_badge", "control" => "unknown", "option" => "1"},
          %{"component" => "status_badge", "control" => "tone", "option" => "8"},
          %{"component" => "status_badge", "control" => "tone", "option" => "01"},
          %{"component" => "normal_primitive", "control" => "label", "option" => "0"}
        ] do
      {:noreply, unchanged} =
        Fablebook.BookLive.handle_event("catalog_component_preview", forged, selected_socket)

      assert unchanged.assigns.component_previews == selected_socket.assigns.component_previews
    end

    {:ok, membership} = Catalog.membership(OperatorHost.CatalogUIFallbackBook)

    recovery_socket =
      selected_socket
      |> Phoenix.Component.assign(:book_module, OperatorHost.CatalogUIFallbackBook)
      |> Phoenix.Component.assign(:live_action, :catalog)
      |> Phoenix.Component.assign(:current_params, %{})
      |> Phoenix.Component.assign(:current_uri, "http://localhost#{@root}")

    {:noreply, recovered} =
      Fablebook.BookLive.handle_info(
        {:fablebook_catalog_reloaded, OperatorHost.CatalogUIFallbackBook, membership},
        recovery_socket
      )

    assert recovered.assigns.component_previews == %{}
    assert Enum.all?(recovered.assigns.catalog.components, &(&1.status == :normal))

    {:noreply, stale_preview} =
      Fablebook.BookLive.handle_event(
        "catalog_component_preview",
        %{"component" => "status_badge", "control" => "tone", "option" => "1"},
        recovered
      )

    assert stale_preview.assigns.component_previews == %{}

    {:ok, no_fallback} = Catalog.build(OperatorHost.CatalogUINoFallbackBook, reader)
    no_fallback_html = render_components(no_fallback)

    assert no_fallback_html =~
             "Component metadata could not be read, and this Book has no fallback declaration for manual controls."

    refute no_fallback_html =~ "<select"

    {:ok, empty_fallback} = Catalog.build(OperatorHost.CatalogUIEmptyFallbackBook, reader)
    empty_fallback_html = render_components(empty_fallback)
    assert empty_fallback_html =~ "No declared values are available for this preview."
    refute empty_fallback_html =~ "<select"
  end

  test "a connected fallback form updates only its LiveView preview" do
    Application.put_env(:operator_host, :catalog_ui_reflection_failure, true)
    on_exit(fn -> Application.delete_env(:operator_host, :catalog_ui_reflection_failure) end)

    handler_id = "operator-catalog-ui-test-#{System.unique_integer([:positive])}"

    assert :ok =
             :telemetry.attach_many(
               handler_id,
               Fablebook.Telemetry.events(),
               &__MODULE__.handle_catalog_ui_event/4,
               self()
             )

    on_exit(fn -> :telemetry.detach(handler_id) end)

    session = %{"book" => OperatorHost.CatalogUIFallbackBook}

    {:ok, first_view, initial_html} =
      build_conn()
      |> live_isolated(OperatorHost.CatalogUIFallbackLive, session: session)

    {:ok, second_view, second_html} =
      build_conn()
      |> live_isolated(OperatorHost.CatalogUIFallbackLive, session: session)

    assert initial_html =~ "data-tone=\"Neutral\""
    assert second_html =~ "data-tone=\"Neutral\""
    refute initial_html =~ "data-scenario-inspector"
    refute initial_html =~ ~s{form[phx-change="scenario_control"]}

    first_build_id = assert_catalog_ui_lifecycle(first_view.pid)
    second_build_id = assert_catalog_ui_lifecycle(second_view.pid)
    refute first_view.pid == second_view.pid
    refute first_build_id == second_build_id

    updated_html =
      first_view
      |> element(
        ~s{form[phx-change="catalog_component_preview"][phx-value-component="status_badge"]}
      )
      |> render_change(%{"_target" => ["option"], "option" => "1"})

    assert updated_html =~ "data-tone=\"Warning\""
    refute updated_html =~ "data-tone=\"Neutral\""
    assert render(second_view) =~ "data-tone=\"Neutral\""
    refute render(second_view) =~ "data-tone=\"Warning\""
    first_pid = first_view.pid
    second_pid = second_view.pid
    refute_receive {:catalog_ui_event, ^first_pid, _, _}, 0
    refute_receive {:catalog_ui_event, ^second_pid, _, _}, 0
  end

  test "fallback control identifiers remain unique across valid component and control names" do
    assert {:ok, catalog} =
             Catalog.build(OperatorHost.CatalogUIIdCollisionBook, &reflection_failure_reader/1)

    html = render_components(catalog)

    ids =
      Regex.scan(~r/<(?:form|select)[^>]*\bid="([^"]+)"/, html, capture: :all_but_first)
      |> List.flatten()

    assert length(ids) == 4
    assert length(Enum.uniq(ids)) == 4
  end

  test "Scenario groups add headings without changing the stable Scenario URL" do
    assert {:ok, catalog} = Catalog.build(OperatorHost.CatalogUITestBook)
    story = hd(catalog.stories)
    assert Enum.map(story.scenarios, & &1.id) == ["primary", "secondary"]
    assert Enum.map(story.scenario_groups, &elem(&1, 0)) == ["First group", "Second group"]

    {:ok, _view, html} = build_conn() |> get(@root) |> live()
    assert html =~ ~s(class="scenario-option-group visually-hidden">Board</h3>)

    board_path =
      "#{@book_path}/journey/dispatch_board?scenario=dispatch_board"

    assert html =~ "href=\"#{board_path}\""
  end

  test "the viewport control offers only the viewports a Story supports" do
    driver =
      get(
        build_conn(),
        "#{@book_path}/screen/driver_app?scenario=driver_next_stop"
      )
      |> html_response(200)

    driver_doc = LazyHTML.from_document(driver)
    assert devices(driver_doc, ".view-controls") == ["phone"]
    assert driver =~ ~s(data-viewport="phone")
    assert Enum.count(LazyHTML.query(driver_doc, "button[data-scenario-step=previous][disabled]")) == 1
    assert Enum.count(LazyHTML.query(driver_doc, "a[data-scenario-step=next]")) == 1

    board =
      get(build_conn(), "#{@book_path}/screen/dispatch_board?scenario=dispatch_board")
      |> html_response(200)
      |> LazyHTML.from_document()

    assert devices(board, ".view-controls") == ["tablet", "laptop", "fill"]
    assert Enum.count(LazyHTML.query(board, ".view-control[aria-current=true] [data-device=fill]")) == 1
  end

  test "sidebar icons reflect supported devices and breadcrumbs show only the path" do
    doc = get(build_conn(), @root) |> html_response(200) |> LazyHTML.from_document()

    assert devices(doc, "[data-component=driver_app]") == ["phone"]
    assert devices(doc, "[data-component=dispatcher_screen]") == ["tablet", "laptop"]
    assert devices(doc, "[data-component=dispatch_board]") == ["tablet", "laptop"]
    assert devices(doc, ".journey-link") == ["phone", "tablet", "laptop"]

    for id <- ["driver_app", "dispatcher_screen"] do
      screen = get(build_conn(), "#{@book_path}/screen/#{id}") |> html_response(200)
      refute screen =~ "platform-marker"
    end
  end

  defp devices(doc, selector) do
    doc
    |> LazyHTML.query("#{selector} [data-device]")
    |> LazyHTML.attribute("data-device")
  end

  test "the Dispatcher Screen opens its Canvas and switches Scenarios within Screens" do
    screen_path = "#{@book_path}/screen/dispatcher_screen"

    for {screen_uri, scenario_id} <- [
          {screen_path, "failed_shipment"},
          {screen_path <> "?scenario=bulk_reassignment", "bulk_reassignment"}
        ] do
      screen_html = get(build_conn(), screen_uri) |> html_response(200)
      canvas_uri = "#{@root}/canvas/operator/dispatcher_recovery/#{scenario_id}"
      canvas_html = get(build_conn(), canvas_uri) |> html_response(200)

      assert length(Regex.scan(~r/<iframe\b/, screen_html)) == 1
      assert screen_html =~ "src=\"#{canvas_uri}\""
      assert canvas_html =~ "id=\"canvas-screen\""
      assert canvas_html =~ "data-screen=\"#{scenario_id}\""
      assert canvas_html =~ "data-render-mode=\"attrs_slots\""
    end

    {:ok, view, _html} = live(build_conn(), @book_path)

    view |> element(".component-entry a", "Dispatcher") |> render_click()
    assert_patch(view, screen_path, @patch_guard_ms)
    assert has_element?(view, "h1", "Dispatcher")
    assert has_element?(view, ".breadcrumbs [aria-current=page]", "Dispatcher")
    refute has_element?(view, ".breadcrumbs", "Logistify")
    assert has_element?(view, ".component-entry [aria-current=page]", "Dispatcher")
    refute has_element?(view, ".journey-list [aria-current=page]")
    refute has_element?(view, ".screen-heading > .screen-description")
    assert has_element?(view, ".screen-states h2", "Screen states")
    assert has_element?(view, ".screen-state-option[aria-current=page]", "A failed shipment")

    assert has_element?(
             view,
             ".screen-state-option",
             "A failed driver stop reaches the dispatcher"
           )

    assert has_element?(
             view,
             ".screen-state-option",
             "The dispatcher sees the bulk reassignment result"
           )

    assert has_element?(view, "iframe[data-screen=failed_shipment]")
    assert length(Regex.scan(~r/<iframe\b/, render(view))) == 1

    view |> element(".screen-state-option", "Twelve shipments reassigned") |> render_click()
    assert_patch(view, screen_path <> "?scenario=bulk_reassignment", @patch_guard_ms)
    assert has_element?(view, "h1", "Dispatcher")

    assert has_element?(
             view,
             ".screen-state-option[aria-current=page]",
             "Twelve shipments reassigned"
           )

    assert has_element?(view, "iframe[data-screen=bulk_reassignment]")
    assert length(Regex.scan(~r/<iframe\b/, render(view))) == 1
    refute render(view) =~ "data-screen=\"failed_shipment\""

    for uri <- [screen_path <> "?scenario=missing", "#{@book_path}/screen/unknown"] do
      assert get(build_conn(), uri) |> html_response(200) =~ "Screen unavailable"
    end
  end

  describe "Foundations view" do
    test "the route renders the palette from the catalog canon" do
      html = get(build_conn(), "#{@book_path}?view=foundations") |> html_response(200)

      assert html =~ ~s(<h1>Design system</h1>)
      assert html =~ "Logistify — Design system"
      refute html =~ "The tokens and contrast pairs this Book renders with."

      assert captures(html, ~r/class="foundations-gamut" data-scheme="([^"]+)"/) ==
               ["light", "dark"]

      assert captures(html, ~r/<li>[^<,]+, (\d+)%, #[0-9A-F]{6}<\/li>/) ==
               ~w(58 24 10 4 4 60 24 8 4 4)

      assert captures(html, ~r/class="foundations-gamut-share"[^>]*>\s*(\d+)%\s*<\/text>/) ==
               ~w(58 24 60 24)

      refute html =~ "foundations-gamut-legend"
      refute html =~ "About 58% of a light screen"

      tokens = captures(html, ~r/data-token="([^"]+)"/)
      assert length(tokens) == 34
      assert Enum.uniq(tokens) == tokens

      assert subheadings(html) == ["Supporting colors", "Status", "Spacing", "Corners", "Motion"]

      assert captures(html, ~r/<svg class="foundations-chip"[^>]*aria-label="([^"]+)"/) ==
               for(
                 scheme <- ["light", "dark"],
                 status <- ["Delivered", "Delayed", "Failed", "In transit"],
                 do: "#{status}, #{scheme}"
               )

      assert html =~ "#F0501E light · #FF6A3D dark"
      assert html =~ "<dt>color.status.delivered.text-light</dt>"
      assert html =~ "Orange is artwork, never a status."
      assert length(Regex.scan(~r/class="foundations-type-specimen"/, html)) == 6
      assert html =~ "Archivo for text; Red Hat Mono for codes."

      assert item_texts(html, "foundations-space-bar") ==
               ["Space 1 4px", "Space 2 8px", "Space 3 12px", "Space 4 16px"]

      assert captures(html, ~r/<rect width="([^"]+)" height="24" fill="currentColor"/) ==
               ~w(4px 8px 12px 16px)

      assert captures(html, ~r/<p class="foundations-space-rest">\s*([^<]+?)\s*<\/p>/) ==
               ["20px · 24px · 32px · 40px · 48px · 64px · 80px"]

      assert item_texts(html, "foundations-corner") ==
               ["Console 4px", "Portal 6px", "Driver app 8px"]

      assert captures(html, ~r/<rect width="64" height="64" rx="([^"]+)"/) == ~w(4px 6px 8px)

      assert length(Regex.scan(~r/class="foundations-motion-block"/, html)) == 1
      assert html =~ ~s(<div class="foundations-motion" aria-hidden="true">)

      assert captures(html, ~r/<span class="foundations-motion-live">\s*([^<]+?)\s*<\/span>/) ==
               ["200 ms · cubic-bezier(0.2, 0.7, 0.3, 1) — appears and arrives"]

      assert html =~
               ~s(<span class="foundations-motion-still">Reduced motion: shown at rest.</span>)

      assert captures(html, ~r/<p class="foundations-motion-others">\s*([^<]+?)\s*<\/p>/) ==
               ["Press 100 ms · Reveal 150 ms · Bar 250 ms · Exit cubic-bezier(0.4, 0, 1, 1)"]

      refute html =~ "book-overview-collections"
      refute html =~ ~s(id="book-overview-journeys-heading")
    end

    test "an absent color family is omitted" do
      assert {:ok, catalog} = Catalog.build(OperatorHost.Book)

      without = fn prefixes ->
        tokens =
          Map.reject(catalog.canon.tokens, fn {path, _} -> String.starts_with?(path, prefixes) end)

        render_foundations(catalog, %{catalog.canon | tokens: tokens})
      end

      no_status = without.(["color.status."])
      refute no_status =~ "foundations-status-strip"
      refute no_status =~ ~r/<h3 class="foundations-subheading">\s*Status/
      assert no_status =~ "Supporting colors"

      no_supporting = without.(["color.secondary.", "color.signal."])
      refute no_supporting =~ "Supporting colors"
      refute no_supporting =~ "foundations-supporting"
      refute no_supporting =~ "Orange is artwork, never a status."
      assert no_supporting =~ "foundations-status-strip"
    end

    test "a scale group renders only when the canon declares its tokens" do
      assert {:ok, catalog} = Catalog.build(OperatorHost.Book)

      without = fn prefix ->
        tokens =
          Map.reject(catalog.canon.tokens, fn {path, _} -> String.starts_with?(path, prefix) end)

        render_foundations(catalog, %{
          catalog.canon
          | tokens: tokens,
            scheme: %{catalog.canon.scheme | schemes: %{"light" => %{}, "dark" => %{}}}
        })
      end

      no_corners = without.("dimension.radius.")
      assert "Spacing" in subheadings(no_corners)
      refute "Corners" in subheadings(no_corners)
      assert item_texts(no_corners, "foundations-space-bar") == []

      assert no_corners =~
               "4px · 8px · 12px · 16px · 20px · 24px · 32px · 40px · 48px · 64px · 80px"

      no_spacing = without.("dimension.space.")
      refute "Spacing" in subheadings(no_spacing)
      assert "Corners" in subheadings(no_spacing)
      refute no_spacing =~ "foundations-scale-role"
    end

    test "the sidebar link appears only with a canon and marks the current view" do
      html = get(build_conn(), "#{@book_path}?view=foundations") |> html_response(200)

      assert html =~
               ~r/<a[^>]*href="[^"]*view=foundations"[^>]*aria-current="page"[^>]*>\s*Foundations\s*<\/a>/

      overview = get(build_conn(), "#{@book_path}?view=overview") |> html_response(200)
      assert overview =~ ~s(href="#{@book_path}?view=foundations")
      refute overview =~ ~r/<a[^>]*view=foundations[^>]*aria-current="page"/
    end

    test "the component carries no inline style and no LiveView binding" do
      assert {:ok, catalog} = Catalog.build(OperatorHost.Book)
      html = render_foundations(catalog)

      refute html =~ ~r/\bstyle\s*=/
      refute html =~ ~r/\sphx-/
      assert html =~ "foundations-gamut-band"
    end

    test "the chrome stylesheets carry no Signal hex" do
      for path <- [
            Path.expand("../../../assets/css/fablebook.css", __DIR__),
            Path.expand("../../../priv/static/fablebook.css", __DIR__)
          ] do
        css = File.read!(path)
        refute css =~ ~r/#f0501e/i
        refute css =~ ~r/#ff6a3d/i
      end
    end
  end

  describe "Foundations sections" do
    test "the design system shows visual examples and the brand notice without source bookkeeping" do
      html = get(build_conn(), "#{@book_path}?view=foundations") |> html_response(200)

      order = [
        "foundations-palette",
        "foundations-type",
        "foundations-scale",
        "foundations-lookbook",
        "foundations-contrast"
      ]

      positions =
        Enum.map(order, &index(html, ~s(id="#{&1}"))) ++
          [index(html, ~s(class="foundations-notice"))]

      assert positions == Enum.sort(positions)

      rows = captures(html, ~r/<li class="foundations-type-row">(.*?)<\/li>/s)
      assert length(rows) == 6

      for row <- rows do
        assert index(row, "foundations-type-specimen") < index(row, "foundations-type-name")
      end

      assert length(Regex.scan(~r/class="foundations-contrast-row"/, html)) == 8
      assert length(item_texts(html, "foundations-space-bar")) == 4
      assert length(item_texts(html, "foundations-corner")) == 3

      refute html =~ "Where this Book deliberately differs from the pinned source."
      assert html =~ "4.5:1"
      assert html =~ "3:1"
      refute html =~ "6189eb2f013496644ece948f287d69a6695c1156"
      assert html =~ "Logistify is a fictional brand. The name is not cleared for real-world use."


      refute html =~ ~s(id="foundations-glossary")
      refute html =~ "The tokens and contrast pairs this Book renders with."
      refute html =~ ~s(id="foundations-personas")
      refute html =~ ~s(id="foundations-jobs")
    end

    test "each contrast row states its ratio and a text mark for both schemes" do
      html = get(build_conn(), "#{@book_path}?view=foundations") |> html_response(200)

      assert html =~ "Every declared pair passes its minimum contrast."
      assert contrast_marks(html) == List.duplicate("Pass", 16)

      assert length(
               captures(html, ~r/<span class="foundations-contrast-ratio">\s*(\d+\.\d\d:1)\s*</)
             ) == 16

      assert captures(html, ~r/class="foundations-minimum-word">Minimum<\/span>\s*([\d.]+:1)/) ==
               ~w(4.5:1 4.5:1 4.5:1 4.5:1 3:1 4.5:1 3:1 3:1)

      samples = ~r/<svg class="foundations-contrast-sample" width="48" height="32"/
      assert length(Regex.scan(samples, html)) == 16
    end

    test "a pair below its minimum or without a stated ratio keeps its row" do
      assert {:ok, catalog} = Catalog.build(OperatorHost.Book)

      contrast =
        catalog.canon.contrast
        |> update_in(["body", "light"], &%{&1 | stated: 4.0, ratio: 4.0})
        |> update_in(["link", "dark"], &Map.delete(&1, :stated))

      html = render_foundations(catalog, %{catalog.canon | contrast: contrast})

      assert length(contrast_pairs(html)) == 8
      assert contrast_marks(contrast_row(html, "Body")) == ["Below minimum", "Pass"]
      assert contrast_row(html, "Body") =~ "4.00:1"
      assert contrast_marks(contrast_row(html, "Link")) == ["Pass", "Not stated"]
      assert length(Regex.scan(~r/class="foundations-contrast-ratio"/, html)) == 15
    end

    test "a pair the canon does not report drops only its row" do
      assert {:ok, catalog} = Catalog.build(OperatorHost.Book)
      contrast = Map.delete(catalog.canon.contrast, "hero")
      html = render_foundations(catalog, %{catalog.canon | contrast: contrast})

      assert contrast_pairs(html) ==
               ["Body", "Descriptor", "Caption", "Application copy", "Link", "Focus", "Artwork"]
    end

    test "the look book frames five Scenarios in declaration order on plain Canvas paths" do
      canvas = "#{@root}/canvas/operator"
      phone = "foundations-plate-frame is-phone"
      fill = "foundations-plate-frame"

      frames = [
        {fill, "The dispatch board", "#{canvas}/dispatch_board/dispatch_board"},
        {phone, "The hand-over", "#{canvas}/driver_app/driver_hand_over"},
        {fill, "Empty board", "#{canvas}/dispatch_board/board_empty"},
        {fill, "Loading board", "#{canvas}/dispatch_board/board_loading"},
        {phone, "What happened?", "#{canvas}/driver_app/driver_failed_stop"}
      ]

      html = get(build_conn(), "#{@book_path}?view=foundations") |> html_response(200)
      assert plate_frames(html) == frames

      assert plate_captions(html) == [
               {"Status chips and rows",
                "The dispatch board · Dispatcher console · OperatorHost.Components.DispatchBoard"},
               {"Primary and secondary actions",
                "The hand-over · Driver app · OperatorHost.Components.HandOver"},
               {"Empty state",
                "Empty board · Dispatcher console · OperatorHost.Components.DispatchBoard"},
               {"Loading",
                "Loading board · Dispatcher console · OperatorHost.Components.DispatchBoard"},
               {"Reason choices",
                "What happened? · Driver app · OperatorHost.Components.FailedReason"}
             ]

      {:ok, view, _html} = live(build_conn(), "#{@book_path}?view=foundations")
      assert plate_frames(render(view)) == frames

      for {_, _, src} <- frames do
        assert get(build_conn(), src) |> html_response(200) =~ ~s(id="canvas-screen")
      end
    end

    test "a plate whose Scenario is absent is omitted and the rest render" do
      assert {:ok, catalog} = Catalog.build(OperatorHost.Book)

      plates = [
        {"Gone", "dispatch_board", "board_gone", OperatorHost.Components.DispatchBoard},
        {"Empty state", "dispatch_board", "board_empty", OperatorHost.Components.DispatchBoard},
        {"Wrong Story", "driver_app", "board_empty", OperatorHost.Components.DispatchBoard}
      ]

      html = render_foundations(put_in(catalog.book.look_book, plates))

      assert [{_, "Empty board", "/canvas/dispatch_board/board_empty"}] = plate_frames(html)
      assert [{"Empty state", _}] = plate_captions(html)
      refute html =~ "No Scenarios are available for the look book."
    end

    test "a look book with no resolvable plate shows the empty sentence and no frame" do
      assert {:ok, catalog} = Catalog.build(OperatorHost.Book)
      gone = {"Gone", "dispatch_board", "board_gone", OperatorHost.Components.DispatchBoard}

      for book <- [
            %{catalog.book | look_book: [gone]},
            %{catalog.book | look_book: []},
            Map.delete(catalog.book, :look_book)
          ] do
        html = render_foundations(%{catalog | book: book})

        assert html =~ "No Scenarios are available for the look book."
        refute html =~ "Each plate is a real Scenario"
        assert plate_frames(html) == []
        refute html =~ ~s(class="foundations-lookbook")
      end
    end

    test "Foundations pages show their own content and keep the sidebar order" do
      language = get(build_conn(), "#{@book_path}?view=language") |> html_response(200)

      assert language =~ ~s(<h1>Domain language</h1>)
      assert language =~ ~s(id="foundations-glossary")
      refute language =~ ">Glossary</h2>"
      refute language =~ "The words this product uses"
      assert length(Regex.scan(~r/class="foundations-glossary-row"/, language)) == 14
      assert length(Regex.scan(~r/class="term-icon"/, language)) == 12
      assert length(Regex.scan(~r/class="glossary-portrait"/, language)) == 2
      assert length(Regex.scan(~r/class="persona-label"/, language)) == 2

      for id <- ["driver", "dispatcher"] do
        assert language =~ ~s(href="#{@book_path}?view=personas#canon-persona-#{id}")
      end
      assert language =~ "Delivery outcomes"
      assert language =~ "Its dispatchers use the Dispatcher console"
      refute language =~ ~s(id="foundations-palette")
      refute language =~ ~s(id="foundations-personas")

      for view <- ["people", "personas"] do
        personas = get(build_conn(), "#{@book_path}?view=#{view}") |> html_response(200)
        assert personas =~ "<h1>Personas</h1>"
        assert personas =~ ~s(id="foundations-personas")
        assert length(Regex.scan(~r/data-kind="persona"/, personas)) == 2
        refute personas =~ ~s(id="foundations-jobs")
        refute personas =~ "Appears in"
      end

      jobs = get(build_conn(), "#{@book_path}?view=jobs") |> html_response(200)
      assert jobs =~ "<h1>Jobs to be done</h1>"
      assert jobs =~ ~s(id="foundations-jobs")
      assert length(Regex.scan(~r/data-kind="job"/, jobs)) == 2
      refute jobs =~ "Appears in"
      refute jobs =~ "See examples"
      assert length(Regex.scan(~r/class="job-flow-status"/, jobs)) == 3
      assert length(Regex.scan(~r/class="term-icon"/, jobs)) == 16
      assert jobs =~ ~s(href="#{@book_path}/journeys/dispatcher-recovery")
      for step <- 1..5 do
        assert jobs =~ ~s(href="#{@book_path}/journeys/dispatcher-recovery#journey-step-#{step}")
      end
      assert jobs =~ ~s(href="#{@book_path}/journey/driver_app?scenario=driver_hand_over")
      assert jobs =~ ~s(href="#{@book_path}?view=personas#canon-persona-driver")
      assert length(Regex.scan(~r/class="job-avatar"/, jobs)) == 2
      refute jobs =~ ~s(id="foundations-personas")

      assert jobs =~ ~r/view=personas".*view=language".*view=jobs"/s
      assert jobs =~ ~r/view=jobs"[^>]*aria-current="page"/
    end

    test "the review status is stated once per view, not chipped on every entry" do
      assert {:ok, catalog} = Catalog.build(OperatorHost.Book)
      html = render_foundations(catalog)

      [_, after_glossary] = String.split(html, ~s(id="foundations-glossary"), parts: 2)
      [glossary, _] = String.split(after_glossary, ~s(id="foundations-personas"), parts: 2)

      assert length(Regex.scan(~r/foundations-provenance/, html)) == 1

      assert html =~
               ~s(<p class="foundations-note foundations-provenance">12 terms taken from the source</p>)

      refute glossary =~ "foundations-status"
      refute card_slice(html, "canon-persona-dispatcher") =~ "foundations-status"
      refute card_slice(html, "canon-job-driver") =~ "foundations-status"
    end

    test "personas show scenarios and jobs list flows without scenario dumps" do
      assert {:ok, catalog} = Catalog.build(OperatorHost.Book)
      html = render_foundations(catalog)

      refute html =~ "See examples"

      persona = card_slice(html, "canon-persona-driver")
      job = card_slice(html, "canon-job-driver")

      for id <- ["canon-persona-driver", "canon-persona-dispatcher"] do
        card = card_slice(html, id)
        assert card =~ ~s(class="persona-illustration")
        assert card =~ ~s(viewBox="0 0 100 100")
        refute card =~ "Appears in"
        refute card =~ "foundations-card-meta"
        assert card =~ "<h3>Scenarios</h3>"
        assert length(Regex.scan(~r/class="term-icon"/, card)) == 3
        assert length(Regex.scan(~r/<a [^>]*href=/, card)) == 3
      end

      assert persona =~ "/scenario/driver_hand_over"
      assert persona =~ "/scenario/driver_failed_stop"
      refute persona =~ "/scenario/board_failed_shipment"
      assert card_slice(html, "canon-persona-dispatcher") =~ "/scenario/board_bulk_selected"
      assert job =~ "Collect the recipient’s signature"
      assert job =~ ~s(class="term-icon")
      assert job =~ "Drivers"
      refute job =~ "Dispatchers"
      refute job =~ "Appears in"
      refute persona =~ ~s(class="foundations-citation-link")

      assert job =~ "Record a delivery photo"
      assert job =~ "Not started"
      assert job =~ "/scenario/driver_next_stop"
      refute job =~ "/scenario/driver_long"
      assert job =~ "/scenario/driver_failed_stop"
      refute job =~ "No Scenario uses this job yet."

      assert length(Regex.scan(~r/class="foundations-glossary-row"/, html)) == 14
      assert length(Regex.scan(~r/data-kind="persona"/, html)) == 2
      assert length(Regex.scan(~r/data-kind="job"/, html)) == 2
      assert length(Regex.scan(~r/class="foundations-contrast-row"/, html)) == 8
    end

    test "rows render in a deterministic order" do
      assert {:ok, catalog} = Catalog.build(OperatorHost.Book)
      html = render_foundations(catalog)
      assert render_foundations(catalog) == html

      assert glossary_terms(html) == [
               "Shipper", "Carrier", "Dispatcher", "Driver", "Recipient", "Shipment", "Pallet", "Route",
               "Stop", "Delivery window", "Assignment", "Delivered", "Failed", "Proof of delivery"
             ]

      assert article_ids(html, "persona") == ["canon-persona-dispatcher", "canon-persona-driver"]
      assert article_ids(html, "job") == ["canon-job-dispatcher", "canon-job-driver"]

      assert contrast_pairs(html) == [
               "Body",
               "Descriptor",
               "Caption",
               "Application copy",
               "Hero",
               "Link",
               "Focus",
               "Artwork"
             ]

    end

    test "only a proposed entry carries a status chip" do
      assert {:ok, catalog} = Catalog.build(OperatorHost.Book)

      refute render_foundations(catalog) =~ ~s(class="foundations-status")

      proposed = %{
        catalog.canon
        | entries:
            Enum.map(catalog.canon.entries, fn
              %{id: "driver"} = entry -> %{entry | status: "proposal"}
              entry -> entry
            end)
      }

      html = render_foundations(catalog, proposed)
      assert length(Regex.scan(~r/data-status="proposal"/, html)) == 1
      assert html =~
               ~s(<p class="foundations-note foundations-provenance">12 terms taken from the source · 1 term proposed</p>)
    end

    test "each section renders its documented empty sentence when its kind is absent" do
      assert {:ok, catalog} = Catalog.build(OperatorHost.Book)
      canon = catalog.canon

      glossary_empty =
        render_foundations(catalog, %{canon | entries: without_kind(canon.entries, "term")})

      assert glossary_empty =~ "No terms are declared in this canon."
      assert glossary_empty =~ ~s(id="foundations-glossary")

      personas_empty =
        render_foundations(catalog, %{canon | entries: without_kind(canon.entries, "persona")})

      assert personas_empty =~ "No personas are declared in this canon."
      assert personas_empty =~ "Assignment"

      jobs_empty =
        render_foundations(catalog, %{canon | entries: without_kind(canon.entries, "job")})

      assert jobs_empty =~ "No jobs are declared in this canon."

      contrast_empty = render_foundations(catalog, %{canon | contrast: %{}})
      assert contrast_empty =~ "No contrast pairs are declared in this canon."

      tokenless = %{
        canon
        | tokens:
            Map.new(
              Enum.reject(canon.tokens, fn {_path, token} ->
                token.type in ["color", "typography", "dimension", "duration", "cubicBezier"]
              end)
            ),
          scheme: %{canon.scheme | schemes: %{"light" => %{}, "dark" => %{}}}
      }

      tokens_empty = render_foundations(catalog, tokenless)
      assert tokens_empty =~ "No color tokens are declared in this canon."
      refute tokens_empty =~ "foundations-gamut"
      assert tokens_empty =~ "No type tokens are declared in this canon."
      assert tokens_empty =~ "No spacing, corners or motion roles are declared in this canon."
      assert subheadings(tokens_empty) == []
    end

    test "a persona whose job entry is missing renders no job group for it" do
      assert {:ok, catalog} = Catalog.build(OperatorHost.Book)
      canon = %{catalog.canon | entries: without_kind(catalog.canon.entries, "job")}

      html = render_foundations(catalog, canon)

      assert html =~ "No jobs are declared in this canon."
      refute html =~ ~s(data-kind="job")
      refute html =~ "job-personas"
    end
  end

  describe "Foundations fallback for a canon-less Book" do
    test "a canon-less Book hides the Foundations sidebar link" do
      html =
        render_live_state(
          OperatorHost.EmptyComponentsBook,
          :book,
          %{"book_id" => "empty_components", "view" => "overview"},
          "http://localhost#{@root}/book/empty_components?view=overview"
        )

      refute html =~ "view=foundations"
    end

    test "a direct foundations URL renders the overview and normalizes with a replace patch" do
      {:ok, socket} =
        Fablebook.BookLive.mount(
          %{},
          %{"book" => OperatorHost.EmptyComponentsBook},
          %Phoenix.LiveView.Socket{}
        )

      socket = Phoenix.Component.assign(socket, :live_action, :book)

      {:noreply, socket} =
        Fablebook.BookLive.handle_params(
          %{"book_id" => "empty_components", "view" => "foundations"},
          "http://localhost#{@root}/book/empty_components?view=foundations",
          socket
        )

      assert socket.assigns.book_view == "overview"

      assert socket.redirected ==
               {:live, :patch,
                %{to: "#{@root}/book/empty_components?view=overview", kind: :replace}}

      html =
        socket.assigns
        |> Fablebook.BookLive.render()
        |> Phoenix.HTML.Safe.to_iodata()
        |> IO.iodata_to_binary()

      assert html =~ ~s(<h1>Empty components</h1>)
      refute html =~ "view=foundations"
    end

    test "the normalized overview request does not patch again" do
      {:ok, socket} =
        Fablebook.BookLive.mount(
          %{},
          %{"book" => OperatorHost.EmptyComponentsBook},
          %Phoenix.LiveView.Socket{}
        )

      socket = Phoenix.Component.assign(socket, :live_action, :book)

      {:noreply, socket} =
        Fablebook.BookLive.handle_params(
          %{"book_id" => "empty_components", "view" => "overview"},
          "http://localhost#{@root}/book/empty_components?view=overview",
          socket
        )

      assert socket.redirected == nil
    end

    test "a canon-bearing Book renders foundations without a patch" do
      {:ok, socket} =
        Fablebook.BookLive.mount(%{}, %{"book" => OperatorHost.Book}, %Phoenix.LiveView.Socket{})

      socket = Phoenix.Component.assign(socket, :live_action, :book)

      {:noreply, socket} =
        Fablebook.BookLive.handle_params(
          %{"book_id" => "operator", "view" => "foundations"},
          "http://localhost#{@book_path}?view=foundations",
          socket
        )

      assert socket.redirected == nil
      assert socket.assigns.book_view == "foundations"
    end
  end

  defp render_foundations(catalog, canon \\ nil) do
    render_component(&CatalogComponents.Foundations.foundations/1,
      catalog: catalog,
      canon: canon || catalog.canon,
      info: catalog.book,
      scenario_path: fn entry -> "/scenario/#{entry.id}" end,
      plate_src: fn entry -> "/canvas/#{entry.story_id}/#{entry.id}" end
    )
  end

  defp plate_frames(html) do
    ~r/<iframe class="(foundations-plate-frame[^"]*)" loading="lazy" title="([^"]*)" src="([^"]*)"/
    |> Regex.scan(html, capture: :all_but_first)
    |> Enum.map(fn [class, title, src] -> {String.trim(class), title, src} end)
  end

  defp plate_captions(html) do
    ~r/<p class="foundations-plate-title">([^<]*)<\/p>\s*<p class="foundations-plate-provenance">([^<]*)<\/p>/
    |> Regex.scan(html, capture: :all_but_first)
    |> Enum.map(&List.to_tuple/1)
  end

  defp captures(html, pattern) do
    pattern |> Regex.scan(html, capture: :all_but_first) |> List.flatten()
  end

  defp subheadings(html),
    do: captures(html, ~r/<h3 class="foundations-subheading">\s*([^<]+?)\s*<\/h3>/)

  defp item_texts(html, class) do
    for [item] <- Regex.scan(~r/<li class="#{class}">(.*?)<\/li>/s, html, capture: :all_but_first) do
      item |> String.replace(~r/<[^>]+>/, " ") |> String.split() |> Enum.join(" ")
    end
  end

  defp without_kind(entries, kind), do: Enum.reject(entries, &(&1.kind == kind))

  defp glossary_terms(html) do
    ~r/<span class="foundations-glossary-word">([^<]+)<\/span>/
    |> Regex.scan(html, capture: :all_but_first)
    |> List.flatten()
  end

  defp article_ids(html, kind) do
    ~r/<article[^>]*data-kind="#{kind}"[^>]*id="([^"]+)"/
    |> Regex.scan(html, capture: :all_but_first)
    |> List.flatten()
  end

  defp card_slice(html, id) do
    [_before, after_id] = String.split(html, ~s(id="#{id}"), parts: 2)
    [slice, _after_article] = String.split(after_id, "</article>", parts: 2)
    slice
  end

  defp contrast_pairs(html) do
    captures(html, ~r/<p class="foundations-contrast-pair">([^<]+)<\/p>/)
  end

  defp contrast_marks(html),
    do: captures(html, ~r/<span class="foundations-contrast-mark">([^<]+)<\/span>/)

  defp contrast_row(html, pair) do
    [_before, row] = String.split(html, ~s(<p class="foundations-contrast-pair">#{pair}</p>))
    [row, _after] = String.split(row, "</li>", parts: 2)
    row
  end

  defp render_components(catalog, previews \\ %{}) do
    render_component(&CatalogComponents.components/1,
      catalog: catalog,
      previews: previews,
      component_path: fn _ -> nil end
    )
  end

  defp render_component_overview(catalog) do
    render_component(&CatalogComponents.overview/1,
      catalog: catalog,
      component_path: fn _ -> nil end
    )
  end

  defp assert_catalog_ui_lifecycle(pid) do
    events = catalog_ui_events_for(pid)

    assert [
             {:catalog_ui_event, ^pid, [:fablebook, :catalog, :build, :start], start_id},
             {:catalog_ui_event, ^pid, [:fablebook, :catalog, :build, :stop], stop_id}
           ] = events

    assert start_id == stop_id

    start_id
  end

  defp catalog_ui_events_for(pid, events \\ []) do
    receive do
      {:catalog_ui_event, ^pid, _event, _build_id} = event ->
        catalog_ui_events_for(pid, [event | events])
    after
      0 -> Enum.reverse(events)
    end
  end

  defp render_live_state(book, action, params, uri) do
    {:ok, socket} = Fablebook.BookLive.mount(%{}, %{"book" => book}, %Phoenix.LiveView.Socket{})
    socket = Phoenix.Component.assign(socket, :live_action, action)
    {:noreply, socket} = Fablebook.BookLive.handle_params(params, uri, socket)

    socket
    |> Map.fetch!(:assigns)
    |> Fablebook.BookLive.render()
    |> Phoenix.HTML.Safe.to_iodata()
    |> IO.iodata_to_binary()
  end

  defp reflection_failure_reader(module) do
    if module in [
         OperatorHost.CatalogUIFallbackComponent,
         OperatorHost.CatalogUIFallbackSubject
       ] do
      raise "injected component metadata failure"
    else
      apply(module, :__components__, [])
    end
  end

  defp preview_socket(catalog) do
    {:ok, socket} =
      Fablebook.BookLive.mount(
        %{},
        %{"book" => OperatorHost.CatalogUIFallbackBook},
        %Phoenix.LiveView.Socket{}
      )

    socket
    |> Phoenix.Component.assign(:catalog, catalog)
    |> Phoenix.Component.assign(:component_previews, %{})
    |> Phoenix.Component.assign(:catalog_membership, :before_reload)
  end

  defp index(html, marker) do
    case :binary.match(html, marker) do
      {position, _length} -> position
      :nomatch -> flunk("expected #{inspect(marker)} in rendered Components")
    end
  end
end
