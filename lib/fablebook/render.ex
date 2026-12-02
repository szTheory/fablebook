defmodule Fablebook.Render do
  @moduledoc false

  use Phoenix.Component

  alias Fablebook.ComponentInfo
  alias Fablebook.Error
  alias Phoenix.HTML.Safe

  @type purpose :: :canvas | :bundle

  @operator_content_doc "Renders the shared operator Scenario presentation fragment."
  @operator_scenario_attr %{
    name: :scenario,
    type: :map,
    required: true,
    doc: "Compiled operator Scenario data used by the shared presentational fragment."
  }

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

  @spec operator_contract() :: map()
  def operator_contract do
    case ComponentInfo.fetch(__MODULE__, :operator_content) do
      {:ok, %{status: :present, attrs: attrs, slots: slots}} when attrs != [] or slots != [] ->
        %{
          "status" => "present",
          "declaration" => %{
            "component" => "Fablebook.Render.operator_content/1",
            "doc" => @operator_content_doc,
            "attrs" => Enum.map(attrs, &contract_attr/1),
            "slots" => Enum.map(slots, &contract_slot/1)
          }
        }

      _ ->
        %{"status" => "missing", "declaration" => :null}
    end
  end

  @doc @operator_content_doc
  attr @operator_scenario_attr.name, @operator_scenario_attr.type,
    required: @operator_scenario_attr.required,
    doc: @operator_scenario_attr.doc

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
        The Logistify name is a fictional demo name and is not cleared for real-world use.
        Records and actions are illustrative; no live dispatch or external changes.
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

  defp contract_attr(attr) do
    %{
      "name" => Atom.to_string(attr.name),
      "type" => contract_type(attr.type),
      "required" => attr.required,
      "doc" => contract_doc(attr.doc)
    }
  end

  defp contract_slot(slot) do
    %{
      "name" => Atom.to_string(slot.name),
      "required" => slot.required,
      "doc" => contract_doc(slot.doc),
      "attrs" => Enum.map(slot.attrs, &contract_attr/1)
    }
  end

  defp contract_type(type) when is_atom(type), do: Atom.to_string(type)
  defp contract_type(type), do: inspect(type)

  defp contract_doc(doc) when is_binary(doc), do: doc
  defp contract_doc(_doc), do: :null

  defp error(type, message), do: %Error{type: type, message: message, details: %{}}
end
