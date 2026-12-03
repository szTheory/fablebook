defmodule Fablebook.BookLive do
  @moduledoc false
  use Phoenix.LiveView

  @unavailable "This screen is unavailable in this Book. Choose an available Scenario from the sidebar."

  alias Fablebook.{CatalogComponents, Error, Render}
  alias Fablebook.Render.Slots
  alias Phoenix.LiveView.Rendered

  @impl Phoenix.LiveView
  def mount(params, %{"book" => book} = session, socket) when is_atom(book) do
    socket =
      socket
      |> assign_defaults(book)
      |> assign(:journey_previews, Map.get(session, "journey_previews", %{}))

    if connected?(socket) do
      subscribe_to_catalog(socket, book)
    end

    socket = load_initial_catalog(socket)

    {:ok, assign(socket, current_params: params, current_uri: nil)}
  end

  def mount(params, _session, socket) do
    {:ok, assign(assign_defaults(socket, nil), current_params: params, current_uri: nil)}
  end

  @impl Phoenix.LiveView
  def handle_params(params, uri, socket) do
    socket = assign(socket, current_params: params, current_uri: uri)

    {:noreply, assign_current_route(socket, params, uri)}
  end

  @impl Phoenix.LiveView
  def handle_info({:fablebook_catalog_reloaded, book_module, membership}, socket)
      when book_module == socket.assigns.book_module do
    if membership == socket.assigns.catalog_membership do
      {:noreply, socket}
    else
      case Fablebook.Catalog.load(book_module, "reload") do
        {:ok, catalog} ->
          socket =
            assign(socket,
              catalog: catalog,
              catalog_membership: membership,
              book_info: catalog.book,
              stories: catalog.stories,
              scenarios: scenario_entries(catalog),
              component_previews: %{}
            )

          {:noreply,
           assign_current_route(socket, socket.assigns.current_params, socket.assigns.current_uri)}

        {:error, _reason} ->
          {:noreply, unavailable_socket(socket)}
      end
    end
  end

  def handle_info(_message, socket), do: {:noreply, socket}

  @impl Phoenix.LiveView
  def handle_event(
        "catalog_component_preview",
        %{"component" => id, "control" => control_name, "option" => option},
        socket
      )
      when is_binary(id) and is_binary(control_name) and is_binary(option) do
    with %{components: components} <- socket.assigns.catalog,
         component when not is_nil(component) <- Enum.find(components, &(&1.id === id)),
         %{status: :reflection_failed_with_fallback, fallback: %{controls: controls}} <- component,
         control when not is_nil(control) <-
           Enum.find(controls, &(Atom.to_string(&1.name) === control_name)),
         {index, ""} when index >= 0 <- Integer.parse(option),
         true <- Integer.to_string(index) === option,
         true <- index < length(control.values),
         value when not is_nil(value) <- Enum.at(control.values, index) do
      previews =
        Map.update(
          socket.assigns.component_previews,
          component.id,
          %{control.name => value},
          fn current ->
            Map.put(current, control.name, value)
          end
        )

      {:noreply, assign(socket, :component_previews, previews)}
    else
      _ -> {:noreply, socket}
    end
  end

  def handle_event(_event, _params, socket), do: {:noreply, socket}

  @impl Phoenix.LiveView
  def render(assigns) do
    assigns = Map.put_new(assigns, :selected_entry, nil)

    ~H"""
    <main
      :if={@live_action in [:catalog, :book, :journey, :screen]}
      class="ui-catalog"
      data-fablebook-root
      data-book={@book_info && @book_info.id}
    >
      <aside class="catalog-sidebar" aria-label="Fablebook UI catalog navigation">
        <.link
          :if={@book_info}
          id="catalog-book-title"
          patch={book_overview_path(@book_info)}
          class="book-link"
          aria-current={if @book_view == "overview", do: "page"}
        >
          {@book_info.title}
        </.link>
        <a :if={!@book_info} class="catalog-brand" href="/admin/dev/fablebook">
          <img
            src="/assets/brand/fablebook-lockup-small-light.svg"
            alt="Fablebook UI catalog"
            width="116"
            height="24"
          />
        </a>

        <button
          :if={@book_info}
          id="catalog-navigation-toggle"
          class="catalog-navigation-toggle"
          type="button"
          aria-controls="catalog-navigation"
          aria-expanded="false"
          phx-update="ignore"
          hidden
        >
          Browse
        </button>
        <nav
          :if={@book_info}
          id="catalog-navigation"
          class="book-tree"
          aria-labelledby="catalog-book-title"
        >
          <section class="journey-navigation" aria-labelledby="journeys-heading">
            <h2 id="journeys-heading" class="catalog-collection-heading">
              <.link patch={journeys_path(@book_info)} aria-current={if @book_view == "journeys", do: "page"}>
                Journeys
              </.link>
            </h2>
            <ul class="journey-list">
              <li :for={story <- @stories}>
                <.link
                  patch={journey_path(@book_info, story)}
                  class="journey-link"
                  aria-current={
                    if @journey_overview && @selected_story && @selected_story.id === story.id,
                      do: "page"
                  }
                >
                  {story.title}
                </.link>
                <ul
                  :if={!@journey_previews[story.id] && story.scenario_groups != []}
                  class="scenario-groups"
                >
                  <li :for={{group, entries} <- story.scenario_groups}>
                    <h3 :if={group} class="scenario-group-heading">{group}</h3>
                    <ul class="scenario-list">
                      <li :for={entry <- entries}>
                        <.link
                          patch={book_path(@book_info, entry)}
                          class="scenario-link"
                          aria-current={
                            if !@selected_screen && @selected_entry && @selected_entry.story_id === story.id &&
                                 @selected_entry.id === entry.id,
                              do: "page"
                          }
                        >
                          {entry.title}
                        </.link>
                      </li>
                    </ul>
                  </li>
                </ul>
              </li>
            </ul>
          </section>
          <CatalogComponents.components
            :if={@catalog}
            catalog={@catalog}
            previews={@component_previews}
            current_component={@selected_screen && @selected_screen.id}
            component_path={fn component -> component_path(@book_info, component) end}
          />
        </nav>
      </aside>

      <section class="catalog-main" aria-label="Book content">
        <.unavailable_state :if={@unavailable} book_info={@book_info} />

        <section :if={@book_view} class="book-view">
          <header class="screen-heading">
            <nav :if={@book_view == "journeys"} class="breadcrumbs" aria-label="Breadcrumb">
              <ol>
                <li>
                  <.link patch={book_overview_path(@book_info)}>{@book_info.title}</.link>
                  <span aria-hidden="true">/</span>
                </li>
                <li><span aria-current="page">Journeys</span></li>
              </ol>
            </nav>
            <h1 :if={@book_view == "journeys"} id="book-overview-journeys-heading">Journeys</h1>
            <h1 :if={@book_view == "overview"}>{@book_info.title}</h1>
            <p :if={@book_view == "overview"} class="book-description">{@book_info.description}</p>
          </header>

          <div class="book-overview-collections">
            <section class="book-overview-collection" aria-labelledby="book-overview-journeys-heading">
              <h2 :if={@book_view == "overview"} id="book-overview-journeys-heading">Journeys</h2>
              <p :if={@stories == []} class="book-overview-empty">No Journeys are listed for this Book.</p>
              <ul :if={@stories != []} class="book-overview-journeys">
                <li :for={story <- @stories}>
                  <.link class="book-overview-journey" patch={journey_path(@book_info, story)}>
                    {story.title}
                  </.link>
                  <span :if={@book_view == "overview" && !@journey_previews[story.id] && story.scenario_groups != []} class="book-overview-child-label">
                    Scenarios
                  </span>
                  <ul :if={@book_view == "overview" && !@journey_previews[story.id] && story.scenario_groups != []} class="book-overview-scenarios">
                    <li :for={{group, entries} <- story.scenario_groups}>
                      <h3 :if={group} class="book-overview-scenario-group">{group}</h3>
                      <ul>
                        <li :for={entry <- entries}>
                          <.link patch={book_path(@book_info, entry)}>{entry.title}</.link>
                        </li>
                      </ul>
                    </li>
                  </ul>
                </li>
              </ul>
            </section>

            <CatalogComponents.overview
              :if={@book_view == "overview" && @catalog}
              catalog={@catalog}
              component_path={fn component -> component_path(@book_info, component) end}
            />
          </div>
        </section>

        <section :if={@journey_overview && @selected_story} class="journey-view">
          <header class="screen-heading">
            <nav class="breadcrumbs" aria-label="Breadcrumb">
              <ol>
                <li>
                  <.link patch={book_overview_path(@book_info)}>{@book_info.title}</.link>
                  <span aria-hidden="true">/</span>
                </li>
                <li>
                  <.link patch={journeys_path(@book_info)}>Journeys</.link>
                  <span aria-hidden="true">/</span>
                </li>
                <li><span aria-current="page">{@selected_story.title}</span></li>
              </ol>
            </nav>
            <h1>{@selected_story.title}</h1>
            <p class="screen-description">
              {if preview = @journey_previews[@selected_story.id],
                do: preview.description,
                else: "An ordered walkthrough is not available yet."}
            </p>
          </header>

          <.journey_steps
            :if={@journey_previews[@selected_story.id]}
            preview={@journey_previews[@selected_story.id]}
            story={@selected_story}
            selected={@selected_entry}
            book={@book_info}
          />

          <section
            :if={!@journey_previews[@selected_story.id]}
            class="journey-scenarios"
            aria-labelledby="journey-scenarios-heading"
          >
            <h2 id="journey-scenarios-heading">Available states</h2>
            <div :if={@selected_story.scenarios == []} class="empty-journey">
              <h3>No Scenarios are declared for this Journey.</h3>
              <p>Add a Scenario function to the compiled Story to list it here.</p>
            </div>
            <ul :if={@selected_story.scenarios != []} class="journey-scenario-list">
              <li :for={{group, entries} <- @selected_story.scenario_groups}>
                <h3 :if={group} class="journey-scenario-group">{group}</h3>
                <ul class="journey-scenario-group-list">
                  <li :for={entry <- entries}>
                    <.link patch={book_path(@book_info, entry)} class="journey-scenario-card">
                      <span class="journey-scenario-title">{entry.title}</span>
                      <p class="journey-scenario-description">{entry.description}</p>
                    </.link>
                  </li>
                </ul>
              </li>
            </ul>
          </section>
        </section>

        <section :if={@empty_book} class="empty-state">
          <h1>No Scenarios in this Book yet.</h1>
          <p>Explore this Book’s navigation, or add a Scenario to a Story.</p>
        </section>

        <section :if={!@journey_overview && @selected_entry && @selected_story} class="screen-view">
          <header class="screen-heading">
            <nav class="breadcrumbs" aria-label="Breadcrumb">
              <ol>
                <li>
                  <.link patch={book_overview_path(@book_info)}>{@book_info.title}</.link>
                  <span aria-hidden="true">/</span>
                </li>
                <li :if={@selected_screen}>
                  <.link patch={book_overview_path(@book_info) <> "#book-overview-tier-screen"}>Screens</.link>
                  <span aria-hidden="true">/</span>
                </li>
                <li :if={@selected_screen}>
                  <span aria-current="page">{CatalogComponents.component_label(@selected_screen)}</span>
                </li>
                <li :if={!@selected_screen}>
                  <.link patch={journeys_path(@book_info)}>Journeys</.link>
                  <span aria-hidden="true">/</span>
                </li>
                <li :if={!@selected_screen}>
                  <.link patch={journey_path(@book_info, @selected_story)}>
                    {@selected_story.title}
                  </.link>
                  <span aria-hidden="true">/</span>
                </li>
                <li :if={!@selected_screen}><span aria-current="page">{@selected_entry.title}</span></li>
              </ol>
            </nav>

            <h1>{if @selected_screen, do: CatalogComponents.component_label(@selected_screen), else: @selected_entry.title}</h1>
            <p :if={!@selected_screen} class="screen-description">{@selected_entry.description}</p>

            <nav :if={@selected_screen} class="screen-states" aria-labelledby="screen-states-heading">
              <h2 id="screen-states-heading">Screen states</h2>
              <ul>
                <li :for={entry <- @selected_story.scenarios}>
                  <.link
                    patch={scenario_path(@book_info, @selected_screen, entry)}
                    class="screen-state-option"
                    aria-current={if entry.id === @selected_entry.id, do: "page"}
                  >
                    <span class="screen-state-title">{entry.title}</span>
                    <span>{entry.description}</span>
                  </.link>
                </li>
              </ul>
            </nav>

            <nav
              :if={!@selected_screen}
              class="scenario-navigation"
              aria-label={"Scenarios in #{@selected_story.title}"}
            >
              <h2 class="scenario-navigation-label">Scenarios</h2>
              <ul>
                <li :for={{group, entries} <- @selected_story.scenario_groups}>
                  <h3 :if={group} class="scenario-option-group">{group}</h3>
                  <ul>
                    <li :for={entry <- entries}>
                      <.link
                        patch={book_path(@book_info, entry)}
                        class="scenario-option"
                        aria-current={if entry.id === @selected_entry.id, do: "page"}
                      >
                        {entry.title}
                      </.link>
                    </li>
                  </ul>
                </li>
              </ul>
            </nav>
          </header>

          <section class="canvas-shell" aria-label={"Preview: #{@selected_entry.title}"}>
            <p
              id="canvas-status"
              class="visually-hidden"
              role="status"
              aria-live="polite"
              data-canvas-status="loading"
            >
              Loading screen: {@selected_entry.title}…
            </p>
            <iframe
              id="book-canvas"
              data-canvas-frame
              data-screen={@selected_entry.id}
              title={"#{@book_info.title} — #{@selected_entry.title}"}
              src={canvas_path(@book_info, @selected_entry)}
            />
          </section>
        </section>

        <section :if={is_nil(@book_info) && !@unavailable} class="empty-state">
          <h1>No Book is available</h1>
          <p>This development host has no compiled Book to display.</p>
        </section>
      </section>
    </main>

    <div :if={@live_action == :canvas} class="canvas-document" data-canvas-document>
      <div
        :if={!is_nil(@scenario_result)}
        id="canvas-screen"
        phx-hook="FablebookCanvas"
        data-screen={@scenario_id}
      >
        <%= if @selected_entry && @selected_entry.arity == 1 &&
              match?(%Rendered{}, @scenario_result) do %>
          {@scenario_result}
        <% else %>
          <%= case render_scenario_content(@selected_entry, @scenario_result) do %>
            <% {:ok, markup} -> %>
              {markup}

            <% {:error, _error} -> %>
              <.unavailable_state book_info={@book_info} />
          <% end %>
        <% end %>
      </div>
      <main :if={@unavailable} class="unavailable-page">
        <.unavailable_state book_info={@book_info} />
      </main>
    </div>

    <main :if={@live_action == :unavailable} class="unavailable-page">
      <.unavailable_state book_info={@book_info} />
    </main>
    """
  end

  attr :preview, :map, required: true
  attr :story, :map, required: true
  attr :selected, :map, default: nil
  attr :book, :map, required: true

  defp journey_steps(assigns) do
    entries = Map.new(assigns.story.scenarios, &{&1.id, &1})

    steps =
      assigns.preview.steps
      |> Enum.with_index(1)
      |> Enum.map(fn {step, number} ->
        {"journey-step-#{number}", step, entries[Map.get(step, :scenario_id)]}
      end)

    selected_step =
      Enum.find_value(steps, fn {id, _step, entry} ->
        if entry && assigns.selected && entry.id === assigns.selected.id, do: id
      end)

    assigns = assign(assigns, steps: steps, selected_step: selected_step)

    ~H"""
    <section
      id="journey-steps"
      class="journey-steps"
      aria-labelledby="journey-steps-heading"
      data-selected-step={@selected_step}
      phx-hook="FablebookJourneySteps"
    >
      <h2 id="journey-steps-heading">Steps</h2>
      <ol class="journey-step-index">
        <li :for={{id, step, _entry} <- @steps}>
          <a href={"##{id}"}>{step.title}</a>
        </li>
      </ol>

      <ol class="journey-step-list">
        <li :for={{{id, step, entry}, number} <- Enum.with_index(@steps, 1)} id={id}>
          <h3 tabindex="-1">{number}. {step.title}</h3>
          <p>{step.description}</p>
          <iframe
            :if={entry}
            class="journey-step-frame"
            loading="lazy"
            title={entry.title}
            src={canvas_path(@book, entry)}
          />
          <p :if={!entry} class="journey-step-gap">Screen preview not available.</p>
        </li>
      </ol>
    </section>
    """
  end

  defp assign_defaults(socket, book_module) do
    assign(socket,
      book_module: book_module,
      book_info: nil,
      catalog: nil,
      catalog_membership: nil,
      stories: [],
      scenarios: [],
      journey_previews: %{},
      selected_entry: nil,
      selected_story: nil,
      selected_screen: nil,
      book_view: nil,
      journey_overview: false,
      scenario_result: nil,
      scenario_id: nil,
      unavailable: false,
      empty_book: false,
      component_previews: %{},
      current_params: %{},
      current_uri: nil,
      page_title: "UI catalog"
    )
  end

  defp load_initial_catalog(%{assigns: %{book_module: book_module}} = socket)
       when is_atom(book_module) do
    with {:ok, membership} <- Fablebook.Catalog.membership(book_module),
         {:ok, catalog} <- Fablebook.Catalog.load(book_module, "compile") do
      assign(socket,
        catalog: catalog,
        catalog_membership: membership,
        book_info: catalog.book,
        stories: catalog.stories,
        scenarios: scenario_entries(catalog)
      )
    else
      _ -> socket
    end
  end

  defp load_initial_catalog(socket), do: socket

  defp subscribe_to_catalog(socket, book_module) do
    pubsub_server = socket.endpoint.config(:pubsub_server)
    Phoenix.PubSub.subscribe(pubsub_server, Fablebook.Catalog.topic(book_module))
  end

  defp assign_current_route(socket, params, uri) do
    socket = assign(socket, :selected_screen, nil)

    case socket.assigns.live_action do
      :screen -> assign_screen(params, uri, socket)
      :catalog -> assign_catalog(params, uri, socket)
      :book -> assign_book(params, uri, socket)
      :journey -> assign_journey(params, uri, socket)
      :canvas -> assign_canvas(params, uri, socket)
      _ -> unavailable_socket(socket)
    end
  end

  defp assign_catalog(params, uri, socket) do
    case socket.assigns.catalog do
      %{book: info} = catalog ->
        scenarios = scenario_entries(catalog)
        selected_entry = select_entry(scenarios, Map.get(params, "scenario"))

        cond do
          scenarios == [] and canonical_catalog_uri?(uri, info) ->
            assign_empty_book(socket, catalog, info)

          selected_entry && canonical_catalog_uri?(uri, info) ->
            assign_workbench(socket, catalog, info, selected_entry)

          true ->
            unavailable_socket(socket)
        end

      _ ->
        assign(socket, catalog: nil, book_info: nil, page_title: "Books")
    end
  end

  defp assign_book(%{"book_id" => book_id} = params, uri, socket) do
    case socket.assigns.catalog do
      %{book: _book} = catalog ->
        case Fablebook.Catalog.resolve_book(catalog, book_id) do
          {:ok, info} -> assign_book_selection(params, uri, socket, catalog, info)
          :error -> unavailable_socket(socket)
        end

      _ ->
        unavailable_socket(socket)
    end
  end

  defp assign_book(_params, _uri, socket), do: unavailable_socket(socket)

  defp assign_book_selection(%{"view" => view}, uri, socket, catalog, info)
       when view in ["overview", "journeys"] do
    if canonical_book_view_uri?(uri, info, view),
      do: assign_book_view(socket, catalog, info, view),
      else: unavailable_socket(socket)
  end

  defp assign_book_selection(params, uri, socket, catalog, info) do
    scenarios = scenario_entries(catalog)
    selected_entry = select_entry(scenarios, Map.get(params, "scenario"))

    case {scenarios, selected_entry} do
      {[], _selected_entry} ->
        if canonical_empty_book_uri?(uri, info),
          do: assign_empty_book(socket, catalog, info),
          else: unavailable_socket(socket)

      {_scenarios, nil} ->
        unavailable_socket(socket)

      {_scenarios, selected_entry} ->
        if canonical_book_uri?(uri, info, selected_entry, Map.has_key?(params, "scenario")),
          do: assign_workbench(socket, catalog, info, selected_entry),
          else: unavailable_socket(socket)
    end
  end

  defp assign_book_view(socket, catalog, info, view) do
    assign(socket,
      catalog: catalog,
      book_info: info,
      stories: catalog.stories,
      scenarios: scenario_entries(catalog),
      selected_entry: nil,
      selected_story: nil,
      scenario_result: nil,
      scenario_id: nil,
      book_view: view,
      journey_overview: false,
      unavailable: false,
      empty_book: false,
      page_title: if(view == "journeys", do: "#{info.title} — Journeys", else: info.title)
    )
  end

  defp assign_journey(%{"book_id" => book_id, "story_id" => story_id} = params, uri, socket) do
    with %{book: _book} = catalog when not is_nil(catalog) <- socket.assigns.catalog,
         {:ok, info} <- Fablebook.Catalog.resolve_book(catalog, book_id),
         story when not is_nil(story) <- Enum.find(catalog.stories, &(&1.id === story_id)),
         scenario_id = Map.get(params, "scenario"),
         true <- canonical_journey_uri?(uri, info, story, scenario_id) do
      assign_journey_selection(socket, catalog, info, story, scenario_id)
    else
      _ -> unavailable_socket(socket)
    end
  end

  defp assign_journey(_params, _uri, socket), do: unavailable_socket(socket)

  defp assign_journey_selection(socket, catalog, info, story, nil),
    do: assign_journey_overview(socket, catalog, info, story)

  defp assign_journey_selection(socket, catalog, info, story, scenario_id) do
    case select_entry(story.scenarios, scenario_id) do
      nil -> unavailable_socket(socket)
      entry -> assign_journey_entry(socket, catalog, info, story, entry)
    end
  end

  defp assign_journey_entry(socket, catalog, info, story, entry) do
    if Map.has_key?(socket.assigns.journey_previews, story.id) do
      socket
      |> assign_journey_overview(catalog, info, story)
      |> assign(:selected_entry, entry)
    else
      assign_workbench(socket, catalog, info, entry)
    end
  end

  defp assign_screen(%{"book_id" => book_id, "component_id" => id} = params, uri, socket) do
    with %{components: components} = catalog <- socket.assigns.catalog,
         {:ok, info} <- Fablebook.Catalog.resolve_book(catalog, book_id),
         %{story: %{scenarios: scenarios}} = screen <-
           Enum.find(components, &(&1.tier == :screen && &1.id === id)),
         scenario_id = Map.get(params, "scenario"),
         entry when not is_nil(entry) <- select_entry(scenarios, scenario_id),
         true <- canonical_screen_uri?(uri, info, screen, scenario_id) do
      socket
      |> assign_workbench(catalog, info, entry)
      |> assign(
        selected_screen: screen,
        page_title:
          "#{info.title} — #{CatalogComponents.component_label(screen)} — #{entry.title}"
      )
    else
      _ -> unavailable_socket(socket)
    end
  end

  defp assign_screen(_params, _uri, socket), do: unavailable_socket(socket)

  defp assign_canvas(
         %{"book_id" => book_id, "story_id" => story_id, "scenario_id" => scenario_id},
         uri,
         socket
       ) do
    with %{book: _book} = catalog when not is_nil(catalog) <- socket.assigns.catalog,
         {:ok, info} <- Fablebook.Catalog.resolve_book(catalog, book_id),
         {:ok, entry} <- Fablebook.Catalog.resolve(catalog, book_id, story_id, scenario_id),
         true <- canonical_canvas_uri?(uri, info, entry) do
      assign(socket,
        catalog: catalog,
        book_info: info,
        stories: catalog.stories,
        scenarios: scenario_entries(catalog),
        selected_entry: entry,
        scenario_result: invoke_scenario(entry),
        scenario_id: entry.id,
        unavailable: false,
        page_title: "#{info.title} — #{entry.title}"
      )
    else
      _ -> unavailable_socket(socket)
    end
  end

  defp assign_canvas(_params, _uri, socket), do: unavailable_socket(socket)

  defp unavailable_socket(socket) do
    case socket.assigns.catalog do
      %{book: book} = catalog ->
        assign(socket,
          book_info: book,
          stories: catalog.stories,
          scenarios: scenario_entries(catalog),
          selected_entry: nil,
          selected_story: nil,
          book_view: nil,
          journey_overview: false,
          scenario_result: nil,
          scenario_id: nil,
          unavailable: true,
          empty_book: false,
          page_title: "#{book.title} — Screen unavailable"
        )

      _ ->
        assign(socket,
          book_info: nil,
          catalog: nil,
          stories: [],
          scenarios: [],
          selected_entry: nil,
          selected_story: nil,
          book_view: nil,
          journey_overview: false,
          scenario_result: nil,
          scenario_id: nil,
          unavailable: true,
          empty_book: false,
          page_title: "Screen unavailable"
        )
    end
  end

  defp assign_journey_overview(socket, catalog, info, story) do
    assign(socket,
      catalog: catalog,
      book_info: info,
      stories: catalog.stories,
      scenarios: scenario_entries(catalog),
      selected_entry: nil,
      selected_story: story,
      book_view: nil,
      journey_overview: true,
      unavailable: false,
      empty_book: false,
      page_title: "#{info.title} — #{story.title}"
    )
  end

  defp assign_workbench(socket, catalog, info, selected_entry) do
    selected_story = Enum.find(catalog.stories, &(&1.id === selected_entry.story_id))

    assign(socket,
      catalog: catalog,
      book_info: info,
      stories: catalog.stories,
      scenarios: scenario_entries(catalog),
      selected_entry: selected_entry,
      selected_story: selected_story,
      book_view: nil,
      journey_overview: false,
      unavailable: false,
      empty_book: false,
      page_title: "#{info.title} — #{selected_entry.title}"
    )
  end

  defp assign_empty_book(socket, catalog, info) do
    assign(socket,
      catalog: catalog,
      book_info: info,
      stories: catalog.stories,
      scenarios: [],
      selected_entry: nil,
      selected_story: nil,
      book_view: nil,
      journey_overview: false,
      scenario_result: nil,
      scenario_id: nil,
      unavailable: false,
      empty_book: true,
      page_title: info.title
    )
  end

  defp scenario_entries(catalog), do: Enum.flat_map(catalog.stories, & &1.scenarios)

  defp select_entry(scenarios, nil), do: List.first(scenarios)

  defp select_entry(scenarios, requested_id) when is_binary(requested_id) do
    case Enum.filter(scenarios, &(&1.id === requested_id)) do
      [entry] -> entry
      _ -> nil
    end
  end

  defp select_entry(_scenarios, _requested_id), do: nil

  defp invoke_scenario(%{module: module, function: function, arity: 0}) do
    apply(module, function, [])
    |> reject_nil_scenario()
  rescue
    _ -> Error.new(:render_failed, "Scenario execution failed")
  catch
    _kind, _reason -> Error.new(:render_failed, "Scenario execution failed")
  end

  defp invoke_scenario(%{module: module, function: function, arity: 1}) do
    apply(module, function, [%{}])
    |> reject_nil_scenario()
  rescue
    _ -> Error.new(:render_failed, "Scenario execution failed")
  catch
    _kind, _reason -> Error.new(:render_failed, "Scenario execution failed")
  end

  defp book_path(info), do: "#{info.path}/book/#{info.id}"

  defp book_overview_path(info), do: "#{book_path(info)}?view=overview"

  defp journeys_path(info), do: "#{book_path(info)}?view=journeys"

  defp book_path(info, entry) do
    "#{journey_path(info, %{id: entry.story_id})}?scenario=#{URI.encode_www_form(entry.id)}"
  end

  defp journey_path(info, story) do
    "#{book_path(info)}/journey/#{URI.encode_www_form(story.id)}"
  end

  defp component_path(info, %{tier: :screen, story: %{scenarios: [_ | _]}} = screen),
    do: screen_path(info, screen)

  defp component_path(_info, %{tier: :screen}), do: nil
  defp component_path(_info, %{story: nil}), do: nil
  defp component_path(info, %{story: story}), do: journey_path(info, story)

  defp screen_path(info, screen),
    do: "#{book_path(info)}/screen/#{URI.encode_www_form(screen.id)}"

  defp scenario_path(info, screen, entry),
    do: "#{screen_path(info, screen)}?scenario=#{URI.encode_www_form(entry.id)}"

  defp canonical_screen_uri?(uri, info, screen, scenario_id) do
    parsed = URI.parse(uri)
    expected_query = if scenario_id, do: "scenario=#{URI.encode_www_form(scenario_id)}"
    parsed.path === screen_path(info, screen) and parsed.query === expected_query
  end

  defp canvas_path(info, entry) do
    "#{info.path}/canvas/#{info.id}/#{URI.encode_www_form(entry.story_id)}/#{URI.encode_www_form(entry.id)}"
  end

  defp canonical_book_uri?(uri, info, entry, scenario_query?) do
    parsed = URI.parse(uri)

    expected_query =
      if scenario_query?, do: "scenario=#{URI.encode_www_form(entry.id)}", else: nil

    parsed.path === book_path(info) and parsed.query === expected_query
  end

  defp canonical_empty_book_uri?(uri, info) do
    parsed = URI.parse(uri)
    parsed.path === book_path(info) and is_nil(parsed.query)
  end

  defp canonical_book_view_uri?(uri, info, view) do
    parsed = URI.parse(uri)
    parsed.path === book_path(info) and parsed.query === "view=#{view}"
  end

  defp canonical_journey_uri?(uri, info, story, scenario_id) do
    parsed = URI.parse(uri)

    expected_query =
      if is_binary(scenario_id), do: "scenario=#{URI.encode_www_form(scenario_id)}", else: nil

    parsed.path === journey_path(info, story) and parsed.query === expected_query
  end

  defp canonical_canvas_uri?(uri, info, entry) do
    parsed = URI.parse(uri)
    parsed.path === canvas_path(info, entry) and is_nil(parsed.query)
  end

  defp canonical_catalog_uri?(uri, info) do
    parsed = URI.parse(uri)
    parsed.path === info.path and is_nil(parsed.query)
  end

  defp unavailable_state(assigns) do
    assigns = assign(assigns, :unavailable_message, @unavailable)

    ~H"""
    <section class="unavailable-state" role="status" aria-live="polite">
      <h1>Screen unavailable</h1>
      <p>{@unavailable_message}</p>
      <a class="text-link" href="/admin/dev/fablebook">Return to Books</a>
    </section>
    """
  end

  defp render_scenario_content(_entry, %Error{} = error), do: {:error, error}

  defp render_scenario_content(nil, scenario) do
    case Render.render(scenario, %{}, :canvas) do
      {:ok, markup} -> {:ok, Phoenix.HTML.raw(IO.iodata_to_binary(markup))}
      {:error, %Error{} = error} -> {:error, error}
    end
  end

  defp render_scenario_content(%{arity: 1}, _result),
    do: invalid_scenario()

  defp render_scenario_content(
         %{arity: 0, subject: %{module: Render, function: :operator_content, arity: 1}},
         scenario
       ) do
    case Render.render(scenario, %{}, :canvas) do
      {:ok, markup} -> {:ok, Phoenix.HTML.raw(IO.iodata_to_binary(markup))}
      {:error, %Error{} = error} -> {:error, error}
    end
  end

  defp render_scenario_content(
         %{arity: 0, subject: %{kind: :component, module: module, function: function, arity: 1}},
         data
       ) do
    with {:ok, assigns} <- Slots.build(data),
         %Rendered{} = template <- apply(module, function, [assigns]) do
      {:ok, template}
    else
      {:error, %Error{} = error} -> {:error, error}
      _ -> invalid_scenario()
    end
  rescue
    _ -> {:error, Error.new(:render_failed, "Scenario component rendering failed")}
  catch
    _kind, _reason -> {:error, Error.new(:render_failed, "Scenario component rendering failed")}
  end

  defp render_scenario_content(_entry, _scenario),
    do:
      {:error,
       Error.new(:unsupported_subject, "This subject is not supported by the Canvas renderer")}

  defp reject_nil_scenario(nil), do: Error.new(:invalid_scenario, "Scenario data is invalid")
  defp reject_nil_scenario(result), do: result

  defp invalid_scenario,
    do: {:error, Error.new(:invalid_scenario, "Scenario template is invalid")}
end
