defmodule Fablebook.Testing do
  @moduledoc """
  Builds deterministic ExUnit cases from a trusted, compiled Fablebook Book.

  This module is intended for test modules and keeps the test runner out of the
  application runtime.
  """

  alias Fablebook.{Catalog, Error, Manifest, Rules}

  @manifest_assertion_options [:root, :output_dir]
  @known_finding_keys [:count, :reason, :scenario, :story, :word]

  @doc "Returns sorted Scenario descriptors with project-relative declaration sources."
  @spec scenario_cases(module(), keyword()) :: {:ok, [map()]} | {:error, Error.t()}
  def scenario_cases(book_module, options \\ [])

  def scenario_cases(book_module, options)
      when is_atom(book_module) and is_list(options) do
    if Keyword.keyword?(options) and Keyword.keys(options) -- [:source_root] == [] do
      source_root = Keyword.get(options, :source_root, File.cwd!())

      with true <- is_binary(source_root) and Path.type(source_root) == :absolute,
           {:ok, catalog} <- Catalog.build(book_module),
           {:ok, cases} <- describe_scenarios(catalog, source_root) do
        {:ok, cases}
      else
        false -> {:error, missing_case_evidence()}
        {:error, %Error{} = error} -> {:error, error}
      end
    else
      {:error, invalid_case_options()}
    end
  rescue
    _ -> {:error, missing_case_evidence()}
  catch
    _kind, _reason -> {:error, missing_case_evidence()}
  end

  def scenario_cases(_book_module, _options), do: {:error, invalid_case_options()}

  @doc """
  Evaluates one compiled Scenario through the shared Phase 11 rule boundary.

  Only the `{book_module, story_id, scenario_id}` form reads the Book's canon and so
  runs `avoided_word`. A `:pass` for a Scenario map says nothing about avoided words.
  A known finding that names another `:story` or `:scenario` is ignored.
  """
  @spec check_scenario(map() | {module(), String.t(), String.t()}, map()) :: map()
  def check_scenario(entry_or_selection, options \\ %{})

  def check_scenario(entry, options)
      when is_map(entry) and not is_struct(entry) and is_map(options) and not is_struct(options) do
    globals = Map.get(options, :globals, %{})
    rule_options = options |> Map.delete(:globals) |> own_known_findings(entry)
    result = Rules.evaluate(entry, globals, rule_options)
    Map.put(result, :identity, scenario_identity(entry))
  rescue
    _ -> unavailable_result(:evaluation_failed, scenario_identity(entry))
  catch
    _kind, _reason -> unavailable_result(:evaluation_failed, scenario_identity(entry))
  end

  def check_scenario({book_module, story_id, scenario_id}, options)
      when is_atom(book_module) and is_binary(story_id) and is_binary(scenario_id) and
             is_map(options) and not is_struct(options) do
    with {:ok, catalog} <- Catalog.build(book_module),
         {:ok, scenario} <- Catalog.resolve(catalog, catalog.book.id, story_id, scenario_id) do
      scenario
      |> Map.put(:book_id, catalog.book.id)
      |> check_scenario(Map.put(options, :avoided_words, Rules.avoided_words(catalog.canon)))
    else
      _ ->
        unavailable_result(:scenario_not_found, %{
          book_id: nil,
          story_id: story_id,
          scenario_id: scenario_id
        })
    end
  rescue
    _ ->
      unavailable_result(:scenario_not_found, %{
        book_id: nil,
        story_id: story_id,
        scenario_id: scenario_id
      })
  catch
    _kind, _reason ->
      unavailable_result(:scenario_not_found, %{
        book_id: nil,
        story_id: story_id,
        scenario_id: scenario_id
      })
  end

  def check_scenario(_entry_or_selection, _options),
    do: unavailable_result(:invalid_selection, %{book_id: nil, story_id: nil, scenario_id: nil})

  @doc "Checks both committed Manifest files for a trusted compiled Book."
  @spec assert_manifest_current(module(), keyword()) :: :ok | {:error, Error.t()}
  def assert_manifest_current(book_module, options \\ [])

  def assert_manifest_current(book_module, options)
      when is_atom(book_module) and is_list(options) do
    if Keyword.keyword?(options) and Keyword.keys(options) -- @manifest_assertion_options == [] do
      root = Keyword.get(options, :root)
      output_dir = Keyword.get(options, :output_dir)

      with true <- valid_manifest_directory?(root),
           true <- valid_manifest_directory?(output_dir),
           {:ok, catalog} <- Catalog.build(book_module) do
        Manifest.check_current(output_dir, catalog, root)
      else
        false -> {:error, invalid_manifest_assertion_options()}
        {:error, %Error{} = error} -> {:error, error}
      end
    else
      {:error, invalid_manifest_assertion_options()}
    end
  rescue
    _ -> {:error, manifest_assertion_evidence_missing()}
  catch
    _kind, _reason -> {:error, manifest_assertion_evidence_missing()}
  end

  def assert_manifest_current(_book_module, _options),
    do: {:error, invalid_manifest_assertion_options()}

  @doc """
  Registers one ExUnit test for every compiled Scenario in a Book, and one for
  every Screen Story.

  A Screen Story's test fails when the Story lacks a required state class or phone
  width and records no Waiver, or records a Waiver it no longer needs. See
  `Fablebook.Story`. These Waivers are declared on the Story, and `:policy` does
  not soften the test.

  A Book with a `canon:` also gets the `avoided_word` rule. Rendered copy, with
  `aria-label`, `title`, `placeholder`, `alt` and the `value` that an input or a
  `datalist` suggestion shows, must not contain a word that a canon term lists
  under `avoid`, unless the same term lists it under `avoid_exceptions`. A regular
  plural counts. A new hit of a word that only Proposal terms list is a warning.

  Options are literal data:

    * `:waivers` - Waivers scoped to a Story or Scenario, such as
      `%{rule_id: "avoided_word", scope: {:story, "dispatch_board"}, reason: "..."}`
    * `:known_findings` - avoided-word known findings, each
      `%{story: "...", scenario: "...", word: "...", count: 1, reason: "..."}`,
      where `word` is the canon word. Each Scenario must match its entries
      exactly: more hits fail (a warning for a Proposal-only word), and fewer
      hits fail until the count is lowered or the entry is removed. A match is
      reported as a warning. Nothing writes this list. A Scenario under an
      `avoided_word` Waiver takes no entry.
    * `:policy` - `:strict` (the default) or `:draft`
    * `:authoritative_records` - the records citations resolve against
    * `:source_root` - the absolute root that test source paths are relative to
  """
  defmacro generate_tests(book_ast, options_ast \\ []) do
    book_module = Macro.expand(book_ast, __CALLER__)

    {known_findings, options} =
      options_ast |> literal_options!(__CALLER__) |> Keyword.pop(:known_findings, [])

    unless is_atom(book_module) do
      raise CompileError,
        file: __CALLER__.file,
        line: __CALLER__.line,
        description: "generate_tests/2 requires a compiled Book module"
    end

    if Keyword.has_key?(options, :avoided_words) do
      option_error!(__CALLER__, "avoided_words: is not an option; the words come from the canon")
    end

    source_options = Keyword.take(options, [:source_root])

    suite =
      with {:ok, cases} <- scenario_cases(book_module, source_options),
           {:ok, screens} <- screen_cases(book_module, source_options) do
        {:ok, cases, screens}
      end

    case suite do
      {:ok, [], _screens} ->
        raise CompileError,
          file: __CALLER__.file,
          line: __CALLER__.line,
          description: "generate_tests/2 cannot register an empty Scenario suite"

      {:ok, cases, screens} ->
        runtime_options = options |> Keyword.delete(:source_root) |> Map.new()
        waivers = Keyword.get(options, :waivers, [])
        known = known_findings!(known_findings, waivers, cases, __CALLER__)

        tests =
          Enum.map(cases, fn scenario ->
            identity = %{
              book_id: scenario.book_id,
              story_id: scenario.story_id,
              scenario_id: scenario.scenario_id
            }

            tags = [
              book_id: scenario.book_id,
              story_id: scenario.story_id,
              scenario_id: scenario.scenario_id,
              source_file: scenario.source.file,
              source_line: scenario.source.line
            ]

            test_name =
              "Scenario #{scenario.book_id}/#{scenario.story_id}/#{scenario.scenario_id}"

            scenario_options = scenario_options(runtime_options, known, scenario)

            quote do
              @tag unquote(Macro.escape(tags))

              test unquote(test_name) do
                result =
                  Fablebook.Testing.check_scenario(
                    {unquote(book_module), unquote(scenario.story_id),
                     unquote(scenario.scenario_id)},
                    unquote(Macro.escape(scenario_options))
                  )

                Fablebook.Testing.report_scenario_result(result)

                assert result.verdict == :pass,
                       Fablebook.Testing.failure_message(result, unquote(Macro.escape(identity)))
              end
            end
          end)

        screen_tests = Enum.map(screens, &screen_test(book_module, &1))

        quote do
          (unquote_splicing(tests ++ screen_tests))
        end

      {:error, %Error{} = error} ->
        raise CompileError,
          file: __CALLER__.file,
          line: __CALLER__.line,
          description: "generate_tests/2 could not resolve Scenario evidence: #{error.message}"
    end
  end

  @doc false
  def check_screen(book_module, story_id) do
    with {:ok, catalog} <- Catalog.build(book_module),
         %{} = story <- Enum.find(catalog.stories, &(&1.id == story_id and &1.tier == :screen)) do
      case screen_problems(Catalog.screen_report(story)) do
        [] ->
          :ok

        problems ->
          header = "Screen #{catalog.book.id}/#{story_id} did not pass"
          {:error, Enum.join([header | problems], "\n")}
      end
    else
      _ -> unchecked_screen(story_id)
    end
  rescue
    _ -> unchecked_screen(story_id)
  catch
    _kind, _reason -> unchecked_screen(story_id)
  end

  @doc "Mounts a compiled Scenario through the caller test module LiveView endpoint."
  defmacro mount_scenario(conn_ast, selection_ast) do
    quote do
      case Fablebook.Testing.__scenario_session__(unquote(selection_ast)) do
        {:ok, session} ->
          live_isolated(unquote(conn_ast), Fablebook.Testing.ScenarioLive, session: session)

        {:error, %Fablebook.Error{} = error} ->
          {:error, error}
      end
    end
  end

  @doc false
  def __scenario_session__({book_module, story_id, scenario_id})
      when is_atom(book_module) and is_binary(story_id) and is_binary(scenario_id) do
    with {:ok, catalog} <- Catalog.build(book_module),
         {:ok, _scenario} <- Catalog.resolve(catalog, catalog.book.id, story_id, scenario_id) do
      {:ok,
       %{
         "book_module" => book_module,
         "book_id" => catalog.book.id,
         "story_id" => story_id,
         "scenario_id" => scenario_id
       }}
    else
      _ -> {:error, unavailable_scenario(story_id, scenario_id)}
    end
  rescue
    _ -> {:error, unavailable_scenario(story_id, scenario_id)}
  catch
    _kind, _reason -> {:error, unavailable_scenario(story_id, scenario_id)}
  end

  def __scenario_session__(_selection),
    do: {:error, unavailable_scenario(nil, nil)}

  defp own_known_findings(options, entry) do
    Map.replace_lazy(options, :known_findings, fn entries ->
      Enum.filter(entries, fn known ->
        Map.get(known, :story, entry[:story_id]) == entry[:story_id] and
          Map.get(known, :scenario, entry[:id]) == entry[:id]
      end)
    end)
  end

  defp screen_cases(book_module, options) do
    source_root = Keyword.get(options, :source_root, File.cwd!())

    with {:ok, catalog} <- Catalog.build(book_module) do
      catalog.stories
      |> Enum.filter(&(&1.tier == :screen))
      |> Enum.reduce_while({:ok, []}, &describe_screen(&1, &2, catalog.book.id, source_root))
    end
  end

  defp describe_screen(story, {:ok, screens}, book_id, source_root) do
    case Catalog.relative_source(story, source_root) do
      {:ok, source} ->
        {:cont, {:ok, [%{book_id: book_id, story_id: story.id, source: source} | screens]}}

      {:error, %Error{} = error} ->
        {:halt, {:error, error}}
    end
  end

  defp screen_test(book_module, screen) do
    tags = [
      book_id: screen.book_id,
      story_id: screen.story_id,
      source_file: screen.source.file,
      source_line: screen.source.line
    ]

    quote do
      @tag unquote(Macro.escape(tags))

      test unquote("Screen #{screen.book_id}/#{screen.story_id}") do
        case Fablebook.Testing.check_screen(unquote(book_module), unquote(screen.story_id)) do
          :ok -> :ok
          {:error, message} -> flunk(message)
        end
      end
    end
  end

  defp screen_problems(%{missing: missing, stale: stale, phone?: phone?} = report) do
    %{waived: waived, phone_waived?: phone_waived?} = report

    [
      if(missing != [],
        do:
          "- Missing states: #{Enum.join(missing, ", ")}. Add a Scenario with state: for each, " <>
            "or waive it on the Story with waiver: %{reason: \"...\", " <>
            "states: #{inspect(waived ++ missing)}}"
      ),
      if(stale != [],
        do:
          "- Stale Waiver: a Scenario now covers #{Enum.join(stale, ", ")}. Remove it from the " <>
            "Story's waiver: states, and remove waiver: when none are left"
      ),
      if(not phone? and not phone_waived?,
        do:
          "- Missing phone width. Add :phone to viewports:, or waive it on the Story with " <>
            "phone_waiver: %{reason: \"...\"}"
      ),
      if(phone? and phone_waived?,
        do: "- Stale phone_waiver: the Story supports phone width. Remove phone_waiver:"
      )
    ]
    |> Enum.reject(&is_nil/1)
  end

  defp unchecked_screen(story_id) do
    {:error,
     "Screen #{story_id} could not be checked: the Book did not build, or it has no Screen " <>
       "Story with this ID"}
  end

  defp literal_options!(ast, caller) do
    options = literal_ast!(ast, caller)

    if is_list(options) and Keyword.keyword?(options) do
      options
    else
      raise CompileError,
        file: caller.file,
        line: caller.line,
        description: "generate_tests/2 options must be literal keyword values"
    end
  end

  defp literal_ast!({:__aliases__, _, _} = ast, caller), do: Macro.expand(ast, caller)

  defp literal_ast!({:%{}, _, pairs}, caller) do
    Map.new(pairs, fn {key, value} -> {literal_ast!(key, caller), literal_ast!(value, caller)} end)
  end

  defp literal_ast!({:{}, _, values}, caller),
    do: values |> Enum.map(&literal_ast!(&1, caller)) |> List.to_tuple()

  defp literal_ast!({key, value}, caller),
    do: {literal_ast!(key, caller), literal_ast!(value, caller)}

  defp literal_ast!(values, caller) when is_list(values),
    do: Enum.map(values, &literal_ast!(&1, caller))

  defp literal_ast!(value, _caller)
       when is_atom(value) or is_binary(value) or is_number(value),
       do: value

  defp literal_ast!(_ast, caller) do
    raise CompileError,
      file: caller.file,
      line: caller.line,
      description:
        "generate_tests/2 options must use literal data; runtime expressions are not evaluated"
  end

  defp scenario_options(options, known, scenario) do
    case Map.fetch(known, {scenario.story_id, scenario.scenario_id}) do
      {:ok, entries} -> Map.put(options, :known_findings, entries)
      :error -> options
    end
  end

  defp known_findings!(entries, waivers, cases, caller) when is_list(entries) do
    Enum.each(entries, &known_finding!(&1, waivers, cases, caller))
    identities = Enum.map(entries, &{&1.story, &1.scenario, Rules.word_key(&1.word)})

    case identities -- Enum.uniq(identities) do
      [] ->
        Enum.group_by(entries, &{&1.story, &1.scenario})

      [repeated | _] ->
        option_error!(
          caller,
          "known_findings: repeats the Story, Scenario and word #{inspect(repeated)}"
        )
    end
  end

  defp known_findings!(_entries, _waivers, _cases, caller),
    do: option_error!(caller, "known_findings: must be a list of entries")

  defp known_finding!(entry, waivers, cases, caller) do
    unless is_map(entry) and Enum.sort(Map.keys(entry)) == @known_finding_keys do
      option_error!(
        caller,
        "a known_findings: entry has exactly the keys story, scenario, word, count and " <>
          "reason, got: #{inspect(entry)}"
      )
    end

    %{story: story, scenario: scenario, word: word, count: count, reason: reason} = entry

    unless Enum.all?([story, scenario, word, reason], &nonblank?/1) and is_integer(count) and
             count > 0 do
      option_error!(
        caller,
        "a known_findings: entry needs nonblank story, scenario, word and reason strings " <>
          "and a positive integer count, got: #{inspect(entry)}"
      )
    end

    unless Enum.any?(cases, &(&1.story_id == story and &1.scenario_id == scenario)) do
      option_error!(caller, "known_findings: names no compiled Scenario: #{story}/#{scenario}")
    end

    if word_waived?(waivers, story, scenario) do
      option_error!(
        caller,
        "known_findings: has an entry for #{story}/#{scenario}, where an avoided_word " <>
          "Waiver would hide it; keep one of the two"
      )
    end
  end

  defp nonblank?(value), do: is_binary(value) and String.trim(value) != ""

  defp word_waived?(waivers, story, scenario) when is_list(waivers) do
    Enum.any?(waivers, fn
      %{rule_id: "avoided_word", scope: {:story, ^story}} -> true
      %{rule_id: "avoided_word", scope: {:scenario, ^story, ^scenario}} -> true
      _ -> false
    end)
  end

  defp word_waived?(_waivers, _story, _scenario), do: false

  defp option_error!(caller, description) do
    raise CompileError,
      file: caller.file,
      line: caller.line,
      description: "generate_tests/2: #{description}"
  end

  defp scenario_identity(entry) do
    %{
      book_id: Map.get(entry, :book_id),
      story_id: Map.get(entry, :story_id),
      scenario_id: Map.get(entry, :id)
    }
  end

  defp unavailable_result(issue, identity) do
    %{
      verdict: :gap,
      findings: [
        %{
          rule_id: "declared_component_input",
          status: :gap,
          evidence_status: :gap,
          severity: :unavailable,
          issue: issue,
          error: nil,
          citation: nil,
          waiver: nil
        }
      ],
      waiver_count: 0,
      policy_errors: [],
      markup: nil,
      identity: identity
    }
  end

  defp valid_manifest_directory?(path),
    do: is_binary(path) and String.trim(path) != "" and Path.type(path) == :absolute

  defp invalid_manifest_assertion_options do
    Error.new(
      :invalid_attrs,
      "Manifest assertion requires absolute root and output_dir options",
      %{
        kind: :testing,
        evidence: :manifest
      }
    )
  end

  defp manifest_assertion_evidence_missing do
    Error.new(:evidence_missing, "Committed Manifest evidence is unavailable", %{
      kind: :testing,
      evidence: :manifest
    })
  end

  defp unavailable_scenario(story_id, scenario_id) do
    Error.new(
      :scenario_not_found,
      "Selected compiled Scenario is unavailable",
      %{kind: :testing, story_id: story_id, scenario_id: scenario_id}
    )
  end

  @doc false
  def report_scenario_result(%{findings: findings, waiver_count: waiver_count} = result)
      when is_list(findings) and is_integer(waiver_count) do
    identity = Map.get(result, :identity, %{})

    scope =
      "#{Map.get(identity, :book_id)}/#{Map.get(identity, :story_id)}/#{Map.get(identity, :scenario_id)}"

    findings
    |> Enum.filter(&(&1.status in [:fail, :gap, :warning, :waived]))
    |> Enum.each(fn finding ->
      IO.puts(
        "Fablebook Scenario #{scope}: #{finding.rule_id} [#{finding.status}] #{finding_reason(finding)}; applied Waivers: #{waiver_count}"
      )
    end)

    :ok
  end

  def report_scenario_result(_result), do: :ok

  @doc false
  def failure_message(result, identity \\ nil) do
    identity = identity || Map.get(result, :identity, %{})

    [
      "Scenario #{Map.get(identity, :book_id)}/#{Map.get(identity, :story_id)}/#{Map.get(identity, :scenario_id)} did not pass",
      "Applied Waivers: #{Map.get(result, :waiver_count, 0)}",
      Enum.map(Map.get(result, :findings, []), &format_finding/1)
    ]
    |> List.flatten()
    |> Enum.join("\n")
  end

  defp format_finding(finding),
    do: "- #{finding.rule_id} [#{finding.status}] #{finding_reason(finding)}"

  defp finding_reason(%{waiver: %{reason: reason}}), do: reason
  defp finding_reason(%{message: message}), do: message
  defp finding_reason(finding), do: inspect(finding.issue || finding.error || finding.status)

  defp describe_scenarios(catalog, source_root) do
    rows =
      for story <- catalog.stories,
          scenario <- story.scenarios do
        {catalog.book.id, story.id, scenario.id, scenario}
      end
      |> Enum.sort_by(fn {book_id, story_id, scenario_id, _scenario} ->
        {book_id, story_id, scenario_id}
      end)

    Enum.reduce_while(rows, {:ok, []}, fn {book_id, story_id, scenario_id, scenario},
                                          {:ok, cases} ->
      case Catalog.relative_source(scenario, source_root) do
        {:ok, source} ->
          descriptor = %{
            book_module: catalog.book.module,
            book_id: book_id,
            story_id: story_id,
            scenario_id: scenario_id,
            title: scenario.title,
            source: source
          }

          {:cont, {:ok, [descriptor | cases]}}

        {:error, %Error{} = error} ->
          {:halt, {:error, error}}
      end
    end)
    |> case do
      {:ok, cases} -> {:ok, Enum.reverse(cases)}
      {:error, %Error{} = error} -> {:error, error}
    end
  end

  defp invalid_case_options do
    Error.new(:invalid_attrs, "Generated Scenario test options are invalid", %{kind: :testing})
  end

  defp missing_case_evidence do
    Error.new(
      :evidence_missing,
      "Generated Scenario tests require a compiled Book and contained source evidence",
      %{kind: :testing}
    )
  end
end
