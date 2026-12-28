defmodule Fablebook.Render do
  @moduledoc false

  use Phoenix.Component

  alias Fablebook.ComponentInfo
  alias Fablebook.Error
  alias Fablebook.Render.Slots
  alias Phoenix.HTML.Safe
  alias Phoenix.LiveView.Rendered

  @type purpose :: :canvas | :bundle

  # These fields are accepted only under the separately supplied :request map.
  # Detached markup and authored metadata are hashed without rewriting them.
  @request_only_metadata_fields [:nonce, :csrf_token, :generated_id, :timestamp]
  @reserved_assigns [:__changed__, :__given__, :__slot__, :inner_block]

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
      with {:ok, fragment} <- fragment(entry, globals) do
        safe_iodata(fragment)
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
  def mode(%{
        arity: 0,
        subject: %{kind: :component, module: module, function: function, arity: 1}
      })
      when is_atom(module) and is_atom(function),
      do: :attrs_slots

  def mode(%{
        arity: 1,
        subject: %{kind: :component, module: module, function: function, arity: 1}
      })
      when is_atom(module) and is_atom(function),
      do: :heex

  def mode(_entry), do: :unsupported

  @doc false
  def fragment(entry, globals) do
    with {:ok, prepared} <- prepare(entry, globals),
         {:ok, %Rendered{} = rendered} <- render_prepared(prepared) do
      {:ok, rendered}
    else
      {:error, %Error{} = render_error} -> {:error, render_error}
    end
  rescue
    _ -> {:error, error(:render_failed, "Scenario rendering failed")}
  catch
    _kind, _reason -> {:error, error(:render_failed, "Scenario rendering failed")}
  end

  @doc false
  def prepare(entry, globals) when is_map(entry) do
    with :ok <- validate_globals(globals) do
      prepare_mode(mode(entry), entry, globals)
    end
  end

  def prepare(_entry, _globals),
    do: {:error, error(:invalid_scenario, "Scenario entry is invalid")}

  defp prepare_mode(:attrs_slots, entry, globals) do
    with :ok <- validate_entry(entry),
         {:ok, scenario} <- invoke(entry) do
      {:ok, %{entry: entry, globals: globals, mode: :attrs_slots, scenario: scenario}}
    end
  end

  defp prepare_mode(:heex, entry, globals) do
    with :ok <- validate_entry(entry) do
      {:ok, %{entry: entry, globals: globals, mode: :heex}}
    end
  end

  defp prepare_mode(:unsupported, entry, _globals) do
    if module_subject?(entry) do
      {:error,
       error(:unsupported_subject, "This Scenario subject is not supported by the renderer")}
    else
      {:error, error(:invalid_scenario, "Scenario entry is invalid")}
    end
  end

  @doc false
  def render_prepared(%{entry: entry, globals: globals, mode: :attrs_slots, scenario: scenario}) do
    with :ok <- validate_globals(globals),
         :ok <- validate_entry(entry),
         true <- mode(entry) == :attrs_slots,
         {:ok, %Rendered{} = rendered} <- render_data(entry, scenario) do
      {:ok, rendered}
    else
      false -> {:error, error(:invalid_scenario, "Prepared Scenario does not match its entry")}
      {:error, %Error{} = render_error} -> {:error, render_error}
    end
  rescue
    _ -> {:error, error(:render_failed, "Scenario component rendering failed")}
  catch
    _kind, _reason -> {:error, error(:render_failed, "Scenario component rendering failed")}
  end

  def render_prepared(%{entry: entry, globals: globals, mode: :heex}) do
    with :ok <- validate_globals(globals),
         :ok <- validate_entry(entry),
         true <- mode(entry) == :heex,
         %Rendered{} = rendered <- apply(entry.module, entry.function, [globals]) do
      {:ok, rendered}
    else
      false -> {:error, error(:invalid_scenario, "Prepared Scenario does not match its entry")}
      {:error, %Error{} = render_error} -> {:error, render_error}
      _ -> {:error, error(:invalid_scenario, "Scenario template is invalid")}
    end
  rescue
    _ -> {:error, error(:render_failed, "Scenario component rendering failed")}
  catch
    _kind, _reason -> {:error, error(:render_failed, "Scenario component rendering failed")}
  end

  def render_prepared(_prepared),
    do: {:error, error(:invalid_scenario, "Prepared Scenario is invalid")}

  @doc false
  def content_digest(fragment, metadata) when is_map(metadata) and not is_struct(metadata) do
    with {:ok, iodata} <- safe_iodata(fragment),
         true <- safe_digest_value?(metadata),
         {:ok, comparison_metadata} <- comparison_metadata(metadata) do
      bytes =
        {IO.iodata_to_binary(iodata), canonical_digest_value(comparison_metadata)}
        |> :erlang.term_to_binary()

      {:ok, :crypto.hash(:sha256, bytes) |> Base.encode16(case: :lower)}
    else
      false -> {:error, error(:invalid_scenario, "Scenario digest metadata is invalid")}
      {:error, %Error{} = digest_error} -> {:error, digest_error}
    end
  rescue
    _ -> {:error, error(:render_failed, "Scenario digest could not be computed")}
  catch
    _kind, _reason -> {:error, error(:render_failed, "Scenario digest could not be computed")}
  end

  def content_digest(_fragment, _metadata),
    do: {:error, error(:invalid_scenario, "Scenario digest inputs are invalid")}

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
            <p
              :if={@scenario.status}
              class="status-word"
              data-tone={status_tone(@scenario.status)}
            >
              {@scenario.status}
            </p>
          </header>

          <p :if={@scenario.summary} class="preview-summary">{@scenario.summary}</p>

          <dl :if={@scenario.facts != []} class="record-facts">
            <div :for={fact <- @scenario.facts}>
              <dt>{fact.label}</dt>
              <dd>{fact.value}</dd>
            </div>
          </dl>

          <p :if={@scenario.facts == []} class="empty-scenario">
            No details to show yet.
          </p>

          <div :if={@scenario.action != []} class="scenario-actions">
            <button
              :for={action <- @scenario.action}
              type="button"
              class="scenario-action"
              aria-disabled="true"
            >
              {action}
            </button>
          </div>
        </article>
      </main>
    </div>
    """
  end

  defp status_tone("Failed"), do: "failed"
  defp status_tone("Delayed"), do: "delayed"
  defp status_tone("Delivered"), do: "delivered"
  defp status_tone(_status), do: "neutral"

  defp safe_iodata(fragment) do
    {:ok, Safe.to_iodata(fragment)}
  rescue
    _ -> {:error, error(:render_failed, "Scenario rendering failed")}
  catch
    _kind, _reason -> {:error, error(:render_failed, "Scenario rendering failed")}
  end

  defp valid_options?(globals, purpose),
    do: safe_globals?(globals) and purpose in [:canvas, :bundle]

  defp safe_globals?(globals) when is_map(globals) and not is_struct(globals),
    do:
      Enum.all?(globals, fn {key, value} ->
        is_atom(key) and key not in @reserved_assigns and safe_global?(value)
      end)

  defp safe_globals?(_globals), do: false

  defp safe_global?(value) when is_nil(value) or is_atom(value) or is_binary(value), do: true
  defp safe_global?(value) when is_number(value), do: true
  defp safe_global?(value) when is_list(value), do: Enum.all?(value, &safe_global?/1)

  defp safe_global?(value) when is_map(value) and not is_struct(value),
    do: Enum.all?(value, fn {key, item} -> is_atom(key) and safe_global?(item) end)

  defp safe_global?(_value), do: false

  defp validate_entry(
         %{
           id: id,
           module: module,
           function: function,
           arity: arity,
           subject: %{
             kind: :component,
             module: subject_module,
             function: subject_function,
             arity: 1
           }
         } = entry
       )
       when is_binary(id) and is_atom(module) and is_atom(function) and arity in [0, 1] and
              is_atom(subject_module) and is_atom(subject_function) do
    with true <- id == Atom.to_string(function),
         {:module, ^module} <- Code.ensure_loaded(module),
         true <- function_exported?(module, :__fablebook_story__, 0),
         metadata when is_map(metadata) <- module.__fablebook_story__(),
         true <- Map.get(metadata, :subject) == entry.subject,
         scenarios when is_list(scenarios) <- Map.get(metadata, :scenarios),
         true <- Enum.any?(scenarios, &scenario_matches?(&1, entry)),
         {:module, ^subject_module} <- Code.ensure_loaded(subject_module),
         true <- function_exported?(subject_module, subject_function, 1) do
      :ok
    else
      _ -> {:error, error(:invalid_scenario, "Scenario entry is invalid")}
    end
  rescue
    _ -> {:error, error(:invalid_scenario, "Scenario entry is invalid")}
  catch
    _kind, _reason -> {:error, error(:invalid_scenario, "Scenario entry is invalid")}
  end

  defp validate_entry(_entry),
    do: {:error, error(:invalid_scenario, "Scenario entry is invalid")}

  defp scenario_matches?(%{id: id, function: function, arity: arity}, entry),
    do: id == entry.id and function == entry.function and arity == entry.arity

  defp scenario_matches?(_scenario, _entry), do: false

  defp module_subject?(%{subject: %{kind: :module, module: module}}) when is_atom(module),
    do: true

  defp module_subject?(_entry), do: false

  defp validate_globals(globals) do
    if safe_globals?(globals),
      do: :ok,
      else: {:error, error(:invalid_scenario, "Scenario rendering globals are invalid")}
  end

  defp render_data(entry, scenario) do
    cond do
      operator_subject?(entry) and valid_scenario?(scenario) ->
        {:ok, operator_content(%{scenario: scenario})}

      operator_subject?(entry) ->
        {:error, error(:invalid_scenario, "Scenario component data is invalid")}

      true ->
        with {:ok, assigns} <- Slots.build(scenario),
             %Rendered{} = rendered <-
               apply(entry.subject.module, entry.subject.function, [assigns]) do
          {:ok, rendered}
        else
          {:error, %Error{} = render_error} -> {:error, render_error}
          _ -> {:error, error(:invalid_scenario, "Scenario component data is invalid")}
        end
    end
  rescue
    _ -> {:error, error(:render_failed, "Scenario component rendering failed")}
  catch
    _kind, _reason -> {:error, error(:render_failed, "Scenario component rendering failed")}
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

  defp safe_digest_value?(value) when is_nil(value) or is_atom(value) or is_binary(value),
    do: true

  defp safe_digest_value?(value) when is_number(value), do: true
  defp safe_digest_value?(value) when is_list(value), do: Enum.all?(value, &safe_digest_value?/1)

  defp safe_digest_value?(value) when is_map(value) and not is_struct(value) do
    Enum.all?(value, fn {key, item} ->
      (is_atom(key) or is_binary(key)) and safe_digest_value?(item)
    end)
  end

  defp safe_digest_value?(_value), do: false

  defp comparison_metadata(metadata) do
    case Map.fetch(metadata, :request) do
      :error ->
        {:ok, metadata}

      {:ok, request} when is_map(request) and not is_struct(request) ->
        ignored_fields =
          @request_only_metadata_fields ++
            Enum.map(@request_only_metadata_fields, &Atom.to_string/1)

        remaining = Map.drop(request, ignored_fields)
        metadata = Map.delete(metadata, :request)

        if map_size(remaining) == 0,
          do: {:ok, metadata},
          else: {:ok, Map.put(metadata, :request, remaining)}

      _ ->
        {:error, error(:invalid_scenario, "Scenario request metadata is invalid")}
    end
  end

  defp canonical_digest_value(value) when is_map(value) do
    value
    |> Enum.sort_by(fn {key, _item} -> :erlang.term_to_binary(key) end)
    |> Enum.map(fn {key, item} -> {key, canonical_digest_value(item)} end)
  end

  defp canonical_digest_value(value) when is_list(value),
    do: Enum.map(value, &canonical_digest_value/1)

  defp canonical_digest_value(value), do: value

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
