defmodule Fablebook.Story do
  @moduledoc """
  Collects fixed scenario metadata in a compiled Story module.

  Stories and their scenarios are ordinary compiled Elixir modules and
  functions. A Story declares one component subject and tier. This macro
  records only literal metadata declared beside those functions; it does not
  load or evaluate source at runtime. The host's dev/test Mix project registers
  `:fablebook` after `:elixir` and `:app` to check Book-wide subject ownership
  before a successful compilation can refresh an open catalog.

  ## What a Screen shows

  A `tier: :screen` Story needs a Scenario for `:loading`, `:error`, `:empty`
  and each class it lists in `state_classes`. It also supports phone width, with
  `:phone` in `viewports:` or with no `viewports:` at all. `:failed` does not
  count as `:error`. The test that `Fablebook.Testing.generate_tests/2` registers
  for the Story fails on a gap.

  Where a Screen cannot show one of these, a Waiver on the Story records why.
  `waiver:` covers state classes and `phone_waiver:` covers phone width:

      use Fablebook.Story,
        subject: &MyAppWeb.Screens.shipment/1,
        tier: :screen,
        viewports: [:laptop],
        waiver: %{reason: "Opens on a loaded shipment.", states: [:loading, :empty]},
        phone_waiver: %{reason: "A desktop console."}

  A Waiver for a class or width the Screen does cover fails the same test.
  """

  @tiers [:primitive, :pattern, :area, :screen]

  @story_option_keys [
    :subject,
    :tier,
    :controls,
    :waiver,
    :phone_waiver,
    :section,
    :state_classes,
    :viewports,
    :platform
  ]

  @scenario_option_keys [
    :title,
    :desc,
    :persona,
    :job,
    :twin,
    :state,
    :group,
    :tags,
    :waiver
  ]

  @viewports [:phone, :tablet, :laptop, :fill]
  @platforms [:mobile, :desktop, :web]

  @state_classes [
    :happy,
    :empty,
    :one,
    :many,
    :boundary,
    :loading,
    :error,
    :denied,
    :stale,
    :long,
    :intl,
    :huge,
    :failed,
    :bulk_selected,
    :bulk_done
  ]

  @doc "Returns the closed state-class set in canonical order."
  def state_classes, do: @state_classes

  @doc "Returns the closed viewport set in canonical order."
  def viewports, do: @viewports

  @doc "Returns the closed platform set in canonical order."
  def platforms, do: @platforms

  defmacro __using__(options) do
    metadata = validate_story_options!(options, __CALLER__)
    Module.register_attribute(__CALLER__.module, :fablebook_story_metadata, persist: false)
    Module.put_attribute(__CALLER__.module, :fablebook_story_metadata, metadata)
    __injected_ast__()
  end

  @doc false
  def __injected_ast__ do
    quote do
      Module.register_attribute(__MODULE__, :fablebook_scenarios, accumulate: true)
      @on_definition {Fablebook.Story, :__on_definition__}
      @before_compile Fablebook.Story
    end
  end

  @doc false
  def __on_definition__(env, kind, name, args, _guards, _body) do
    case Module.get_attribute(env.module, :scenario, :__fablebook_missing_scenario__) do
      :__fablebook_missing_scenario__ ->
        :ok

      metadata when is_list(metadata) ->
        validate_scenario!(metadata, env)
        validate_scenario_function!(kind, name, args, env)

        scenario = %{
          id: Atom.to_string(name),
          function: name,
          arity: length(args),
          metadata: Map.new(metadata),
          source: %{file: env.file, line: env.line}
        }

        Module.put_attribute(env.module, :fablebook_scenarios, scenario)
        Module.delete_attribute(env.module, :scenario)

      invalid_metadata ->
        compile_error!(env, invalid_metadata, "use literal @scenario keyword metadata")
    end
  end

  @doc false
  defmacro __before_compile__(env) do
    scenarios =
      env.module
      |> Module.get_attribute(:fablebook_scenarios)
      |> Enum.reverse()

    options = Module.get_attribute(env.module, :fablebook_story_metadata)

    story_id =
      case Module.get_attribute(env.module, :fablebook_story_id) do
        id when is_binary(id) and id != "" -> id
        _ -> env.module |> Module.split() |> List.last() |> Macro.underscore()
      end

    metadata =
      Map.merge(options, %{
        id: story_id,
        module: env.module,
        scenarios: scenarios,
        source: %{file: env.file, line: options.source_line}
      })
      |> Map.delete(:source_line)

    quote do
      @doc false
      def __fablebook_story__, do: unquote(Macro.escape(metadata))
    end
  end

  defp validate_platform!(nil, _env), do: :ok
  defp validate_platform!(platform, _env) when platform in @platforms, do: :ok

  defp validate_platform!(platform, env) do
    compile_error!(
      env,
      platform,
      "platform must be one of #{inspect(@platforms)}"
    )
  end

  defp validate_viewports!(nil, _env), do: :ok

  defp validate_viewports!(viewports, env) when is_list(viewports) and viewports != [] do
    if length(Enum.uniq(viewports)) != length(viewports) do
      compile_error!(env, viewports, "viewports must not duplicate a viewport")
    end

    if Enum.any?(viewports, &(not is_atom(&1) or &1 not in @viewports)) do
      compile_error!(env, viewports, "viewports must use viewports from #{inspect(@viewports)}")
    end
  end

  defp validate_viewports!(viewports, env) do
    compile_error!(
      env,
      viewports,
      "viewports must be a nonempty list of viewports from #{inspect(@viewports)}"
    )
  end

  defp validate_story_options!(options, env) when is_list(options) do
    if not Keyword.keyword?(options) do
      compile_error!(env, options, "use keyword options with literal keys")
    end

    duplicate = duplicate_key(options)
    if duplicate, do: compile_error!(env, duplicate, "declare each Story option once")

    unknown = Keyword.keys(options) -- @story_option_keys

    if unknown != [] do
      compile_error!(
        env,
        hd(unknown),
        "supported Story options are #{inspect(@story_option_keys)}"
      )
    end

    subject_ast = Keyword.get(options, :subject)
    tier = Keyword.get(options, :tier)

    if is_nil(subject_ast),
      do:
        compile_error!(
          env,
          :subject,
          "declare exactly one subject with subject: &Component.function/1"
        )

    if is_nil(tier),
      do:
        compile_error!(
          env,
          :tier,
          "declare exactly one tier: :primitive, :pattern, :area, or :screen"
        )

    unless tier in @tiers do
      compile_error!(env, tier, "choose :primitive, :pattern, :area, or :screen")
    end

    subject = normalize_subject!(subject_ast, env)
    controls = option_literal!(options, :controls, env)
    waiver = option_literal!(options, :waiver, env)
    phone_waiver = option_literal!(options, :phone_waiver, env)
    section = option_literal!(options, :section, env)
    state_classes = option_literal!(options, :state_classes, env)
    viewports = option_literal!(options, :viewports, env)
    platform = option_literal!(options, :platform, env)

    validate_controls!(controls, env)
    validate_waiver!(waiver, env)
    validate_phone_waiver!(phone_waiver, tier, env)
    validate_section!(section, env)
    validate_state_classes!(state_classes, env)
    validate_viewports!(viewports, env)
    validate_platform!(platform, env)

    %{
      subject: subject,
      tier: tier,
      controls: controls,
      waiver: waiver,
      phone_waiver: phone_waiver,
      section: section,
      state_classes: state_classes,
      viewports: viewports,
      platform: platform,
      source_line: env.line
    }
  end

  defp validate_story_options!(options, env),
    do: compile_error!(env, options, "use literal Story keyword options")

  defp normalize_subject!(
         {:&, _, [{:/, _, [{{:., _, [module_ast, function]}, _, []}, 1]}]},
         env
       )
       when is_atom(function) do
    case Macro.expand(module_ast, env) do
      module when is_atom(module) ->
        %{module: module, function: function, arity: 1, kind: :component}

      _ ->
        compile_error!(
          env,
          module_ast,
          "subject must capture a public component function with arity 1"
        )
    end
  end

  defp normalize_subject!(subject_ast, env) do
    case Macro.expand(subject_ast, env) do
      module when is_atom(module) and module not in [nil, true, false] ->
        %{module: module, function: nil, arity: nil, kind: :module}

      _ ->
        compile_error!(
          env,
          subject_ast,
          "subject must be a component capture such as &MyApp.Components.button/1 or a LiveComponent/LiveView module"
        )
    end
  end

  defp option_literal!(options, key, env) do
    case Keyword.fetch(options, key) do
      :error ->
        nil

      {:ok, ast} ->
        case literal_ast(ast) do
          {:ok, value} -> value
          :error -> compile_error!(env, ast, "#{key} metadata must use literal values")
        end
    end
  end

  defp literal_ast(value) when is_atom(value) or is_binary(value) or is_number(value),
    do: {:ok, value}

  defp literal_ast(value) when is_list(value) do
    Enum.reduce_while(value, {:ok, []}, fn item, {:ok, acc} ->
      case literal_ast(item) do
        {:ok, literal} -> {:cont, {:ok, [literal | acc]}}
        :error -> {:halt, :error}
      end
    end)
    |> case do
      {:ok, values} -> {:ok, Enum.reverse(values)}
      :error -> :error
    end
  end

  defp literal_ast({:%{}, _meta, pairs}) when is_list(pairs) do
    Enum.reduce_while(pairs, {:ok, %{}}, fn
      {key_ast, value_ast}, {:ok, acc} ->
        with {:ok, key} <- literal_ast(key_ast),
             {:ok, value} <- literal_ast(value_ast) do
          {:cont, {:ok, Map.put(acc, key, value)}}
        else
          _ -> {:halt, :error}
        end

      _other, _acc ->
        {:halt, :error}
    end)
  end

  defp literal_ast({:{}, _meta, elements}) when is_list(elements) do
    case literal_ast(elements) do
      {:ok, values} -> {:ok, List.to_tuple(values)}
      :error -> :error
    end
  end

  defp literal_ast(value) when is_tuple(value) do
    case value |> Tuple.to_list() |> literal_ast() do
      {:ok, values} -> {:ok, List.to_tuple(values)}
      :error -> :error
    end
  end

  defp literal_ast(_ast), do: :error

  defp validate_controls!(nil, _env), do: :ok

  defp validate_controls!(controls, _env) when is_map(controls) and map_size(controls) > 0,
    do: :ok

  defp validate_controls!(controls, env) when is_list(controls) and controls != [] do
    if Keyword.keyword?(controls) do
      :ok
    else
      compile_error!(env, controls, "controls must be a nonempty literal map or keyword list")
    end
  end

  defp validate_controls!(controls, env),
    do: compile_error!(env, controls, "controls must be a nonempty literal map or keyword list")

  defp validate_waiver!(nil, _env), do: :ok

  defp validate_waiver!(%{reason: reason, states: states} = waiver, env)
       when map_size(waiver) == 2 and is_binary(reason) and is_list(states) do
    with :ok <- validate_waiver_reason(reason, env) do
      validate_waiver_states(states, env)
    end
  end

  defp validate_waiver!(%{reason: reason} = waiver, env)
       when map_size(waiver) == 1 and is_binary(reason) do
    validate_waiver_reason(reason, env)
  end

  defp validate_waiver!(waiver, env),
    do: compile_error!(env, waiver, "waiver must be a Story-scoped map with a nonempty reason")

  defp validate_phone_waiver!(nil, _tier, _env), do: :ok

  defp validate_phone_waiver!(%{reason: reason} = waiver, :screen, env)
       when map_size(waiver) == 1 and is_binary(reason),
       do: validate_waiver_reason(reason, env)

  defp validate_phone_waiver!(waiver, :screen, env),
    do: compile_error!(env, waiver, "phone_waiver must be a map with exactly a nonempty reason")

  defp validate_phone_waiver!(waiver, _tier, env),
    do: compile_error!(env, waiver, "phone_waiver is allowed only on a :screen Story")

  defp validate_waiver_reason(reason, env) do
    if nonempty_string?(reason),
      do: :ok,
      else: compile_error!(env, reason, "write a nonempty waiver reason")
  end

  defp validate_waiver_states(states, env) do
    cond do
      states == [] ->
        compile_error!(env, states, "waiver states must be a nonempty list of state classes")

      length(Enum.uniq(states)) != length(states) ->
        compile_error!(env, states, "waiver states must not duplicate a class")

      Enum.any?(states, &(not is_atom(&1) or &1 not in @state_classes)) ->
        compile_error!(
          env,
          states,
          "waiver states must use state classes from #{inspect(@state_classes)}"
        )

      true ->
        :ok
    end
  end

  defp validate_section!(nil, _env), do: :ok

  defp validate_section!(section, env) when is_binary(section) do
    if nonempty_string?(section),
      do: :ok,
      else: compile_error!(env, section, "use a nonempty string for section")
  end

  defp validate_section!(section, env),
    do: compile_error!(env, section, "use a nonempty string for section")

  defp validate_state_classes!(nil, _env), do: :ok

  defp validate_state_classes!(classes, env) when is_list(classes) and classes != [] do
    cond do
      length(Enum.uniq(classes)) != length(classes) ->
        compile_error!(env, classes, "state_classes must not duplicate a class")

      Enum.any?(classes, &(not is_atom(&1) or &1 not in @state_classes)) ->
        compile_error!(
          env,
          classes,
          "state_classes must use state classes from #{inspect(@state_classes)}"
        )

      true ->
        :ok
    end
  end

  defp validate_state_classes!(classes, env),
    do:
      compile_error!(
        env,
        classes,
        "state_classes must be a nonempty list of state classes from #{inspect(@state_classes)}"
      )

  defp validate_scenario_waiver!(nil, _env), do: :ok

  defp validate_scenario_waiver!(%{reason: reason} = waiver, env)
       when map_size(waiver) == 1 and is_binary(reason) do
    if nonempty_string?(reason),
      do: :ok,
      else: compile_error!(env, reason, "write a nonempty waiver reason for waiver")
  end

  defp validate_scenario_waiver!(waiver, env),
    do: compile_error!(env, waiver, "waiver must be a map with exactly a nonempty reason")

  defp validate_scenario!(metadata, env) do
    validate_scenario_keyword_list!(metadata, env)
    validate_scenario_keys!(metadata, env)
    validate_scenario_literals!(metadata, env)
    validate_scenario_text!(metadata, env)
    validate_scenario_citations!(metadata, env)
    validate_scenario_waiver!(Keyword.get(metadata, :waiver), env)
  end

  defp validate_scenario_keyword_list!(metadata, env) do
    unless Keyword.keyword?(metadata),
      do: compile_error!(env, metadata, "use literal @scenario keyword metadata")

    case duplicate_key(metadata) do
      nil -> :ok
      duplicate -> compile_error!(env, duplicate, "declare each @scenario field once")
    end
  end

  defp validate_scenario_keys!(metadata, env) do
    unknown = Keyword.keys(metadata) -- @scenario_option_keys

    if unknown == [] do
      :ok
    else
      compile_error!(
        env,
        hd(unknown),
        "supported @scenario fields are #{inspect(@scenario_option_keys)}"
      )
    end
  end

  defp validate_scenario_literals!(metadata, env) do
    unless Enum.all?(Keyword.values(metadata), &literal_value?/1),
      do: compile_error!(env, metadata, "use literal values in @scenario metadata")
  end

  defp validate_scenario_text!(metadata, env) do
    desc = Keyword.get(metadata, :desc)

    unless nonempty_string?(desc),
      do: compile_error!(env, desc, "add a nonempty desc describing the Scenario's situation")

    title = Keyword.get(metadata, :title)

    if not is_nil(title) and not nonempty_string?(title),
      do: compile_error!(env, title, "use a nonempty string for title")
  end

  defp validate_scenario_citations!(metadata, env) do
    Enum.each([:persona, :twin], fn key ->
      value = Keyword.get(metadata, key)

      if not is_nil(value) and not nonempty_string?(value),
        do: compile_error!(env, value, "#{key} citations must be nonempty string IDs")
    end)

    validate_job_citation!(Keyword.get(metadata, :job, :missing), env)
    validate_state!(Keyword.get(metadata, :state, :missing), env)
  end

  defp validate_state!(:missing, _env), do: :ok

  defp validate_state!(state, _env) when state in @state_classes,
    do: :ok

  defp validate_state!([_ | _] = states, env) do
    if Enum.all?(states, &(&1 in @state_classes)) do
      :ok
    else
      compile_error!(
        env,
        states,
        "use one or more state classes from #{inspect(@state_classes)}"
      )
    end
  end

  defp validate_state!(state, env),
    do:
      compile_error!(
        env,
        state,
        "use one or more state classes from #{inspect(@state_classes)}"
      )

  defp validate_job_citation!(:missing, _env), do: :ok

  defp validate_job_citation!(job, env) when is_binary(job) do
    if nonempty_string?(job),
      do: :ok,
      else: compile_error!(env, job, "use a nonempty job string ID")
  end

  defp validate_job_citation!([_ | _] = jobs, env) do
    case Enum.find(jobs, &(not nonempty_string?(&1))) do
      nil ->
        :ok

      bad_member ->
        compile_error!(env, bad_member, "each job citation must be a nonempty string ID")
    end
  end

  defp validate_job_citation!(job, env),
    do: compile_error!(env, job, "use job: \"JOB-01\" or a nonempty list of job string IDs")

  defp validate_scenario_function!(:def, _name, args, _env) when length(args) in [0, 1], do: :ok

  defp validate_scenario_function!(kind, name, args, env) do
    compile_error!(
      env,
      {kind, name, length(args)},
      "@scenario must annotate a public def with arity 0 or 1"
    )
  end

  defp duplicate_key(keyword) do
    keyword
    |> Keyword.keys()
    |> Enum.frequencies()
    |> Enum.find_value(fn {key, count} -> if count > 1, do: key end)
  end

  defp literal_value?(value) when is_atom(value) or is_binary(value) or is_number(value), do: true
  defp literal_value?(value) when is_list(value), do: Enum.all?(value, &literal_value?/1)

  defp literal_value?(value) when is_tuple(value),
    do: value |> Tuple.to_list() |> Enum.all?(&literal_value?/1)

  defp literal_value?(value) when is_map(value),
    do: Enum.all?(value, fn {key, item} -> literal_value?(key) and literal_value?(item) end)

  defp literal_value?(_value), do: false

  defp nonempty_string?(value), do: is_binary(value) and String.trim(value) != ""

  defp compile_error!(env, value, correction) do
    raise CompileError,
      file: env.file,
      line: env.line,
      description: "invalid Fablebook Story declaration value #{inspect(value)}; #{correction}"
  end
end
