defmodule Fablebook.Render do
  @moduledoc false

  use Phoenix.Component

  alias Fablebook.Error
  alias Phoenix.HTML.Safe

  @type purpose :: :canvas | :bundle

  @spec render(map(), map(), purpose()) :: {:ok, iodata()} | {:error, Error.t()}
  def render(scenario, globals, purpose) do
    cond do
      not valid_scenario?(scenario) ->
        {:error, error(:invalid_scenario, "Scenario data is invalid")}

      globals != %{} or purpose not in [:canvas, :bundle] ->
        {:error, error(:invalid_scenario, "Scenario rendering options are invalid")}

      true ->
        try do
          markup = operator_content(%{scenario: scenario})
          {:ok, Safe.to_iodata(markup)}
        rescue
          _ -> {:error, error(:render_failed, "Scenario rendering failed")}
        end
    end
  end

  @doc false
  def operator_content(assigns) do
    ~H"""
    <div class="operator-preview" data-screen={@scenario.id}>
      <main>
        <article class="operator-content">
          <header class="preview-header">
            <p class="preview-brand">Logistify — dispatcher console</p>
            <h1>{@scenario.title}</h1>
            <p class="status-word">{@scenario.status}</p>
          </header>

          <p :if={@scenario.summary} class="preview-summary">{@scenario.summary}</p>

          <dl class="record-facts">
            <div :for={fact <- @scenario.facts}>
              <dt>{fact.label}</dt>
              <dd>{fact.value}</dd>
            </div>
          </dl>

          <p :if={@scenario.facts == []} class="empty-scenario">
            No source-backed details are available for this screen.
          </p>

          <section
            :if={@scenario.action != []}
            class="illustrative-actions"
            aria-label="Illustrative actions"
          >
            <h2>Illustrative actions</h2>
            <span :for={action <- @scenario.action} class="illustrative-action">
              Illustrative: {action}
            </span>
          </section>
        </article>
      </main>

      <footer class="illustrative-notice" role="contentinfo">
        Illustrative records and actions · no live dispatch or external changes.
      </footer>
    </div>
    """
  end

  defp valid_scenario?(scenario) when is_map(scenario) do
    is_binary(Map.get(scenario, :id)) and Map.get(scenario, :id) != "" and
      is_binary(Map.get(scenario, :title)) and is_binary(Map.get(scenario, :status)) and
      (is_nil(Map.get(scenario, :summary)) or is_binary(Map.get(scenario, :summary))) and
      valid_facts?(Map.get(scenario, :facts)) and valid_actions?(Map.get(scenario, :action))
  end

  defp valid_scenario?(_scenario), do: false

  defp valid_facts?(facts) when is_list(facts) do
    Enum.all?(facts, fn
      %{label: label, value: value} -> is_binary(label) and is_binary(value)
      _ -> false
    end)
  end

  defp valid_facts?(_facts), do: false

  defp valid_actions?(actions) when is_list(actions), do: Enum.all?(actions, &is_binary/1)
  defp valid_actions?(_actions), do: false

  defp error(type, message), do: %Error{type: type, message: message, details: %{}}
end
