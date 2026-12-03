defmodule Fablebook.Render do
  @moduledoc false

  use Phoenix.Component

  alias Fablebook.ComponentInfo
  alias Fablebook.Error
  alias Phoenix.HTML.Safe
  alias Phoenix.LiveView.Rendered

  @type purpose :: :canvas | :bundle

  @operator_content_doc "Renders the shared operator Scenario presentation fragment."
  @operator_scenario_attr %{
    name: :scenario,
    type: :map,
    required: true,
    doc: "Compiled operator Scenario data used by the shared presentational fragment."
  }

  @spec render(map(), map(), purpose()) :: {:ok, iodata()} | {:error, Error.t()}
  def render(
        %{module: module, function: function, arity: arity, subject: subject} = entry,
        globals,
        purpose
      )
      when is_atom(module) and is_atom(function) and arity in [0, 1] and is_map(subject) do
    if valid_options?(globals, purpose) do
      with {:ok, fragment} <- fragment(entry, globals),
           {:ok, markup} <- safe_iodata(fragment) do
        {:ok, markup}
      end
    else
      {:error, error(:invalid_scenario, "Scenario rendering options are invalid")}
    end
  end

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
  def fragment(entry, globals) do
    with {:ok, prepared} <- prepare(entry, globals),
         {:ok, %Rendered{} = rendered} <- render_prepared(prepared) do
      {:ok, rendered}
    else
      {:error, %Error{} = render_error} ->
        {:error, render_error}
    end
  rescue
    _ -> {:error, error(:render_failed, "Scenario rendering failed")}
  catch
    _kind, _reason -> {:error, error(:render_failed, "Scenario rendering failed")}
  end

  @doc false
  def prepare(
        %{module: module, function: function, arity: 0, subject: subject} = entry,
        globals
      )
      when is_atom(module) and is_atom(function) and is_map(subject) and is_map(globals) do
    with :ok <- validate_globals(globals),
         :ok <- validate_entry(entry),
         {:ok, scenario} <- invoke(entry) do
      {:ok, %{entry: entry, globals: globals, mode: :attrs_slots, scenario: scenario}}
    end
  end

  def prepare(
        %{module: module, function: function, arity: 1, subject: subject} = entry,
        globals
      )
      when is_atom(module) and is_atom(function) and is_map(subject) and is_map(globals) do
    with :ok <- validate_globals(globals),
         :ok <- validate_entry(entry) do
      {:ok, %{entry: entry, globals: globals, mode: :heex}}
    end
  end

  def prepare(_entry, _globals),
    do: {:error, error(:invalid_scenario, "Scenario entry is invalid")}

  @doc false
  def render_prepared(%{entry: entry, globals: globals, mode: :attrs_slots, scenario: scenario}) do
    with :ok <- validate_globals(globals),
         :ok <- validate_entry(entry),
         true <- valid_scenario?(scenario),
         true <- operator_subject?(entry) do
      {:ok, operator_content(%{scenario: scenario})}
    else
      false ->
        {:error, error(:invalid_scenario, "Scenario component data is invalid")}

      {:error, %Error{} = render_error} ->
        {:error, render_error}
    end
  rescue
    _ -> {:error, error(:render_failed, "Scenario component rendering failed")}
  catch
    _kind, _reason -> {:error, error(:render_failed, "Scenario component rendering failed")}
  end

  def render_prepared(%{entry: entry, globals: globals, mode: :heex}) do
    with :ok <- validate_globals(globals),
         :ok <- validate_entry(entry),
         true <- operator_subject?(entry) do
      case apply(entry.module, entry.function, [globals]) do
        %Rendered{} = rendered -> {:ok, rendered}
        _ -> {:error, error(:invalid_scenario, "Scenario template is invalid")}
      end
    else
      false ->
        {:error,
         error(:unsupported_subject, "This Scenario subject is not supported by the renderer")}

      {:error, %Error{} = render_error} ->
        {:error, render_error}
    end
  rescue
    _ -> {:error, error(:render_failed, "Scenario component rendering failed")}
  catch
    _kind, _reason -> {:error, error(:render_failed, "Scenario component rendering failed")}
  end

  def render_prepared(_prepared),
    do: {:error, error(:invalid_scenario, "Prepared Scenario is invalid")}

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

  defp safe_iodata(fragment) do
    try do
      {:ok, Safe.to_iodata(fragment)}
    rescue
      _ -> {:error, error(:render_failed, "Scenario rendering failed")}
    catch
      _kind, _reason -> {:error, error(:render_failed, "Scenario rendering failed")}
    end
  end

  defp valid_options?(globals, purpose),
    do: safe_globals?(globals) and purpose in [:canvas, :bundle]

  defp safe_globals?(globals) when is_map(globals) and not is_struct(globals),
    do: Enum.all?(globals, fn {key, value} -> is_atom(key) and safe_global?(value) end)

  defp safe_globals?(_globals), do: false

  defp safe_global?(value) when is_nil(value) or is_atom(value) or is_binary(value), do: true
  defp safe_global?(value) when is_number(value), do: true
  defp safe_global?(value) when is_list(value), do: Enum.all?(value, &safe_global?/1)

  defp safe_global?(value) when is_map(value) and not is_struct(value),
    do: Enum.all?(value, fn {key, item} -> is_atom(key) and safe_global?(item) end)

  defp safe_global?(_value), do: false

  defp validate_entry(entry) do
    with true <- operator_subject?(entry),
         {:module, module} <- Code.ensure_loaded(entry.module),
         true <- function_exported?(module, :__fablebook_story__, 0),
         metadata when is_map(metadata) <- module.__fablebook_story__(),
         true <- metadata.subject == entry.subject,
         scenarios when is_list(scenarios) <- Map.get(metadata, :scenarios),
         true <-
           Enum.any?(scenarios, &(&1.function == entry.function and &1.arity == entry.arity)),
         true <- function_exported?(module, entry.function, entry.arity) do
      :ok
    else
      _ -> {:error, error(:invalid_scenario, "Scenario entry is invalid")}
    end
  rescue
    _ -> {:error, error(:invalid_scenario, "Scenario entry is invalid")}
  catch
    _kind, _reason -> {:error, error(:invalid_scenario, "Scenario entry is invalid")}
  end

  defp validate_globals(globals) do
    if safe_globals?(globals),
      do: :ok,
      else: {:error, error(:invalid_scenario, "Scenario rendering globals are invalid")}
  end

  defp operator_subject?(%{
         subject: %{kind: :component, module: __MODULE__, function: :operator_content, arity: 1}
       }),
       do: true

  defp operator_subject?(_entry), do: false

  defp invoke(entry) do
    case apply(entry.module, entry.function, []) do
      nil -> {:error, error(:invalid_scenario, "Scenario data is invalid")}
      scenario -> {:ok, scenario}
    end
  rescue
    _ -> {:error, error(:render_failed, "Scenario execution failed")}
  catch
    _kind, _reason -> {:error, error(:render_failed, "Scenario execution failed")}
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
