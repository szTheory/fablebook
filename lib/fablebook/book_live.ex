defmodule Fablebook.BookLive do
  @moduledoc false
  use Phoenix.LiveView

  @unavailable "This screen is unavailable in this Book. Choose an available Scenario from the sidebar."

  alias Fablebook.{Canvas, CanvasLog, CanvasToken, CatalogComponents, Error, Render, URLState}
  alias Fablebook.Controls.{Cast, DraftScenario}

  @impl Phoenix.LiveView
  def mount(params, %{"book" => book} = session, socket) when is_atom(book) do
    nonce_key = Map.get(session, "csp_nonce_assign_key", :csp_nonce)
    asset_base = Map.get(session, "asset_base")

    socket =
      socket
      |> assign_defaults(book)
      |> assign(:asset_base, asset_base)
      |> assign(:catalog_path, catalog_path(asset_base))
      |> assign(:csp_nonce_assign_key, nonce_key)
      |> assign_new(nonce_key, fn -> Map.get(session, "csp_nonce") end)

    if connected?(socket) do
      subscribe_to_catalog(socket, book)
    end

    socket = load_initial_catalog(socket)

    {:ok, assign(socket, current_params: params, current_uri: nil)}
  end

  def mount(params, session, socket) do
    nonce_key = Map.get(session, "csp_nonce_assign_key", :csp_nonce)
    asset_base = Map.get(session, "asset_base")

    socket =
      socket
      |> assign_defaults(nil)
      |> assign(:asset_base, asset_base)
      |> assign(:catalog_path, catalog_path(asset_base))
      |> assign(:csp_nonce_assign_key, nonce_key)
      |> assign_new(nonce_key, fn -> Map.get(session, "csp_nonce") end)

    {:ok, assign(socket, current_params: params, current_uri: nil)}
  end

  @impl Phoenix.LiveView
  def handle_params(params, uri, %{assigns: %{live_action: :canvas}} = socket) do
    {token, uri} = CanvasToken.strip(uri)

    if navigated_away?(socket, uri) do
      {:noreply,
       record(socket, CanvasLog.navigation(URI.parse(uri).path, canvas_scenario(socket)))}
    else
      case canvas_topic(socket, token) do
        {:ok, topic} ->
          socket |> subscribe_canvas(topic) |> resolve_params(params, uri)

        {:error, %Error{} = error} ->
          {:noreply, reject_canvas_token(socket, error)}
      end
    end
  end

  def handle_params(params, uri, socket) do
    socket |> ensure_workbench_topic() |> resolve_params(params, uri)
  end

  defp resolve_params(socket, params, uri) do
    pending_edit = socket.assigns.scenario_pending_edit
    socket = assign(socket, current_params: params, current_uri: uri)

    socket = assign_current_route(socket, params, uri)

    case socket.assigns.book_view_pending_patch do
      nil ->
        {:noreply,
         socket
         |> assign_scenario_url_state(pending_edit)
         |> assign_canvas_render()
         |> assign_canvas_home(uri)}

      pending ->
        {:noreply,
         socket
         |> assign(:book_view_pending_patch, nil)
         |> push_patch(to: pending, replace: true)}
    end
  end

  defp assign_canvas_home(%{assigns: %{live_action: :canvas, unavailable: false}} = socket, uri) do
    if Map.get(socket.assigns, :canvas_home),
      do: socket,
      else: assign(socket, :canvas_home, URI.parse(uri).path)
  end

  defp assign_canvas_home(socket, _uri), do: socket

  defp navigated_away?(%{assigns: %{canvas_home: home}}, uri) when is_binary(home),
    do: URI.parse(uri).path != home

  defp navigated_away?(_socket, _uri), do: false

  defp canvas_scenario(socket), do: socket.assigns.scenario_id

  defp record(socket, entry) do
    socket =
      assign(socket, :canvas_event_log, CanvasLog.push(socket.assigns.canvas_event_log, entry))

    case socket.assigns do
      %{canvas_topic: topic} when is_binary(topic) ->
        CanvasLog.broadcast_from(socket.endpoint, topic, entry)

      _ ->
        :ok
    end

    socket
  end

  defp canvas_topic(_socket, nil), do: {:ok, nil}
  defp canvas_topic(socket, token), do: CanvasToken.verify(socket.endpoint, token)

  defp subscribe_canvas(socket, nil), do: assign(socket, :canvas_topic, nil)

  defp subscribe_canvas(%{assigns: %{canvas_topic: topic}} = socket, topic), do: socket

  defp subscribe_canvas(socket, topic) do
    if connected?(socket), do: subscribe(socket, topic)
    assign(socket, :canvas_topic, topic)
  end

  defp reject_canvas_token(socket, error) do
    assign(socket,
      canvas_render: {:error, error},
      canvas_topic: nil,
      scenario_result: nil,
      selected_entry: nil,
      unavailable: false
    )
  end

  defp ensure_workbench_topic(%{assigns: %{canvas_topic_id: nil}} = socket) do
    if connected?(socket) and not is_nil(socket.router) and not is_nil(socket.endpoint) do
      id = CanvasToken.new_id()
      subscribe(socket, CanvasToken.topic(id))

      assign(socket,
        canvas_topic_id: id,
        canvas_signer: %{endpoint: socket.endpoint, router: socket.router, id: id}
      )
    else
      socket
    end
  end

  defp ensure_workbench_topic(socket), do: socket

  defp subscribe(socket, topic) do
    Phoenix.PubSub.subscribe(socket.endpoint.config(:pubsub_server), topic)
  end

  defp canvas_src(nil, path), do: path

  defp canvas_src(%{endpoint: endpoint, router: router, id: id}, path) do
    with true <- macro_canvas?(router, path),
         token when is_binary(token) <- CanvasToken.mint(endpoint, id, []) do
      path
      |> URI.parse()
      |> URI.append_query("#{CanvasToken.query_key()}=#{token}")
      |> to_string()
    else
      _ -> path
    end
  end

  defp macro_canvas?(router, path) do
    case Phoenix.Router.route_info(router, "GET", URI.parse(path).path, nil) do
      %{phoenix_live_view: {_view, _action, _opts, %{name: :fablebook_canvas}}} -> true
      _ -> false
    end
  end

  defp token_rejected?({:error, %Error{type: :invalid_canvas_token}}), do: true
  defp token_rejected?(_render), do: false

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
              journeys: catalog.journeys,
              scenarios: scenario_entries(catalog),
              component_previews: %{}
            )

          {:noreply,
           socket
           |> assign(:book_view_pending_patch, nil)
           |> assign_current_route(socket.assigns.current_params, socket.assigns.current_uri)
           |> assign_canvas_render()}

        {:error, _reason} ->
          {:noreply, unavailable_socket(socket)}
      end
    end
  end

  def handle_info(
        {:fablebook_canvas_event, _entry},
        %{assigns: %{live_action: :canvas}} = socket
      ),
      do: {:noreply, socket}

  def handle_info({:fablebook_canvas_event, entry}, socket) do
    if CanvasLog.valid_entry?(entry) do
      log = CanvasLog.push(Map.get(socket.assigns, :canvas_event_log, []), entry)
      {:noreply, assign(socket, :canvas_event_log, log)}
    else
      {:noreply, socket}
    end
  end

  def handle_info(message, %{assigns: %{live_action: :canvas}} = socket),
    do: {:noreply, record(socket, CanvasLog.info(message, canvas_scenario(socket)))}

  def handle_info(_message, socket), do: {:noreply, socket}

  @impl Phoenix.LiveView
  def handle_event(
        "fablebook_navigate",
        %{"path" => path},
        %{assigns: %{live_action: :canvas}} = socket
      )
      when is_binary(path),
      do: {:noreply, record(socket, CanvasLog.navigation(path, canvas_scenario(socket)))}

  def handle_event(event, params, %{assigns: %{live_action: :canvas}} = socket),
    do: {:noreply, record(socket, CanvasLog.event(event, params, canvas_scenario(socket)))}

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

  def handle_event("scenario_control", %{"name" => name, "value" => submitted}, socket)
      when is_binary(name) do
    controls = socket.assigns.scenario_controls

    case {socket.assigns.scenario_state_error, Enum.find(controls, &(&1.name_string === name)),
          control_event_value(submitted)} do
      {nil, %{name: control_name} = control, {:ok, value}} ->
        case Cast.cast(controls, name, value) do
          {:ok, %{name: ^control_name, value: accepted_value}} ->
            accept_control_value(socket, control, control_name, name, accepted_value)

          {:error, %Error{} = error} ->
            keep_invalid_draft(socket, controls, name, value, error)
        end

      {nil, %{name: _control_name}, {:error, value}} ->
        keep_invalid_draft(
          socket,
          controls,
          name,
          value,
          Error.new(:cast_failed, "Enter a valid value for this attr.")
        )

      _ ->
        {:noreply, socket}
    end
  end

  def handle_event("scenario_control_blur", _params, socket) do
    {:noreply, assign(socket, :scenario_history_burst, nil)}
  end

  def handle_event("copy_scenario", _params, socket) do
    source = socket.assigns.scenario_copy_source

    if is_binary(source) and map_size(socket.assigns.scenario_errors) == 0 and
         is_nil(socket.assigns.scenario_copy_pending) do
      {:noreply,
       assign(socket,
         scenario_copy_pending: source,
         scenario_copy_status: nil,
         scenario_copy_failure_source: nil
       )}
    else
      {:noreply, socket}
    end
  end

  def handle_event("scenario_copy_result", %{"status" => "copied"}, socket) do
    if is_binary(socket.assigns.scenario_copy_pending) do
      {:noreply,
       assign(socket,
         scenario_copy_pending: nil,
         scenario_copy_status: :copied,
         scenario_copy_failure_source: nil
       )}
    else
      {:noreply, socket}
    end
  end

  def handle_event("scenario_copy_result", %{"status" => "failed"}, socket) do
    case socket.assigns.scenario_copy_pending do
      source when is_binary(source) ->
        {:noreply,
         assign(socket,
           scenario_copy_pending: nil,
           scenario_copy_status: :failed,
           scenario_copy_failure_source: source
         )}

      _ ->
        {:noreply, socket}
    end
  end

  def handle_event("restore_scenario", _params, socket) do
    clear_state =
      case socket.assigns.scenario_state_error do
        %Error{details: %{kind: :view}} -> URLState.clear_state(socket.assigns.current_uri)
        _ -> URLState.clear_overrides(socket.assigns.current_uri)
      end

    case clear_state do
      {:ok, uri} ->
        pending_edit = %{
          entry_id: socket.assigns.selected_entry && socket.assigns.selected_entry.id,
          drafts: %{},
          errors: %{},
          history_burst: nil
        }

        socket = assign(socket, :scenario_pending_edit, pending_edit)
        {:noreply, push_patch(socket, to: uri)}

      {:error, %Error{} = error} ->
        {:noreply, assign(socket, :scenario_state_error, error)}
    end
  end

  def handle_event("toggle_controls", _params, socket) do
    {:noreply, assign(socket, :controls_open, not socket.assigns.controls_open)}
  end

  def handle_event("close_controls", _params, socket) do
    {:noreply, assign(socket, :controls_open, false)}
  end

  def handle_event(_event, _params, socket), do: {:noreply, socket}

  defp accept_control_value(socket, control, control_name, name, value) do
    overrides =
      if value === control.value do
        Map.delete(socket.assigns.scenario_overrides, control_name)
      else
        Map.put(socket.assigns.scenario_overrides, control_name, value)
      end

    drafts = Map.delete(socket.assigns.scenario_drafts, name)
    errors = Map.delete(socket.assigns.scenario_errors, name)

    if overrides == socket.assigns.scenario_overrides do
      {:noreply,
       assign(socket,
         scenario_drafts: drafts,
         scenario_errors: errors,
         scenario_state_error: nil,
         scenario_copy_pending: nil,
         scenario_copy_status: nil,
         scenario_copy_failure_source: nil,
         scenario_render_controls:
           render_controls(socket.assigns.scenario_controls, overrides, drafts)
       )}
    else
      typed? = control.type in [:string, :integer, :float]
      replace? = typed? and socket.assigns.scenario_history_burst == name
      history_burst = if typed?, do: name, else: nil

      case URLState.patch(socket.assigns.current_uri, overrides, socket.assigns.scenario_controls) do
        {:ok, uri} ->
          pending_edit = %{
            entry_id: socket.assigns.selected_entry.id,
            drafts: drafts,
            errors: errors,
            history_burst: history_burst
          }

          socket =
            assign(socket,
              scenario_pending_edit: pending_edit,
              scenario_copy_pending: nil,
              scenario_copy_status: nil,
              scenario_copy_failure_source: nil
            )

          {:noreply, push_patch(socket, to: uri, replace: replace?)}

        {:error, %Error{} = error} ->
          {:noreply, assign(socket, :scenario_state_error, error)}
      end
    end
  end

  defp keep_invalid_draft(socket, controls, name, value, error) do
    drafts =
      if String.valid?(value),
        do: Map.put(socket.assigns.scenario_drafts, name, value),
        else: socket.assigns.scenario_drafts

    errors = Map.put(socket.assigns.scenario_errors, name, error)

    {:noreply,
     assign(socket,
       scenario_drafts: drafts,
       scenario_errors: errors,
       scenario_copy_pending: nil,
       scenario_copy_status: nil,
       scenario_copy_failure_source: nil,
       scenario_render_controls:
         render_controls(controls, socket.assigns.scenario_overrides, drafts)
     )}
  end

  defp control_event_value(values) when is_list(values) do
    case List.last(values) do
      value when is_binary(value) -> {:ok, value}
      _ -> {:error, ""}
    end
  end

  defp control_event_value(value) when is_binary(value), do: {:ok, value}
  defp control_event_value(_value), do: {:error, ""}

  @impl Phoenix.LiveView
  def render(assigns) do
    assigns =
      assigns
      |> Map.put_new(:selected_entry, nil)
      |> Map.put_new(:asset_base, nil)
      |> Map.put_new(:catalog_path, "/")
      |> Map.put_new(:csp_nonce_assign_key, :csp_nonce)

    ~H"""
    <link
      :if={@asset_base}
      rel="stylesheet"
      href={Fablebook.Assets.url(:css, @asset_base)}
      nonce={assigns[assigns.csp_nonce_assign_key]}
    />
    <link
      :if={@live_action != :canvas && @book_info && @book_info[:catalog_stylesheet]}
      rel="stylesheet"
      href={@book_info.catalog_stylesheet}
      nonce={assigns[assigns.csp_nonce_assign_key]}
    />
    <script
      :if={@asset_base}
      src={Fablebook.Assets.url(:js, @asset_base)}
      nonce={assigns[assigns.csp_nonce_assign_key]}
    ></script>

    <main
      :if={@live_action in [:catalog, :book, :journey, :journey_detail, :screen]}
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
        <a :if={!@book_info} class="catalog-brand" href={@catalog_path}>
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
          <ul :if={@catalog && @catalog.canon} class="book-view-list">
            <li class="nav-group">
              <h2 class="group-label">
                <.link
                  patch={foundations_path(@book_info)}
                  aria-current={if @book_view == "foundations", do: "page"}
                >
                  Foundations
                </.link>
              </h2>
              <ul class="nav-group-items">
                <li>
                  <.link
                    patch={foundations_path(@book_info)}
                    aria-current={if @book_view == "foundations", do: "page"}
                  >
                    Design system
                  </.link>
                </li>
                <li :for={{view, title} <- [
                  {"personas", "Personas"},
                  {"language", "Domain language"},
                  {"jobs", "Jobs to be done"}
                ]}>
                  <.link
                    patch={book_path(@book_info) <> "?view=" <> view}
                    aria-current={if @book_view == view, do: "page"}
                  >
                    {title}
                  </.link>
                </li>
              </ul>
            </li>
            <li
              :if={@journeys != []}
              id="journey-navigation"
              class="nav-group journey-navigation"
              phx-hook="FablebookJourneySteps"
            >
              <h2 id="journeys-heading" class="group-label">
                <.link
                  patch={journeys_path(@book_info)}
                  aria-current={if @book_view == "journeys", do: "page"}
                >
                  Journeys
                </.link>
              </h2>
              <ul class="nav-group-items journey-list">
                <li :for={journey <- sorted_journeys(@journeys)}>
                  <.link
                    patch={journey_detail_path(@book_info, journey)}
                    class="journey-link"
                    aria-current={
                      if @selected_journey && @selected_journey.id === journey.id, do: "page"
                    }
                  >
                    {journey.title}
                    <CatalogComponents.device_icons stories={journey_stories(journey, @catalog)} />
                  </.link>
                  <ul :if={journey.steps != []} class="journey-step-links">
                    <li :for={step <- journey.steps}>
                      <a
                        class="journey-step-link"
                        href={
                          journey_detail_path(@book_info, journey) <>
                            "#journey-step-#{step.number}"
                        }
                      >
                        {step.title}
                      </a>
                    </li>
                  </ul>
                </li>
              </ul>
            </li>
          </ul>
          <CatalogComponents.components
            :if={@catalog}
            catalog={@catalog}
            show_devices={true}
            previews={@component_previews}
            current_component={(@selected_screen && @selected_screen.id) || (@selected_story && @selected_story.id)}
            component_path={fn component -> component_path(@book_info, component) end}
          />
          <div
            id="catalog-appearance"
            class="catalog-appearance"
            phx-update="ignore"
            phx-hook="FablebookTheme"
          >
            <p id="catalog-appearance-label" class="group-label">Appearance</p>
            <div
              class="appearance-options"
              role="group"
              aria-labelledby="catalog-appearance-label"
            >
              <button
                type="button"
                class="appearance-option"
                data-theme-value="system"
                aria-pressed="true"
              >
                <svg viewBox="0 0 16 16" width="14" height="14" aria-hidden="true" focusable="false">
                  <path d="M2 3h12v8H2zM8 11v2m-3 0h6" />
                </svg>
                System
              </button>
              <button
                type="button"
                class="appearance-option"
                data-theme-value="light"
                aria-pressed="false"
              >
                <svg viewBox="0 0 16 16" width="14" height="14" aria-hidden="true" focusable="false">
                  <path d="M11 8a3 3 0 1 1-6 0 3 3 0 1 1 6 0M8 1v1m0 12v1M1 8h1m12 0h1M3 3l1 1m8 8 1 1M3 13l1-1m8-8 1-1" />
                </svg>
                Light
              </button>
              <button
                type="button"
                class="appearance-option"
                data-theme-value="dark"
                aria-pressed="false"
              >
                <svg viewBox="0 0 16 16" width="14" height="14" aria-hidden="true" focusable="false">
                  <path d="M14 10A6 6 0 0 1 6 2a6.2 6.2 0 1 0 8 8Z" />
                </svg>
                Dark
              </button>
            </div>
          </div>
        </nav>
      </aside>

      <section class="catalog-main" aria-label="Book content">
        <.unavailable_state :if={@unavailable} book_info={@book_info} catalog_path={@catalog_path} />

        <section :if={@book_view} class="book-view">
          <header class="screen-heading">
            <h1 :if={@book_view == "journeys"} id="book-overview-journeys-heading">Journeys</h1>
            <h1 :if={@book_view == "overview"}>{@book_info.title}</h1>
            <h1 :if={@book_view == "foundations"}>Design system</h1>
            <h1 :if={@book_view == "language"}>Domain language</h1>
            <h1 :if={@book_view == "personas"}>Personas</h1>
            <h1 :if={@book_view == "jobs"}>Jobs to be done</h1>
            <p :if={@book_view == "overview"} class="book-description">{@book_info.description}</p>
            <p :if={@book_view == "journeys"} class="book-description">
              A job shown end to end as an ordered set of Scenarios.
            </p>
            <p
              :if={
                @book_view == "journeys" && @journeys != [] &&
                  Enum.any?(@journeys, &(&1.status != "confirmed"))
              }
              class="journey-proposal-note"
            >
              Entries marked proposal or assumed await a person's confirmation.
            </p>
          </header>

          <p :if={@book_view == "journeys" && @journeys == []} class="book-overview-empty">
            No Journeys are listed for this Book.
          </p>

          <ul :if={@book_view == "journeys" && @journeys != []} class="journey-entry-list">
            <li :for={journey <- sorted_journeys(@journeys)}>
              <article class="journey-entry-card">
                <h2 class="journey-entry-title">
                  <.link patch={journey_detail_path(@book_info, journey)}>{journey.title}</.link>
                </h2>
                <p class="journey-entry-meta">
                  <span>Job: {journey_job_title(@catalog, journey)} · {step_count(journey)}</span>
                  <span class="journey-status" data-status={journey.status}>{journey.status}</span>
                </p>
                <p class="journey-entry-description">{journey.body}</p>
                <.journey_people catalog={@catalog} info={@book_info} journey={journey} />
              </article>
            </li>
          </ul>

          <div :if={@book_view == "overview"} class="book-overview-collections">
            <section
              class="book-overview-collection"
              aria-labelledby="book-overview-journeys-heading"
            >
              <h2 id="book-overview-journeys-heading" class="group-label">Journeys</h2>
              <p :if={@journeys == []} class="book-overview-empty">
                No Journeys are listed for this Book.
              </p>
              <ul :if={@journeys != []} class="book-overview-journeys">
                <li :for={journey <- sorted_journeys(@journeys)}>
                  <article class="journey-entry-card">
                    <h3 class="journey-entry-title">
                      <.link
                        class="book-overview-journey"
                        patch={journey_detail_path(@book_info, journey)}
                      >
                        {journey.title}
                      </.link>
                    </h3>
                    <p class="journey-entry-meta">
                      <span>
                        Job: {journey_job_title(@catalog, journey)} · {step_count(journey)}
                      </span>
                      <span class="journey-status" data-status={journey.status}>
                        {journey.status}
                      </span>
                    </p>
                    <p class="journey-entry-description">{journey.body}</p>
                  </article>
                </li>
              </ul>
            </section>

            <CatalogComponents.overview
              :if={@catalog}
              catalog={@catalog}
              component_path={fn component -> component_path(@book_info, component) end}
            />
          </div>

          <CatalogComponents.Foundations.foundations
            :if={@book_view in ["foundations", "personas", "language", "jobs"] && @catalog && @catalog.canon}
            catalog={@catalog}
            canon={@catalog.canon}
            sections={foundation_sections(@book_view)}
            scenario_path={fn entry -> book_path(@book_info, entry) end}
            persona_path={fn id -> persona_path(@book_info, id) end}
            journey_path={fn journey, step -> journey_step_path(@book_info, journey, step) end}
          />
        </section>

        <section :if={@selected_journey} class="journey-view">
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
                <li><span aria-current="page">{@selected_journey.title}</span></li>
              </ol>
            </nav>
            <h1>{@selected_journey.title}</h1>
            <p class="screen-description">{@selected_journey.body}</p>
            <.journey_people catalog={@catalog} info={@book_info} journey={@selected_journey} />
            <p class="journey-meta">
              <span>Job: {journey_job_title(@catalog, @selected_journey)}</span>
              <span class="journey-status" data-status={@selected_journey.status}>
                {@selected_journey.status}
              </span>
            </p>
            <p :if={@selected_journey.status != "confirmed"} class="journey-proposal-note">
              Entries marked proposal or assumed await a person's confirmation.
            </p>
          </header>

          <section class="journey-steps" aria-labelledby="journey-steps-heading">
            <h2 id="journey-steps-heading">Steps</h2>
            <ul class="journey-step-index">
              <li :for={step <- @selected_journey.steps}>
                <a href={"#journey-step-#{step.number}"}>
                  <span class="journey-step-index-number">{step.number}</span>
                  <span>{step.title}</span>
                </a>
              </li>
            </ul>
            <ul class="journey-step-list">
              <li :for={step <- @selected_journey.steps} class="journey-step">
                <div class="journey-step-heading">
                  <h3 id={"journey-step-#{step.number}"} tabindex="-1">
                    {step.title}
                  </h3>
                  <.journey_persona
                    :for={id <- step_personas(step)}
                    catalog={@catalog}
                    info={@book_info}
                    id={id}
                  />
                </div>
                <p :if={step.description} class="journey-step-description">{step.description}</p>
                <p class="journey-step-scenario">
                  Scenario:
                  <.link
                    class="journey-step-scenario-link"
                    patch={book_path(@book_info, step.scenario)}
                  >
                    {step.scenario.title}
                  </.link>
                </p>
                <iframe
                  class={["journey-step-frame", phone_only?(@catalog, step) && "is-phone"]}
                  loading="lazy"
                  title={step.scenario.title}
                  src={
                    canvas_src(
                      Map.get(assigns, :canvas_signer),
                      canvas_path(@book_info, step.scenario)
                    )
                  }
                />
                <p class="journey-step-action-row">
                  <.link
                    :if={step.action}
                    class="journey-step-action"
                    href={"#journey-step-#{step.number + 1}"}
                  >
                    {step.action}
                  </.link>
                  <span :if={!step.action} class="journey-step-terminal">End of journey.</span>
                </p>
              </li>
            </ul>
          </section>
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
          </header>

          <section class="journey-scenarios" aria-labelledby="journey-scenarios-heading">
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

        <section
          :if={!@journey_overview && @selected_entry && @selected_story}
          id="screen-view"
          phx-hook="FablebookStates"
          class="screen-view"
          phx-window-keydown="close_controls"
          phx-key="Escape"
        >
          <header class="screen-heading">
            <div class="screen-heading-row">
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
                    <h1 aria-current="page">{CatalogComponents.component_label(@selected_screen)}</h1>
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
                  <li :if={!@selected_screen}>
                    <h1 aria-current="page">{@selected_entry.title}</h1>
                  </li>
                </ol>
              </nav>

              <div class="screen-toolbar-controls">
                <div class="view-controls" role="group" aria-label="Viewport">
                  <.link
                    :for={{device, label, width} <- CatalogComponents.story_viewports(@selected_story)}
                    patch={
                      view_path(
                        @current_uri,
                        @scenario_view_state,
                        @scenario_overrides,
                        @scenario_controls,
                        %{"vw" => width}
                      )
                    }
                    class="view-control"
                    aria-current={if viewport_current?(@scenario_view_state, width), do: "true"}
                  >
                    <CatalogComponents.viewport_icon device={device} />
                    {label}
                  </.link>
                </div>

                <div class="view-stepping" role="group" aria-label="Step through scenarios">
                  <%= for {direction, arrow, entry} <- [
                    {"previous", "←", previous_scenario(@selected_story, @selected_entry)},
                    {"next", "→", next_scenario(@selected_story, @selected_entry)}
                  ] do %>
                    <.link
                      :if={entry}
                      patch={
                        entry_path(
                          @book_info,
                          @selected_screen,
                          entry,
                          @scenario_view_state,
                          @scenario_overrides,
                          @scenario_controls
                        )
                      }
                      class="view-step"
                      data-scenario-step={direction}
                      aria-label={"#{String.capitalize(direction)} scenario: #{entry.title}"}
                    >
                      {arrow}
                    </.link>
                    <button
                      :if={!entry}
                      type="button"
                      disabled
                      class="view-step"
                      data-scenario-step={direction}
                      aria-label={"#{String.capitalize(direction)} scenario"}
                    >
                      {arrow}
                    </button>
                  <% end %>
                </div>

                <button
                  id="scenario-attrs-toggle"
                  class="scenario-attrs-toggle"
                  type="button"
                  aria-controls="scenario-inspector"
                  aria-expanded={to_string(@controls_open)}
                  phx-click="toggle_controls"
                >
                  Controls
                </button>
              </div>
            </div>

            <p :if={!@selected_screen} class="screen-description">
              {@selected_entry.description}
            </p>

            <nav :if={@selected_screen} class="screen-states" aria-labelledby="screen-states-heading">
              <h2 id="screen-states-heading" class="visually-hidden">Screen states</h2>
              <ul data-scroll-strip>
                <li :for={entry <- @selected_story.scenarios}>
                  <.link
                    patch={
                      entry_path(
                        @book_info,
                        @selected_screen,
                        entry,
                        @scenario_view_state,
                        @scenario_overrides,
                        @scenario_controls
                      )
                    }
                    class="screen-state-option"
                    aria-current={if entry.id === @selected_entry.id, do: "page"}
                  >
                    <span class="screen-state-title">{entry.title}</span>
                    <span class="visually-hidden">{entry.description}</span>
                  </.link>
                </li>
              </ul>
            </nav>

            <nav
              :if={!@selected_screen}
              id="scenario-navigation"
              class="scenario-navigation"
              aria-labelledby="scenario-navigation-heading"
            >
              <h2 id="scenario-navigation-heading" class="scenario-navigation-label visually-hidden">
                Scenarios
              </h2>
              <ul data-scroll-strip>
                <li :for={{group, entries} <- @selected_story.scenario_groups} class="scenario-group">
                  <h3 :if={group} class="scenario-option-group visually-hidden">{group}</h3>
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
            <section
              id="scenario-inspector"
              class={"scenario-inspector" <> if(@controls_open, do: " is-open", else: "")}
              aria-labelledby="scenario-attrs-heading"
              data-scenario-inspector
            >
              <header class="scenario-inspector-header">
                <h2 id="scenario-attrs-heading">Controls</h2>
                <span :if={map_size(@scenario_overrides) > 0} class="scenario-edited">Edited</span>
                <button
                  :if={map_size(@scenario_overrides) > 0 || @scenario_state_error}
                  class="scenario-restore"
                  type="button"
                  phx-click="restore_scenario"
                >
                  Restore scenario
                </button>
                <button
                  class="scenario-inspector-close"
                  type="button"
                  phx-click="close_controls"
                  aria-label="Close Controls"
                >
                  ×
                </button>
              </header>
              <p :if={@scenario_state_error} class="scenario-state-error" role="alert">
                {@scenario_state_error.message}
              </p>
              <div :if={@scenario_render_controls == []} class="scenario-attrs-empty">
                <p class="scenario-attrs-empty-heading">This Scenario has no editable attrs.</p>
                <p>Select a Scenario with declared attrs to edit them here.</p>
              </div>
              <form
                :for={control <- @scenario_render_controls}
                id={"scenario-control-#{control.name_string}"}
                class="scenario-control-form"
                phx-change="scenario_control"
              >
                <label for={"scenario-control-input-#{control.name_string}"}>{control.label}</label>
                <input type="hidden" name="name" value={control.name_string} />
                <input
                  :if={control.type == :boolean}
                  type="hidden"
                  name="value"
                  value="false"
                />
                <input
                  :if={control.type == :boolean}
                  id={"scenario-control-input-#{control.name_string}"}
                  class="scenario-boolean-input"
                  name="value"
                  type="checkbox"
                  value="true"
                  checked={control.input_value == "true"}
                  aria-invalid={if @scenario_errors[control.name_string], do: "true"}
                  aria-describedby={
                    if @scenario_errors[control.name_string],
                      do: "scenario-control-error-#{control.name_string}"
                  }
                />
                <select
                  :if={control.type in [:select, :preset]}
                  id={"scenario-control-input-#{control.name_string}"}
                  name="value"
                  value={control.input_value}
                  aria-invalid={if @scenario_errors[control.name_string], do: "true"}
                  aria-describedby={
                    if @scenario_errors[control.name_string],
                      do: "scenario-control-error-#{control.name_string}"
                  }
                >
                  <option
                    :if={@scenario_errors[control.name_string]}
                    value={control.input_value}
                    selected
                  >
                    Invalid value: {Map.get(@scenario_drafts, control.name_string, "")}
                  </option>
                  <option
                    :for={option <- control.options}
                    value={option.key}
                    selected={option.key == control.input_value}
                  >
                    {option.label}
                  </option>
                </select>
                <input
                  :if={control.type in [:string, :integer, :float]}
                  id={"scenario-control-input-#{control.name_string}"}
                  name="value"
                  type="text"
                  inputmode={input_mode(control.type)}
                  value={control.input_value}
                  phx-debounce="120"
                  phx-blur="scenario_control_blur"
                  aria-invalid={if @scenario_errors[control.name_string], do: "true"}
                  aria-describedby={
                    if @scenario_errors[control.name_string],
                      do: "scenario-control-error-#{control.name_string}"
                  }
                />
                <p
                  id={"scenario-control-error-#{control.name_string}"}
                  class="scenario-control-error"
                  aria-live="polite"
                  aria-atomic="true"
                >
                  {if error = @scenario_errors[control.name_string], do: error.message}
                </p>
              </form>
              <section class="scenario-copy-panel" aria-label="Draft Scenario copy">
                <button
                  id="scenario-copy-action"
                  class="scenario-copy-action"
                  type="button"
                  phx-click="copy_scenario"
                  phx-hook="FablebookCopyScenario"
                  data-copy-source={@scenario_copy_source}
                  disabled={
                    !is_binary(@scenario_copy_source) || map_size(@scenario_errors) > 0 ||
                      !is_nil(@scenario_copy_pending)
                  }
                  aria-busy={if(is_nil(@scenario_copy_pending), do: "false", else: "true")}
                  aria-describedby={
                    if map_size(@scenario_errors) > 0, do: "scenario-copy-hint"
                  }
                >
                  Copy as scenario
                </button>
                <p
                  :if={map_size(@scenario_errors) > 0}
                  id="scenario-copy-hint"
                  class="scenario-copy-hint"
                >
                  Correct the invalid attr before copying the Scenario.
                </p>
                <p :if={@scenario_copy_status == :copied} class="scenario-copy-success" role="status">
                  Copied
                </p>
                <div
                  :if={@scenario_copy_status == :failed}
                  class="scenario-copy-failure"
                  aria-labelledby="scenario-copy-source-heading"
                >
                  <p role="alert">
                    Could not copy the Scenario text. Select and copy it from the displayed code.
                  </p>
                  <h3 id="scenario-copy-source-heading">Scenario source</h3>
                  <pre
                    class="scenario-copy-source"
                    role="region"
                    aria-labelledby="scenario-copy-source-heading"
                    tabindex="0"
                  ><code>{@scenario_copy_failure_source}</code></pre>
                </div>
              </section>

              <section class="scenario-shortcuts" aria-labelledby="scenario-shortcuts-heading">
                <h3 id="scenario-shortcuts-heading">Keyboard</h3>
                <dl>
                  <div>
                    <dt><kbd>?</kbd></dt>
                    <dd>Open or close Controls</dd>
                  </div>
                  <div>
                    <dt><kbd>←</kbd><kbd>→</kbd></dt>
                    <dd>Previous or next state</dd>
                  </div>
                  <div>
                    <dt><kbd>Esc</kbd></dt>
                    <dd>Close Controls</dd>
                  </div>
                </dl>
              </section>
            </section>

          </header>

          <section
            class="canvas-shell"
            data-viewport={viewport_value(@scenario_view_state)}
            aria-label={"Preview: #{@selected_entry.title}"}
          >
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
              data-viewport={viewport_value(@scenario_view_state)}
              title={"#{@book_info.title} — #{@selected_entry.title}"}
              src={
                canvas_src(
                  Map.get(assigns, :canvas_signer),
                  canvas_path(
                    @book_info,
                    @selected_entry,
                    @scenario_view_state,
                    @scenario_overrides,
                    @scenario_controls
                  )
                )
              }
            />
            <ol
              :if={Map.get(assigns, :canvas_event_log, []) != []}
              id="workbench-event-log"
              hidden
              role="log"
              data-workbench-event-log
            >
              <li :for={entry <- @canvas_event_log}>{CanvasLog.text(entry)}</li>
            </ol>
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
        :if={!is_nil(@scenario_result) and not token_rejected?(Map.get(assigns, :canvas_render))}
        id="canvas-screen"
        phx-hook="FablebookCanvas"
        data-screen={@scenario_id}
        data-render-mode={Render.mode(@selected_entry)}
      >
        <%= case Map.get(assigns, :canvas_render, :inline) do %>
          <% {:markup, html} -> %>
            {Phoenix.HTML.raw(html)}

          <% :inline -> %>
            <%= case render_canvas(@selected_entry, @scenario_result) do %>
              <% {:ok, rendered} -> %>
                {rendered}

              <% {:error, _error} -> %>
                <.unavailable_state book_info={@book_info} catalog_path={@catalog_path} />
            <% end %>

          <% {:error, %Error{type: type} = error} when type in [:render_failed, :render_timeout, :render_memory_exceeded] -> %>
            <.error_panel error={error} />

          <% _other -> %>
            <.unavailable_state book_info={@book_info} catalog_path={@catalog_path} />
        <% end %>
      </div>
      <div
        :if={Map.get(assigns, :canvas_event_log, []) != []}
        id="canvas-event-log"
        hidden
        data-canvas-event-log
      >
        <p :for={entry <- @canvas_event_log}>{CanvasLog.text(entry)}</p>
      </div>
      <main :if={@unavailable} class="unavailable-page">
        <.unavailable_state book_info={@book_info} catalog_path={@catalog_path} />
      </main>
      <main
        :if={token_rejected?(Map.get(assigns, :canvas_render))}
        class="unavailable-page"
        data-canvas-token-error
      >
        <.error_panel error={elem(@canvas_render, 1)} />
      </main>
    </div>

    <main :if={@live_action == :unavailable} class="unavailable-page">
      <.unavailable_state book_info={@book_info} catalog_path={@catalog_path} />
    </main>
    """
  end

  defp assign_defaults(socket, book_module) do
    socket
    |> assign(
      book_module: book_module,
      book_info: nil,
      catalog: nil,
      catalog_membership: nil,
      stories: [],
      journeys: [],
      scenarios: [],
      selected_entry: nil,
      selected_story: nil,
      selected_journey: nil,
      selected_screen: nil,
      book_view: nil,
      book_view_pending_patch: nil,
      journey_overview: false,
      scenario_result: nil,
      canvas_render: nil,
      canvas_topic: nil,
      canvas_topic_id: nil,
      canvas_signer: nil,
      canvas_event_log: [],
      canvas_home: nil,
      scenario_base_result: nil,
      scenario_controls: [],
      scenario_render_controls: [],
      scenario_view_state: %{},
      controls_open: false,
      scenario_overrides: %{},
      scenario_drafts: %{},
      scenario_errors: %{},
      scenario_state_error: nil,
      scenario_copy_source: nil,
      scenario_copy_pending: nil,
      scenario_copy_status: nil,
      scenario_copy_failure_source: nil,
      scenario_pending_edit: nil,
      scenario_history_burst: nil,
      scenario_id: nil,
      unavailable: false,
      empty_book: false,
      component_previews: %{},
      current_params: %{},
      current_uri: nil,
      asset_base: nil,
      catalog_path: "/",
      csp_nonce_assign_key: :csp_nonce,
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
        journeys: catalog.journeys,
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
    socket = socket |> assign(:selected_screen, nil) |> assign(:selected_journey, nil)

    case socket.assigns.live_action do
      :screen -> assign_screen(params, uri, socket)
      :catalog -> assign_catalog(params, uri, socket)
      :book -> assign_book(params, uri, socket)
      :journey -> assign_journey(params, uri, socket)
      :journey_detail -> assign_journey_detail(params, uri, socket)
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

  defp assign_book_selection(%{"view" => "foundations"}, uri, socket, catalog, info) do
    cond do
      is_nil(catalog.canon) ->
        socket
        |> assign_book_view(catalog, info, "overview")
        |> assign(:book_view_pending_patch, book_overview_path(info))

      canonical_book_view_uri?(uri, info, "foundations") ->
        assign_book_view(socket, catalog, info, "foundations")

      true ->
        unavailable_socket(socket)
    end
  end

  defp assign_book_selection(%{"view" => view}, uri, socket, catalog, info)
       when view in ["overview", "journeys", "language", "people", "personas", "jobs"] do
    if canonical_book_view_uri?(uri, info, view) do
      view = if view == "people", do: "personas", else: view
      assign_book_view(socket, catalog, info, view)
    else
      unavailable_socket(socket)
    end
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
      page_title: book_view_title(info, view)
    )
  end

  defp book_view_title(info, "journeys"), do: "#{info.title} — Journeys"
  defp book_view_title(info, "foundations"), do: "#{info.title} — Design system"
  defp book_view_title(info, "language"), do: "#{info.title} — Domain language"
  defp book_view_title(info, "personas"), do: "#{info.title} — Personas"
  defp book_view_title(info, "jobs"), do: "#{info.title} — Jobs to be done"

  defp book_view_title(info, _view), do: info.title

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

  defp assign_journey_detail(%{"book_id" => book_id, "journey_id" => journey_id}, uri, socket) do
    with %{book: _book} = catalog when not is_nil(catalog) <- socket.assigns.catalog,
         {:ok, info} <- Fablebook.Catalog.resolve_book(catalog, book_id),
         journey when not is_nil(journey) <- Enum.find(catalog.journeys, &(&1.id === journey_id)),
         true <- canonical_journey_detail_uri?(uri, info, journey) do
      assign(socket,
        catalog: catalog,
        book_info: info,
        stories: catalog.stories,
        journeys: catalog.journeys,
        scenarios: scenario_entries(catalog),
        selected_entry: nil,
        selected_story: nil,
        selected_journey: journey,
        book_view: nil,
        journey_overview: false,
        unavailable: false,
        empty_book: false,
        page_title: "#{info.title} — #{journey.title}"
      )
    else
      _ -> unavailable_socket(socket)
    end
  end

  defp assign_journey_detail(_params, _uri, socket), do: unavailable_socket(socket)

  defp assign_journey_selection(socket, catalog, info, story, nil),
    do: assign_journey_overview(socket, catalog, info, story)

  defp assign_journey_selection(socket, catalog, info, story, scenario_id) do
    case select_entry(story.scenarios, scenario_id) do
      nil -> unavailable_socket(socket)
      entry -> assign_workbench(socket, catalog, info, entry)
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
      story = Enum.find(catalog.stories, &(&1.id === entry.story_id))
      base_result = prepare_canvas(entry)
      controls = scenario_controls(story, base_result)

      assign(socket,
        catalog: catalog,
        book_info: info,
        stories: catalog.stories,
        scenarios: scenario_entries(catalog),
        selected_entry: entry,
        selected_story: story,
        scenario_base_result: base_result,
        scenario_controls: controls,
        scenario_render_controls: render_controls(controls, %{}, %{}),
        scenario_view_state: %{},
        scenario_overrides: %{},
        scenario_drafts: %{},
        scenario_errors: %{},
        scenario_state_error: nil,
        scenario_copy_source: draft_scenario_source(entry, controls, %{}),
        scenario_copy_pending: nil,
        scenario_copy_status: nil,
        scenario_copy_failure_source: nil,
        scenario_result: base_result,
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
    base_result = prepare_canvas(selected_entry)
    controls = scenario_controls(selected_story, base_result)

    assign(socket,
      catalog: catalog,
      book_info: info,
      stories: catalog.stories,
      scenarios: scenario_entries(catalog),
      selected_entry: selected_entry,
      selected_story: selected_story,
      scenario_base_result: base_result,
      scenario_controls: controls,
      scenario_render_controls: render_controls(controls, %{}, %{}),
      scenario_view_state: %{},
      scenario_overrides: %{},
      scenario_drafts: %{},
      scenario_errors: %{},
      scenario_state_error: nil,
      scenario_copy_source: draft_scenario_source(selected_entry, controls, %{}),
      scenario_copy_pending: nil,
      scenario_copy_status: nil,
      scenario_copy_failure_source: nil,
      scenario_result: base_result,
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

  defp book_path(info), do: "#{info.path}/book/#{info.id}"

  defp book_overview_path(info), do: "#{book_path(info)}?view=overview"

  defp journeys_path(info), do: "#{book_path(info)}?view=journeys"

  defp foundations_path(info), do: "#{book_path(info)}?view=foundations"

  defp foundation_sections("foundations"), do: [:tokens, :contrast]
  defp foundation_sections("language"), do: [:glossary]
  defp foundation_sections("personas"), do: [:personas]
  defp foundation_sections("jobs"), do: [:jobs]

  defp book_path(info, entry) do
    "#{journey_path(info, %{id: entry.story_id})}?scenario=#{URI.encode_www_form(entry.id)}"
  end

  defp journey_path(info, story) do
    "#{book_path(info)}/journey/#{URI.encode_www_form(story.id)}"
  end

  defp journey_detail_path(info, journey) do
    "#{book_path(info)}/journeys/#{URI.encode_www_form(journey.id)}"
  end

  defp journey_step_path(info, journey, nil), do: journey_detail_path(info, journey)

  defp journey_step_path(info, journey, step),
    do: journey_detail_path(info, journey) <> "#journey-step-#{step}"

  defp sorted_journeys(journeys), do: Enum.sort_by(journeys, &{&1.title || "", &1.id})

  defp step_count(%{steps: steps}) do
    count = length(steps)
    "#{count} step" <> if(count == 1, do: "", else: "s")
  end

  defp journey_job_title(%{canon: %{entries: entries}}, journey) do
    case Enum.find(entries, &(&1.kind == "job" and &1.id == journey.job_id)) do
      %{data: %{"title" => title}} when is_binary(title) -> title
      _ -> journey.job_id
    end
  end

  defp persona_path(info, id) do
    book_path(info) <> "?view=personas#canon-" <> URI.encode_www_form(id)
  end

  defp step_personas(step) do
    for %{kind: :persona, id: id} <- step.scenario.citations, do: id
  end

  defp journey_people(assigns) do
    ids = assigns.journey.provenance_ids ++ Enum.flat_map(assigns.journey.steps, &step_personas/1)
    assigns = assign(assigns, :ids, Enum.uniq(ids))

    ~H"""
    <div :if={@ids != []} class="journey-people">
      <.journey_persona :for={id <- @ids} catalog={@catalog} info={@info} id={id} />
    </div>
    """
  end

  defp journey_persona(assigns) do
    persona =
      Enum.find(assigns.catalog.canon.entries, &(&1.kind == "persona" and &1.id == assigns.id))

    illustrations = Map.get(assigns.catalog.book, :persona_illustrations, %{})
    assigns = assign(assigns, persona: persona, illustration: illustrations[assigns.id])

    ~H"""
    <a :if={@persona} class="journey-persona" href={persona_path(@info, @id)}>
      <span :if={@illustration} class="job-avatar">{@illustration.(%{})}</span>
      {@persona.data["who"] || @id}
    </a>
    """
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
    parsed.path === screen_path(info, screen) and canonical_query?(parsed.query, expected_query)
  end

  defp canvas_path(info, entry) do
    "#{info.path}/canvas/#{info.id}/#{URI.encode_www_form(entry.story_id)}/#{URI.encode_www_form(entry.id)}"
  end

  defp canvas_path(info, entry, view_state, overrides, controls) do
    path = canvas_path(info, entry)

    case URLState.patch_state(path, view_state, overrides, controls) do
      {:ok, uri} -> uri
      {:error, _error} -> path
    end
  end

  defp view_path(nil, _view, _overrides, _controls, _changes), do: "#"

  defp view_path(uri, view, overrides, controls, changes) do
    case URLState.patch_state(uri, Map.merge(view, changes), overrides, controls) do
      {:ok, path} -> path
      {:error, _error} -> uri
    end
  end

  defp entry_path(info, screen, entry, view, overrides, controls) do
    base = if screen, do: scenario_path(info, screen, entry), else: book_path(info, entry)

    case URLState.patch_state(base, view, overrides, controls) do
      {:ok, path} -> path
      {:error, _error} -> base
    end
  end

  defp phone_only?(catalog, step) do
    story = Enum.find(catalog.stories, &(&1.id == step.scenario.story_id))
    story && match?([{:phone, _, _}], CatalogComponents.story_viewports(story))
  end

  defp journey_stories(journey, catalog) do
    ids = for %{scenario: %{story_id: id}} <- journey.steps, do: id
    Enum.filter(Map.get(catalog || %{}, :stories, []), &(&1.id in ids))
  end

  defp clamp_view_state(view, story) do
    widths = Enum.map(CatalogComponents.story_viewports(story), &elem(&1, 2))
    [width | _rest] = widths

    if Map.get(view, "vw", "fill") in widths, do: view, else: Map.put(view, "vw", width)
  end

  defp viewport_current?(view, width), do: Map.get(view, "vw", "fill") == width

  defp viewport_value(view) do
    case Map.get(view, "vw", "fill") do
      "390" -> "phone"
      "834" -> "tablet"
      "1280" -> "laptop"
      _ -> "fill"
    end
  end

  defp previous_scenario(story, entry) do
    {previous, _next} = scenario_neighbors(story, entry)
    previous
  end

  defp next_scenario(story, entry) do
    {_previous, next} = scenario_neighbors(story, entry)
    next
  end

  defp scenario_neighbors(story, entry) do
    scenarios = story.scenarios
    index = Enum.find_index(scenarios, &(&1.id == entry.id)) || 0
    previous = if index > 0, do: Enum.at(scenarios, index - 1)
    {previous, Enum.at(scenarios, index + 1)}
  end

  defp canonical_book_uri?(uri, info, entry, scenario_query?) do
    parsed = URI.parse(uri)

    expected_query =
      if scenario_query?, do: "scenario=#{URI.encode_www_form(entry.id)}", else: nil

    parsed.path === book_path(info) and canonical_query?(parsed.query, expected_query)
  end

  defp canonical_empty_book_uri?(uri, info) do
    parsed = URI.parse(uri)
    parsed.path === book_path(info) and canonical_query?(parsed.query, nil)
  end

  defp canonical_book_view_uri?(uri, info, view) do
    parsed = URI.parse(uri)
    parsed.path === book_path(info) and canonical_query?(parsed.query, "view=#{view}")
  end

  defp canonical_journey_uri?(uri, info, story, scenario_id) do
    parsed = URI.parse(uri)

    expected_query =
      if is_binary(scenario_id), do: "scenario=#{URI.encode_www_form(scenario_id)}", else: nil

    parsed.path === journey_path(info, story) and canonical_query?(parsed.query, expected_query)
  end

  defp canonical_journey_detail_uri?(uri, info, journey) do
    parsed = URI.parse(uri)
    parsed.path === journey_detail_path(info, journey) and canonical_query?(parsed.query, nil)
  end

  defp canonical_canvas_uri?(uri, info, entry) do
    parsed = URI.parse(uri)
    parsed.path === canvas_path(info, entry) and canonical_query?(parsed.query, nil)
  end

  defp canonical_catalog_uri?(uri, info) do
    parsed = URI.parse(uri)
    parsed.path === info.path and canonical_query?(parsed.query, nil)
  end

  defp canonical_query?(query, expected) do
    URLState.without_state?(query, expected)
  end

  defp assign_scenario_url_state(%{assigns: %{selected_entry: nil}} = socket, _pending_edit) do
    assign(socket,
      scenario_base_result: nil,
      scenario_result: nil,
      scenario_controls: [],
      scenario_render_controls: [],
      scenario_view_state: %{},
      controls_open: false,
      scenario_overrides: %{},
      scenario_drafts: %{},
      scenario_errors: %{},
      scenario_state_error: nil,
      scenario_copy_source: nil,
      scenario_copy_pending: nil,
      scenario_copy_status: nil,
      scenario_copy_failure_source: nil,
      scenario_pending_edit: nil,
      scenario_history_burst: nil
    )
  end

  defp assign_scenario_url_state(socket, pending_edit) do
    controls = socket.assigns.scenario_controls
    entry_id = socket.assigns.selected_entry.id

    pending_edit =
      if is_map(pending_edit) and pending_edit.entry_id === entry_id, do: pending_edit

    drafts = if pending_edit, do: pending_edit.drafts, else: %{}
    errors = if pending_edit, do: pending_edit.errors, else: %{}
    history_burst = if pending_edit, do: pending_edit.history_burst, else: nil

    view_state_result = URLState.decode_view_state(socket.assigns.current_uri)
    overrides_result = URLState.decode_overrides_from_uri(socket.assigns.current_uri, controls)

    case {view_state_result, overrides_result} do
      {{:ok, %{view: view_state}}, {:ok, overrides}} ->
        view_state = clamp_view_state(view_state, socket.assigns.selected_story)

        assign(socket,
          scenario_result: apply_overrides(socket.assigns.scenario_base_result, overrides),
          scenario_view_state: view_state,
          scenario_overrides: overrides,
          scenario_drafts: drafts,
          scenario_errors: errors,
          scenario_state_error: nil,
          scenario_copy_source:
            draft_scenario_source(socket.assigns.selected_entry, controls, overrides),
          scenario_copy_pending: nil,
          scenario_copy_status: nil,
          scenario_copy_failure_source: nil,
          scenario_render_controls: render_controls(controls, overrides, drafts),
          scenario_pending_edit: nil,
          scenario_history_burst: history_burst
        )

      {{:ok, %{view: view_state}}, {:error, %Error{} = error}} ->
        view_state = clamp_view_state(view_state, socket.assigns.selected_story)

        assign(socket,
          scenario_result: socket.assigns.scenario_base_result,
          scenario_view_state: view_state,
          scenario_overrides: %{},
          scenario_drafts: drafts,
          scenario_errors: errors,
          scenario_state_error: error,
          scenario_copy_source:
            draft_scenario_source(socket.assigns.selected_entry, controls, %{}),
          scenario_copy_pending: nil,
          scenario_copy_status: nil,
          scenario_copy_failure_source: nil,
          scenario_render_controls: render_controls(controls, %{}, drafts),
          scenario_pending_edit: nil,
          scenario_history_burst: history_burst
        )

      {{:error, %Error{} = error}, _overrides_result} ->
        assign(socket,
          scenario_result: socket.assigns.scenario_base_result,
          scenario_view_state: %{},
          scenario_overrides: %{},
          scenario_drafts: drafts,
          scenario_errors: errors,
          scenario_state_error: error,
          scenario_copy_source:
            draft_scenario_source(socket.assigns.selected_entry, controls, %{}),
          scenario_copy_pending: nil,
          scenario_copy_status: nil,
          scenario_copy_failure_source: nil,
          scenario_render_controls: render_controls(controls, %{}, drafts),
          scenario_pending_edit: nil,
          scenario_history_burst: history_burst
        )
    end
  end

  defp scenario_controls(%{controls: definitions}, {:ok, %{scenario: scenario}})
       when is_map(scenario) do
    attrs =
      case Map.get(scenario, :attrs) do
        values when is_map(values) and not is_struct(values) -> values
        _ -> scenario
      end

    Cast.declarations(definitions, attrs)
  end

  defp scenario_controls(_story, _result), do: []

  defp render_controls(controls, overrides, drafts) do
    Enum.map(controls, fn control ->
      input_value =
        case Map.fetch(drafts, control.name_string) do
          {:ok, draft} ->
            draft

          :error ->
            Cast.form_value(
              controls,
              control.name,
              Map.get(overrides, control.name, control.value)
            )
        end

      Map.put(control, :input_value, input_value)
    end)
  end

  defp draft_scenario_source(%{title: title}, controls, overrides) do
    case DraftScenario.generate(title, controls, overrides) do
      {:ok, source} -> source
      {:error, %Error{}} -> nil
    end
  end

  defp draft_scenario_source(_entry, _controls, _overrides), do: nil

  defp input_mode(:integer), do: "numeric"
  defp input_mode(:float), do: "decimal"
  defp input_mode(_type), do: "text"

  defp apply_overrides({:ok, %{scenario: scenario} = prepared}, overrides)
       when is_map(scenario) do
    scenario =
      case Map.get(scenario, :attrs) do
        attrs when is_map(attrs) and not is_struct(attrs) ->
          Map.put(scenario, :attrs, Map.merge(attrs, overrides))

        _ ->
          Map.merge(scenario, overrides)
      end

    {:ok, %{prepared | scenario: scenario}}
  end

  defp apply_overrides(base_result, _overrides), do: base_result

  defp catalog_path(asset_base) when is_binary(asset_base),
    do: String.replace_suffix(asset_base, "/assets", "")

  defp catalog_path(_asset_base), do: "/"

  attr :book_info, :map, default: nil
  attr :catalog_path, :string, required: true

  defp unavailable_state(assigns) do
    assigns = assign(assigns, :unavailable_message, @unavailable)

    ~H"""
    <section class="unavailable-state" role="status" aria-live="polite">
      <h1>Screen unavailable</h1>
      <p>{@unavailable_message}</p>
      <a class="text-link" href={@catalog_path}>Return to Books</a>
    </section>
    """
  end

  defp prepare_canvas(entry) do
    case Canvas.prepare(entry) do
      {:error, %Error{} = error} -> error
      prepared -> prepared
    end
  end

  defp assign_canvas_render(%{assigns: %{live_action: :canvas}} = socket) do
    assign(
      socket,
      :canvas_render,
      canvas_render_for(socket.assigns.selected_entry, socket.assigns.scenario_result)
    )
  end

  defp assign_canvas_render(socket), do: socket

  defp canvas_render_for(_entry, nil), do: nil
  defp canvas_render_for(nil, _scenario), do: :inline
  defp canvas_render_for(_entry, %Error{} = error), do: {:error, error}
  defp canvas_render_for(_entry, {:error, %Error{}} = error), do: error

  defp canvas_render_for(_entry, {:ok, prepared}) do
    case Canvas.render(prepared) do
      {:ok, rendered} -> rendered
      {:error, %Error{}} = error -> error
    end
  end

  defp canvas_render_for(_entry, _result), do: invalid_scenario()

  attr :error, Error, required: true

  defp error_panel(assigns) do
    ~H"""
    <section
      class="unavailable-state canvas-error"
      role="alert"
      data-canvas-error
      data-error-type={@error.type}
    >
      <h1>{canvas_error_heading(@error.type)}</h1>
      <p>{canvas_error_copy(@error.type)}</p>
      <p :if={@error.type == :render_failed}>
        Check the Scenario function and its component for errors.
      </p>
    </section>
    """
  end

  defp canvas_error_heading(:invalid_canvas_token), do: "This Canvas link has expired"
  defp canvas_error_heading(_type), do: "Screen unavailable"

  defp canvas_error_copy(:invalid_canvas_token),
    do: "Reload the UI catalog to refresh this Canvas"

  defp canvas_error_copy(:render_failed), do: "This Scenario could not be rendered."

  defp canvas_error_copy(:render_timeout),
    do: "This Scenario took longer than 2 seconds to render."

  defp canvas_error_copy(:render_memory_exceeded),
    do: "This Scenario used more memory than the render limit allows."

  defp render_canvas(nil, scenario) do
    case Render.render(scenario, %{}, :canvas) do
      {:ok, markup} -> {:ok, Phoenix.HTML.raw(IO.iodata_to_binary(markup))}
      {:error, %Error{} = error} -> {:error, error}
    end
  end

  defp render_canvas(_entry, %Error{} = error), do: {:error, error}
  defp render_canvas(_entry, {:ok, prepared}), do: Render.render_prepared(prepared)
  defp render_canvas(_entry, {:error, %Error{} = error}), do: {:error, error}
  defp render_canvas(_entry, _result), do: invalid_scenario()

  defp invalid_scenario,
    do: {:error, Error.new(:invalid_scenario, "Scenario template is invalid")}
end
