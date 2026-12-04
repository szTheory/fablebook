defmodule Fablebook.Testing do
  @moduledoc """
  Builds deterministic ExUnit cases from a trusted, compiled Fablebook Book.

  This module is intended for test modules and keeps the test runner out of the
  application runtime.
  """

  alias Fablebook.{Catalog, Error, Manifest, Rules}

  @manifest_assertion_options [:root, :output_dir]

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
        _ -> {:error, missing_case_evidence()}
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

  @doc "Evaluates one compiled Scenario through the shared Phase 11 rule boundary."
  @spec check_scenario(map() | {module(), String.t(), String.t()}, map()) :: map()
  def check_scenario(entry_or_selection, options \\ %{})

  def check_scenario(entry, options)
      when is_map(entry) and not is_struct(entry) and is_map(options) and not is_struct(options) do
    globals = Map.get(options, :globals, %{})
    rule_options = Map.delete(options, :globals)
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
      |> check_scenario(options)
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
        _ -> {:error, manifest_assertion_evidence_missing()}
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

  @doc "Registers one ExUnit test for every compiled Scenario in a Book."
  defmacro generate_tests(book_ast, options_ast \\ []) do
    book_module = Macro.expand(book_ast, __CALLER__)
    options = literal_options!(options_ast, __CALLER__)

    unless is_atom(book_module) do
      raise CompileError,
        file: __CALLER__.file,
        line: __CALLER__.line,
        description: "generate_tests/2 requires a compiled Book module"
    end

    case scenario_cases(book_module, Keyword.take(options, [:source_root])) do
      {:ok, []} ->
        raise CompileError,
          file: __CALLER__.file,
          line: __CALLER__.line,
          description: "generate_tests/2 cannot register an empty Scenario suite"

      {:ok, cases} ->
        runtime_options = options |> Keyword.delete(:source_root) |> Map.new()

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

            quote do
              @tag unquote(Macro.escape(tags))

              test unquote(test_name) do
                result =
                  Fablebook.Testing.check_scenario(
                    {unquote(book_module), unquote(scenario.story_id),
                     unquote(scenario.scenario_id)},
                    unquote(Macro.escape(runtime_options))
                  )

                Fablebook.Testing.report_scenario_result(result)

                assert result.verdict == :pass,
                       Fablebook.Testing.failure_message(result, unquote(Macro.escape(identity)))
              end
            end
          end)

        quote do
          (unquote_splicing(tests))
        end

      {:error, %Error{} = error} ->
        raise CompileError,
          file: __CALLER__.file,
          line: __CALLER__.line,
          description: "generate_tests/2 could not resolve Scenario evidence: #{error.message}"
    end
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
      reason =
        case finding.waiver do
          %{reason: waiver_reason} -> waiver_reason
          _ -> inspect(finding.issue || finding.error || finding.status)
        end

      IO.puts(
        "Fablebook Scenario #{scope}: #{finding.rule_id} [#{finding.status}] #{reason}; applied Waivers: #{waiver_count}"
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

  defp format_finding(finding) do
    reason =
      case finding.waiver do
        %{reason: waiver_reason} -> waiver_reason
        _ -> inspect(finding.issue || finding.error || finding.status)
      end

    "- #{finding.rule_id} [#{finding.status}] #{reason}"
  end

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
