defmodule Fablebook.RenderTest.Subject do
  @moduledoc false
  use Phoenix.Component

  attr :value, :string, required: true

  def show(assigns), do: ~H"<main>{@value}</main>"
end

defmodule Fablebook.RenderTest.Components do
  @moduledoc false
  use Phoenix.Component

  attr :label, :string, required: true
  slot :inner_block

  slot :items do
    attr :tone, :string, required: true
  end

  def render(assigns) do
    ~H"""
    <article data-label={@label}>
      <div class="default-slot">{render_slot(@inner_block)}</div>
      <ul>
        <li :for={item <- @items} data-tone={item.tone}>{render_slot(item)}</li>
      </ul>
    </article>
    """
  end
end

defmodule Fablebook.RenderTest.UnsupportedView do
  @moduledoc false
  use Phoenix.LiveView

  @impl Phoenix.LiveView
  def mount(_params, _session, socket), do: {:ok, socket}

  @impl Phoenix.LiveView
  def render(assigns), do: ~H"<main>Socket-backed subject</main>"
end

defmodule Fablebook.RenderTest.Book.DispatcherRecovery do
  @moduledoc false
  use Fablebook.Story,
    subject: &Fablebook.Render.operator_content/1,
    tier: :screen

  @scenario desc: "A resolved dispatcher failure uses the compiled rendering entry."
  def failed_shipment do
    %{
      id: "failed_shipment",
      title: "A failed shipment",
      status: "Failed",
      summary: "Nobody was at the dock.",
      facts: [%{label: "Shipment", value: "LGX-0417-DE"}],
      action: ["Reassign"]
    }
  end
end

defmodule Fablebook.RenderTest.Book.AttrsSlots do
  @moduledoc false
  use Fablebook.Story,
    subject: &Fablebook.RenderTest.Components.render/1,
    tier: :primitive

  @scenario desc: "Declared attrs and text and compiled slots render detached."
  def show do
    %{
      attrs: %{label: "Grüße <tag>"},
      slots: %{
        inner_block: "Retry <img>",
        items: [%{tone: "urgent", content: &Fablebook.RenderTest.RichSlot.content/0}]
      }
    }
  end
end

defmodule Fablebook.RenderTest.RichSlot do
  @moduledoc false
  use Phoenix.Component

  def content do
    assigns = %{}
    ~H"<strong>Rich Ω</strong>"
  end
end

defmodule Fablebook.RenderTest.Book.Template do
  @moduledoc false
  use Phoenix.Component

  use Fablebook.Story,
    subject: &Fablebook.RenderTest.Components.render/1,
    tier: :primitive

  @scenario desc: "An arity-one Scenario returns detached compiled HEEx."
  def composed(assigns) do
    send(self(), :render_template_called)
    ~H"<main data-reference={@reference} data-date={@date}>{@label}</main>"
  end
end

defmodule Fablebook.RenderTest.Book.Unsupported do
  @moduledoc false
  use Fablebook.Story,
    subject: Fablebook.RenderTest.UnsupportedView,
    tier: :screen,
    waiver: %{reason: "This fixture checks the detached LiveView boundary."}

  @scenario desc: "A socket-backed subject cannot render as a detached fragment."
  def show, do: %{attrs: %{}}
end

defmodule Fablebook.RenderTest.Book.Crashes do
  @moduledoc false
  use Fablebook.Story,
    subject: &Fablebook.RenderTest.Components.render/1,
    tier: :primitive

  @scenario desc: "A Scenario crash becomes a typed render failure."
  def explode, do: raise("sensitive implementation detail")
end

defmodule Fablebook.RenderTest.Book do
  @moduledoc false

  def __fablebook_book__ do
    %{
      id: "render_test",
      title: "Render test",
      description: "A fixed Book for the detached renderer regression.",
      path: "/fablebook",
      pages: [],
      story_modules: [
        Fablebook.RenderTest.Book.DispatcherRecovery,
        Fablebook.RenderTest.Book.AttrsSlots,
        Fablebook.RenderTest.Book.Template,
        Fablebook.RenderTest.Book.Unsupported,
        Fablebook.RenderTest.Book.Crashes
      ]
    }
  end
end

