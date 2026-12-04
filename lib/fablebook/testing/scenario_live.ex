defmodule Fablebook.Testing.ScenarioLive do
  @moduledoc false

  use Phoenix.LiveView

  alias Fablebook.{Catalog, Render}

  @impl Phoenix.LiveView
  def mount(_params, session, socket) do
    case resolve_fragment(session) do
      {:ok, scenario, fragment} ->
        {:ok,
         Phoenix.Component.assign(socket,
           scenario_id: scenario.id,
           render_mode: Render.mode(scenario) |> Atom.to_string(),
           fragment: fragment,
           unavailable?: false
         )}

      :error ->
        {:ok,
         Phoenix.Component.assign(socket,
           scenario_id: nil,
           render_mode: nil,
           fragment: nil,
           unavailable?: true
         )}
    end
  end

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <main :if={not @unavailable?} data-fablebook-scenario={@scenario_id} data-render-mode={@render_mode}>
      {@fragment}
    </main>

    <p :if={@unavailable?} role="alert" data-scenario-evidence="unavailable">
      The selected Scenario has no available render evidence.
    </p>
    """
  end

  defp resolve_fragment(%{
         "book_module" => book_module,
         "book_id" => book_id,
         "story_id" => story_id,
         "scenario_id" => scenario_id
       })
       when is_atom(book_module) and is_binary(book_id) and is_binary(story_id) and
              is_binary(scenario_id) do
    with {:ok, catalog} <- Catalog.build(book_module),
         {:ok, _book} <- Catalog.resolve_book(catalog, book_id),
         {:ok, scenario} <- Catalog.resolve(catalog, book_id, story_id, scenario_id),
         {:ok, fragment} <- Render.fragment(scenario, %{}) do
      {:ok, scenario, fragment}
    else
      _ -> :error
    end
  rescue
    _ -> :error
  catch
    _kind, _reason -> :error
  end

  defp resolve_fragment(_session), do: :error
end