defmodule Fablebook.RenderTest do
  use ExUnit.Case, async: true

  alias Fablebook.{Catalog, Render}

  test "resolved failed shipment uses the compiled render entry like the operator data caller" do
    assert {:ok, catalog} = Catalog.build(Fablebook.RenderTest.Book)

    assert {:ok, entry} =
             Catalog.resolve(catalog, "render_test", "dispatcher_recovery", "failed_shipment")

    data = apply(entry.module, entry.function, [])
    assert {:ok, legacy_markup} = Render.render(data, %{}, :canvas)
    assert {:ok, compiled_markup} = Render.render(entry, %{}, :canvas)
    assert compiled_markup == legacy_markup
  end

  test "declared attrs and text and compiled slots render safely outside LiveView" do
    entry = resolve!("attrs_slots", "show")

    assert {:ok, markup} = Render.render(entry, %{}, :canvas)
    html = IO.iodata_to_binary(markup)

    assert html =~ "data-label=\"Grüße &lt;tag&gt;\""
    assert html =~ "Retry &lt;img&gt;"
    assert html =~ "data-tone=\"urgent\"><strong>Rich Ω</strong>"
    refute html =~ "<img>"
  end

  test "an arity-one Scenario defers and renders HEEx with detached globals" do
    entry = resolve!("template", "composed")
    globals = %{label: "Résumé <safe>", reference: "/cases/9", date: "2026-12-03"}

    assert {:ok, prepared} = Render.prepare(entry, globals)
    refute_received :render_template_called
    assert {:ok, rendered} = Render.render_prepared(prepared)
    assert_received :render_template_called

    assert {:ok, markup} = Render.render(entry, globals, :canvas)
    html = IO.iodata_to_binary(markup)
    assert html =~ "data-reference=\"/cases/9\""
    assert html =~ "data-date=\"2026-12-03\""
    assert html =~ "Résumé &lt;safe&gt;"
    assert Phoenix.HTML.Safe.to_iodata(rendered) != []
  end

  test "render modes identify supported forms and unsupported socket subjects" do
    mode = fn entry ->
      Code.ensure_loaded!(Render)
      if function_exported?(Render, :mode, 1), do: apply(Render, :mode, [entry]), else: :missing
    end

    assert mode.(resolve!("attrs_slots", "show")) == :attrs_slots
    assert mode.(resolve!("template", "composed")) == :heex
    assert mode.(resolve!("unsupported", "show")) == :unsupported
  end

  test "unsupported subjects and Scenario crashes remain distinct typed failures" do
    unsupported = resolve!("unsupported", "show")
    crashing = resolve!("crashes", "explode")

    assert {:error, %Fablebook.Error{type: :unsupported_subject}} =
             Render.prepare(unsupported, %{})

    assert {:error, %Fablebook.Error{type: :render_failed, message: message}} =
             Render.prepare(crashing, %{})

    refute message =~ "sensitive implementation detail"
  end

  test "Canvas retains its root and reports the selected entry render mode" do
    {html, _socket} = render_canvas_for("attrs_slots", "show")

    assert html =~ "id=\"canvas-screen\""
    assert html =~ "phx-hook=\"FablebookCanvas\""
    assert html =~ "data-render-mode=\"attrs_slots\""
    assert html =~ "data-screen=\"show\""
    assert html =~ "Grüße &lt;tag&gt;"
  end

  test "unsupported subjects and Scenario crashes show unavailable in the Canvas" do
    {unsupported_html, unsupported_socket} = render_canvas_for("unsupported", "show")
    {crash_html, crash_socket} = render_canvas_for("crashes", "explode")

    assert %Fablebook.Error{type: :unsupported_subject} =
             unsupported_socket.assigns.scenario_result

    assert %Fablebook.Error{type: :render_failed} = crash_socket.assigns.scenario_result
    assert unsupported_html =~ "Screen unavailable"
    assert crash_html =~ "Screen unavailable"
    assert unsupported_html =~ "data-render-mode=\"unsupported\""
    assert crash_html =~ "data-render-mode=\"attrs_slots\""
    refute crash_html =~ "sensitive implementation detail"
  end

  test "content digests ignore only request metadata and retain authored values" do
    rendered =
      "<main id=\"phx-authored-42\" data-reference=\"/cases/9\" data-date=\"2026-12-03\" data-label=\"Réal\">Résumé</main>"

    metadata = %{
      authored: %{
        id: "phx-authored-42",
        reference: "/cases/9",
        date: "2026-12-03",
        nonce: "authored-nonce",
        csrf_token: "authored-csrf",
        generated_id: "authored-generated-id",
        timestamp: "authored-timestamp"
      }
    }

    baseline = digest(rendered, Map.put(metadata, :request, request_values("one")))

    assert {:ok, baseline_digest} = baseline

    for field <- [:nonce, :csrf_token, :generated_id, :timestamp] do
      changed_request = request_values("one") |> Map.put(field, "two-#{field}")

      assert {:ok, ^baseline_digest} =
               digest(rendered, Map.put(metadata, :request, changed_request))
    end

    for {field, value} <- [
          {:id, "phx-authored-43"},
          {:reference, "/cases/10"},
          {:date, "2026-12-04"},
          {:nonce, "authored-nonce-changed"},
          {:csrf_token, "authored-csrf-changed"},
          {:generated_id, "authored-generated-id-changed"},
          {:timestamp, "authored-timestamp-changed"}
        ] do
      authored_change = %{metadata | authored: Map.put(metadata.authored, field, value)}

      assert {:ok, changed_digest} =
               digest(rendered, Map.put(authored_change, :request, request_values("one")))

      refute changed_digest == baseline_digest
    end

    assert {:ok, ^baseline_digest} =
             digest(rendered, Map.put(metadata, :request, request_values("one")))

    assert {:ok, changed_markup_digest} =
             digest(rendered <> "!", Map.put(metadata, :request, request_values("one")))

    refute changed_markup_digest == baseline_digest

    assert {:ok, changed_unknown_request_digest} =
             digest(
               rendered,
               Map.put(metadata, :request, Map.put(request_values("one"), :trace_id, "request-2"))
             )

    refute changed_unknown_request_digest == baseline_digest

    authored_markup_changes = [
      String.replace(rendered, "phx-authored-42", "phx-authored-43"),
      String.replace(rendered, "/cases/9", "/cases/10"),
      String.replace(rendered, "2026-12-03", "2026-12-04"),
      String.replace(rendered, "data-label=\"Réal\"", "data-label=\"Autre\""),
      String.replace(rendered, ">Résumé</main>", ">Résumé adapté</main>")
    ]

    for authored_markup <- authored_markup_changes do
      assert {:ok, changed_digest} =
               digest(authored_markup, Map.put(metadata, :request, request_values("one")))

      refute changed_digest == baseline_digest
    end

    parallel_digests =
      1..8
      |> Task.async_stream(
        fn index ->
          digest(rendered, Map.put(metadata, :request, request_values("parallel-#{index}")))
        end,
        max_concurrency: 4
      )
      |> Enum.map(fn {:ok, {:ok, value}} -> value end)

    assert Enum.uniq(parallel_digests) == [baseline_digest]
  end

  defp render_canvas_for(story_id, scenario_id) do
    {:ok, socket} =
      Fablebook.BookLive.mount(
        %{},
        %{"book" => Fablebook.RenderTest.Book},
        %Phoenix.LiveView.Socket{}
      )

    params = %{"book_id" => "render_test", "story_id" => story_id, "scenario_id" => scenario_id}
    uri = "http://localhost/fablebook/canvas/render_test/#{story_id}/#{scenario_id}"

    {:noreply, canvas_socket} =
      Fablebook.BookLive.handle_params(
        params,
        uri,
        Phoenix.Component.assign(socket, :live_action, :canvas)
      )

    html =
      canvas_socket.assigns
      |> Fablebook.BookLive.render()
      |> Phoenix.HTML.Safe.to_iodata()
      |> IO.iodata_to_binary()

    {html, canvas_socket}
  end

  defp resolve!(story_id, scenario_id) do
    assert {:ok, catalog} = Catalog.build(Fablebook.RenderTest.Book)
    assert {:ok, entry} = Catalog.resolve(catalog, "render_test", story_id, scenario_id)
    entry
  end

  defp request_values(value) do
    %{
      nonce: "nonce-#{value}",
      csrf_token: "csrf-#{value}",
      generated_id: "id-#{value}",
      timestamp: value
    }
  end

  defp digest(markup, metadata) do
    Code.ensure_loaded!(Render)

    if function_exported?(Render, :content_digest, 2),
      do: apply(Render, :content_digest, [markup, metadata]),
      else: {:error, :not_implemented}
  end
end
