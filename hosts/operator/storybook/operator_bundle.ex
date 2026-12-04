defmodule OperatorHost.Bundle do
  @moduledoc false

  alias Fablebook.{Catalog, Error, Render}

  @selector "operator/dispatcher_recovery/failed_shipment"
  @records_path "records/logistify/logistify-records.json"
  @pointers [
    "/flows/1",
    "/cases/9",
    "/shipments/0",
    "/drivers/0",
    "/events/2",
    "/copy/console-failed-note",
    "/copy/console-failed-reassign",
    "/copy/console-failed-retry"
  ]
  @repo_root Path.expand("../../../", __DIR__)
  @source_manifest Path.join(
                     @repo_root,
                     ".planning/milestones/v0.7-phases/08-first-inspectable-book-and-local-host-path/08-LOGISTIFY-SOURCE.json"
                   )
  @source_lock Path.join(@repo_root, "brand_sources.lock.json")
  @approved_root Path.join(@repo_root, "_build/operator_host/bundles")
  @allowed_tags ~w(div main article header p h1 dl dt dd section h2 span footer)
  @allowed_attributes ~w(aria-label class data-screen role)
  @private_patterns [
    ~r{(?i)(?:/Users/|/home/|/private/tmp/|[A-Z]:\\Users\\)},
    ~r{(?i)\b(?:password|passwd|secret|api[_-]?key|authorization|bearer|cookie|session(?:[_-]?(?:id|token))?|csrf(?:[_-]?token)?)\b\s*[:=]\s*\S+},
    ~r{\b[A-Z][A-Z0-9_]*(?:SECRET|TOKEN|PASSWORD|CREDENTIAL|SESSION|CSRF|API_KEY)[A-Z0-9_]*\s*=\s*\S+}
  ]

  @doc false
  def generate(selector, output) do
    with :ok <- validate_selector(selector),
         {:ok, destination} <- safe_destination(output),
         :ok <- verify_source_pin(),
         {:ok, source_manifest} <- read_json(@source_manifest),
         {:ok, source_lock} <- read_json(@source_lock),
         {:ok, entry, scenario} <- fixed_scenario(),
         {:ok, render_evidence} <- render_evidence(scenario),
         {:ok, artifacts} <-
           build_artifacts(
             scenario,
             entry,
             source_manifest,
             source_lock,
             render_evidence
           ),
         :ok <- publish(destination, artifacts) do
      {:ok, :written}
    end
  rescue
    _ -> error(:render_failed, "Bundle generation failed")
  end

  @doc false
  def render_evidence(scenario) do
    with {:ok, markup} <- Render.render(scenario, %{}, :bundle),
         {:ok, safe_markup} <- sanitize_markup(IO.iodata_to_binary(markup)) do
      {:ok, %{markup: safe_markup, render_digest: digest(safe_markup)}}
    end
  end

  @doc false
  def build_artifacts(scenario, entry, source_manifest, source_lock, markup)
      when is_binary(markup) do
    with {:ok, safe_markup} <- sanitize_markup(markup) do
      do_build_artifacts(
        scenario,
        entry,
        source_manifest,
        source_lock,
        safe_markup,
        digest(safe_markup)
      )
    end
  end

  @doc false
  def build_artifacts(
        scenario,
        entry,
        source_manifest,
        source_lock,
        %{markup: markup, render_digest: render_digest}
      )
      when is_binary(markup) and is_binary(render_digest) do
    with {:ok, safe_markup} <- sanitize_markup(markup),
         true <- render_digest == digest(safe_markup) do
      do_build_artifacts(
        scenario,
        entry,
        source_manifest,
        source_lock,
        safe_markup,
        render_digest
      )
    else
      _ -> error(:render_failed, "Rendered markup digest is invalid")
    end
  end

  def build_artifacts(_scenario, _entry, _source_manifest, _source_lock, _render_evidence),
    do: error(:render_failed, "Rendered markup is invalid")

  defp do_build_artifacts(
         scenario,
         entry,
         source_manifest,
         source_lock,
         safe_markup,
         render_digest
       ) do
    with :ok <- validate_fixed_scenario(scenario, entry),
         {:ok, scenario_source} <- Catalog.relative_source(entry, @repo_root),
         {:ok, source} <- verified_source(source_manifest, source_lock),
         {:ok, citations, values} <- citation_projection(scenario, source),
         :ok <- validate_claims(scenario, entry, values),
         :ok <- validate_public_content(scenario, entry, citations, source) do
      situation = %{
        "text" => entry.description,
        "authored" => true,
        "supporting_citations" => ["/flows/1", "/cases/9"]
      }

      contract = Render.operator_contract()
      markdown = build_markdown(entry, situation, contract, safe_markup, citations, source)

      bundle = %{
        "schema" => "fablebook.bundle/1",
        "ids" => %{
          "book" => "operator",
          "story" => "dispatcher_recovery",
          "scenario" => "failed_shipment"
        },
        "scenario_source" => %{
          "file" => scenario_source.file,
          "line" => scenario_source.line
        },
        "task" =>
          "Review the rendered failed-shipment Scenario and trace its source-backed facts.",
        "situation" => situation,
        "contract" => contract,
        "markup" => safe_markup,
        "render_digest" => render_digest,
        "citations" => citations,
        "files" => %{"markdown" => "BUNDLE.md", "json" => "bundle.json"},
        "checks" => %{
          "source_verification" => "pass",
          "uncaptured_evidence" => "not-run",
          "stale_evidence" => "not-run",
          "browser" => "not-run",
          "reproducibility" => "not-run"
        },
        "est_tokens" => div(byte_size(markdown) + 3, 4),
        "source_sha" => source.source_sha,
        "brandbook_inventory_pin" => %{
          "name" => "logistify-brand",
          "repository" => source.repository,
          "tag" => source.tag,
          "commit" => source.commit
        }
      }

      {:ok, %{markdown: markdown, json: stable_json(bundle), data: bundle}}
    end
  rescue
    _ -> error(:broken_citation, "Pinned source evidence is invalid")
  end

  @doc false
  def sanitize_markup(markup) when is_binary(markup) and byte_size(markup) <= 131_072 do
    markup =
      markup
      |> String.replace("\r\n", "\n")
      |> String.replace("\r", "\n")
      |> drop_runtime_attributes()
      |> then(&Regex.replace(~r/>[\t\n\r ]+</, &1, "><"))
      |> String.trim()

    with :ok <- validate_markup(markup) do
      {:ok, markup}
    else
      _ -> error(:render_failed, "Rendered markup contains unsupported content")
    end
  rescue
    _ -> error(:render_failed, "Rendered markup is invalid")
  end

  def sanitize_markup(_markup), do: error(:render_failed, "Rendered markup is invalid")

  defp validate_selector(@selector), do: :ok

  defp validate_selector(_selector),
    do: error(:scenario_not_found, "Unsupported Scenario selector")

  defp fixed_scenario do
    with {:ok, catalog} <- Catalog.load(OperatorHost.Book, "bundle"),
         {:ok, entry} <-
           Catalog.resolve(catalog, "operator", "dispatcher_recovery", "failed_shipment"),
         true <- entry.arity == 0 do
      {:ok, entry, apply(entry.module, entry.function, [])}
    else
      _ -> error(:scenario_not_found, "The fixed Scenario is unavailable")
    end
  end

  defp validate_fixed_scenario(scenario, entry) when is_map(scenario) and is_map(entry) do
    if Map.get(entry, :id) == "failed_shipment" and
         Map.get(entry, :story_id) == "dispatcher_recovery" and
         Map.get(entry, :module) == OperatorHost.Book.DispatcherRecovery and
         Map.get(entry, :function) == :failed_shipment and Map.get(entry, :arity) == 0 and
         Map.get(scenario, :id) == "failed_shipment" and
         Map.get(entry, :title) == Map.get(scenario, :title) do
      :ok
    else
      error(:invalid_scenario, "Scenario identity is invalid")
    end
  end

  defp validate_fixed_scenario(_scenario, _entry),
    do: error(:invalid_scenario, "Scenario identity is invalid")

  defp verify_source_pin do
    script = Path.join(@repo_root, "bin/verify_logistify_source")

    case System.cmd(script, ["--check-pinned"], cd: @repo_root, stderr_to_stdout: true) do
      {_output, 0} -> :ok
      _ -> error(:evidence_missing, "Pinned source verification failed")
    end
  rescue
    _ -> error(:evidence_missing, "Pinned source verification failed")
  end

  defp read_json(path) do
    with {:ok, bytes} <- File.read(path),
         decoded when is_map(decoded) <- :json.decode(bytes) do
      {:ok, decoded}
    else
      _ -> error(:evidence_missing, "Pinned source evidence is unavailable")
    end
  rescue
    _ -> error(:evidence_missing, "Pinned source evidence is unavailable")
  end

  defp verified_source(manifest, lock) do
    with true <- manifest["format"] == "fablebook-logistify-source/v2",
         repository when is_binary(repository) <- manifest["repository"],
         tag when is_binary(tag) <- manifest["tag"],
         commit when is_binary(commit) <- manifest["commit"],
         sources when is_list(sources) <- manifest["sources"],
         [records] <- Enum.filter(sources, &(&1["path"] == @records_path)),
         true <- is_list(records["excerpts"]),
         true <- valid_sha?(records["whole_file_sha256"]),
         books when is_list(books) <- lock["books"],
         [book] <- Enum.filter(books, &(&1["name"] == "logistify-brand")),
         true <- lock["schema"] == "fablebook-brand-sources/v1",
         true <- book["tag"] == tag and book["commit"] == commit,
         true <- book["clone_url"] == repository <> ".git" do
      {:ok,
       %{
         repository: repository,
         tag: tag,
         commit: commit,
         source_sha: records["whole_file_sha256"],
         excerpts: records["excerpts"],
         disclosures: manifest["disclosures"]
       }}
    else
      _ -> error(:evidence_missing, "Pinned source manifest does not match the source lock")
    end
  end

  defp citation_projection(scenario, source) do
    citations = Map.get(scenario, :citations)

    with true <- is_list(citations),
         {:ok, pointers} <- citation_pointers(citations),
         true <- pointers == @pointers,
         {:ok, excerpts} <- decode_excerpts(source.excerpts, @pointers) do
      expected_url = "#{source.repository}/blob/#{source.commit}/#{@records_path}"

      if Enum.all?(citations, fn citation ->
           citation.path == @records_path and citation.url == expected_url
         end) do
        rows =
          Enum.map(@pointers, fn pointer ->
            excerpt = Map.fetch!(excerpts, pointer)

            %{
              "claim" => excerpt.claim,
              "path" => @records_path,
              "pointer" => pointer,
              "repository" => source.repository,
              "revision" => source.commit
            }
          end)

        {:ok, rows, Map.new(excerpts, fn {pointer, excerpt} -> {pointer, excerpt.value} end)}
      else
        error(:broken_citation, "Scenario citations do not match the pinned source")
      end
    else
      _ -> error(:broken_citation, "Scenario citations do not match the pinned source")
    end
  end

  defp citation_pointers(citations) do
    Enum.reduce_while(citations, {:ok, []}, fn
      %{path: path, section: section, url: url}, {:ok, acc}
      when is_binary(path) and is_binary(section) and is_binary(url) ->
        case Regex.run(~r/JSON Pointer (\/[^\s]+)\z/, section) do
          [_, pointer] -> {:cont, {:ok, acc ++ [pointer]}}
          _ -> {:halt, :error}
        end

      _, _ ->
        {:halt, :error}
    end)
  end

  defp decode_excerpts(excerpts, pointers) do
    decoded =
      Enum.reduce_while(excerpts, {:ok, %{}}, fn excerpt, {:ok, acc} ->
        case {excerpt["citation"], Base.decode64(excerpt["base64"] || "")} do
          {"pointer: " <> pointer, {:ok, bytes}} ->
            if Map.has_key?(acc, pointer) do
              {:halt, :error}
            else
              try do
                value = :json.decode(bytes)
                {:cont, {:ok, Map.put(acc, pointer, %{claim: excerpt["claim"], value: value})}}
              rescue
                _ -> {:halt, :error}
              end
            end

          _ ->
            {:cont, {:ok, acc}}
        end
      end)

    with {:ok, values} <- decoded,
         true <- Enum.all?(pointers, &Map.has_key?(values, &1)) do
      {:ok, values}
    else
      _ -> :error
    end
  end

  defp validate_claims(scenario, entry, values) do
    shipment = values["/shipments/0"]
    driver = values["/drivers/0"]
    event = values["/events/2"]
    failed_case = values["/cases/9"]
    flow = values["/flows/1"]
    facts = facts_by_label(Map.get(scenario, :facts))

    expected_actions = [
      values["/copy/console-failed-reassign"]["text"],
      values["/copy/console-failed-retry"]["text"]
    ]

    checks = [
      entry.title == scenario.title,
      failed_case["title"] == scenario.title,
      failed_case["records"]["shipmentIds"] == [shipment["id"]],
      flow["shipmentId"] == shipment["id"],
      scenario.status == shipment["status"],
      facts["Shipment"] == shipment["id"],
      facts["Route"] == shipment["routeText"],
      facts["Driver before reassignment"] == driver["name"],
      facts["Failure reported"] == display_timestamp(event["at"]),
      scenario.summary == values["/copy/console-failed-note"]["text"],
      scenario.action == expected_actions,
      Enum.map(Map.get(scenario, :facts, []), &Map.get(&1, :label)) ==
        ["Shipment", "Route", "Driver before reassignment", "Failure reported"]
    ]

    if Enum.all?(checks, &(&1 == true)) do
      :ok
    else
      error(:broken_citation, "Scenario claims do not match pinned source excerpts")
    end
  rescue
    _ -> error(:broken_citation, "Scenario claims do not match pinned source excerpts")
  end

  defp facts_by_label(facts) when is_list(facts) do
    Map.new(facts, fn %{label: label, value: value} -> {label, value} end)
  end

  defp facts_by_label(_facts), do: %{}

  defp display_timestamp(timestamp) when is_binary(timestamp) do
    case Regex.run(
           ~r/\A(\d{4}-\d{2}-\d{2})T(\d{2}:\d{2}):\d{2}([+-]\d{2}:\d{2})\z/,
           timestamp
         ) do
      [_, date, time, offset] -> "#{date} #{time} #{offset}"
      _ -> nil
    end
  end

  defp display_timestamp(_timestamp), do: nil

  defp validate_public_content(scenario, entry, citations, source) do
    texts =
      [entry.title, entry.description, scenario.title, scenario.status, scenario.summary] ++
        Enum.flat_map(Map.get(scenario, :facts, []), fn fact -> [fact.label, fact.value] end) ++
        Map.get(scenario, :action, []) ++
        Enum.map(citations, & &1["claim"]) ++
        Map.values(source.disclosures || %{})

    if Enum.all?(texts, &(is_binary(&1) and safe_public_text?(&1))) do
      :ok
    else
      error(:invalid_scenario, "Scenario content contains unsupported private data")
    end
  end

  defp safe_public_text?(text),
    do: Enum.all?(@private_patterns, &(not Regex.match?(&1, text)))

  defp validate_markup(markup) do
    forbidden = Regex.match?(~r/<!|javascript:|data:text\/html|\son[a-z]+\s*=/i, markup)
    tokens = Regex.split(~r/(<[^>]*>)/, markup, include_captures: true, trim: true)

    with false <- forbidden,
         {:ok, []} <- validate_markup_tokens(tokens, []) do
      :ok
    else
      _ -> :error
    end
  end

  defp validate_markup_tokens([], stack), do: {:ok, stack}

  defp validate_markup_tokens([token | rest], stack) do
    if String.starts_with?(token, "<") do
      with {:ok, tag, closing?, attributes} <- parse_tag(token),
           true <- tag in @allowed_tags,
           :ok <- validate_attributes(attributes) do
        cond do
          closing? and List.first(stack) == tag ->
            validate_markup_tokens(rest, tl(stack))

          closing? ->
            :error

          true ->
            validate_markup_tokens(rest, [tag | stack])
        end
      else
        _ -> :error
      end
    else
      if String.contains?(token, "<"), do: :error, else: validate_markup_tokens(rest, stack)
    end
  end

  defp parse_tag(token) do
    case Regex.run(~r{\A<(/?)([a-z][a-z0-9-]*)(.*?)>\z}s, token) do
      [_, closing, tag, attributes] ->
        if closing == "" or String.trim(attributes) == "" do
          {:ok, tag, closing == "/", attributes}
        else
          :error
        end

      _ ->
        :error
    end
  end

  defp validate_attributes(attributes) do
    if Regex.match?(~r/\A(?:\s+[a-z][a-z0-9:_-]*="[^"]*")*\s*\z/i, attributes) do
      names =
        Regex.scan(~r/\s+([a-z][a-z0-9:_-]*)="[^"]*"/i, attributes, capture: :all_but_first)
        |> List.flatten()

      if Enum.all?(names, &(&1 in @allowed_attributes)), do: :ok, else: :error
    else
      :error
    end
  end

  defp drop_runtime_attributes(markup) do
    Regex.replace(~r/<[^>]*>/, markup, fn tag ->
      Regex.replace(
        ~r/\s+(?:id|data-phx-[a-z0-9_-]+|(?:data-)?(?:csrf(?:[_-]?token)?|session(?:[_-]?(?:id|token))?))\s*=\s*(?:"[^"]*"|'[^']*'|[^\s>]+)/i,
        tag,
        ""
      )
    end)
  end

  defp build_markdown(entry, situation, contract, markup, citations, source) do
    fence = String.duplicate("`", max(3, longest_backtick_run(markup) + 1))

    rows =
      Enum.map(citations, fn citation ->
        "| #{table_cell(citation["claim"])} | `#{citation["path"]}` | `#{citation["pointer"]}` |\n"
      end)

    [
      "# Fablebook Scenario Bundle\n\n",
      "## Task\n\n",
      "Review the fixed failed-shipment Scenario and trace its source-backed facts.\n\n",
      "## Situation\n\n",
      "**#{entry.title}**\n\n",
      "#{situation["text"]}\n\n",
      "Authored framing; supporting evidence: `#{Enum.join(situation["supporting_citations"], "`, `")}`.\n\n",
      "## Contract\n\n",
      contract_markdown(contract),
      "## Rendered markup\n\n",
      fence,
      "html\n",
      markup,
      "\n",
      fence,
      "\n\n",
      "## Source evidence\n\n",
      "Public source: `#{source.repository}` at tag `#{source.tag}` (revision `#{source.commit}`).\n\n",
      "| Claim | Repository path | JSON Pointer |\n| --- | --- | --- |\n",
      rows,
      "\n",
      "The Logistify name is a fictional demo name and is not cleared for real-world use. Records and actions are illustrative.\n\n",
      "## Checks\n\n",
      "- Pinned source verification: pass\n",
      "- Uncaptured and stale evidence: not-run\n",
      "- Browser checks: not-run\n",
      "- Reproducibility checks: not-run\n"
    ]
    |> IO.iodata_to_binary()
  end

  defp contract_markdown(%{"status" => "present", "declaration" => declaration}) do
    attr_rows =
      Enum.map(declaration["attrs"], fn attr ->
        [
          "- `:#{attr["name"]}` (`:#{attr["type"]}`",
          if(attr["required"], do: ", required)", else: ")"),
          " — ",
          contract_doc_text(attr["doc"]),
          "\n"
        ]
      end)

    slots =
      case declaration["slots"] do
        [] ->
          "Declared slots: none.\n\n"

        declared_slots ->
          [
            "Declared slots:\n\n",
            Enum.map(declared_slots, fn slot ->
              "- `:#{slot["name"]}`#{if(slot["required"], do: " (required)", else: "")} — #{contract_doc_text(slot["doc"])}\n"
            end),
            "\n"
          ]
      end

    [
      "**Status: present.** Declared by `#{declaration["component"]}`.\n\n",
      contract_doc_text(declaration["doc"]),
      "\n\nAttributes:\n\n",
      attr_rows,
      "\n",
      slots
    ]
  end

  defp contract_markdown(%{"status" => "missing"}) do
    "**Status: missing.** The presenter declares no attrs or slots. No Contract fields are inferred from Scenario data or rendered HTML. **BND-02 remains pending.**\n\n"
  end

  defp contract_doc_text(doc) when is_binary(doc), do: doc
  defp contract_doc_text(:null), do: "No documentation provided."

  defp table_cell(value) when is_binary(value) do
    value
    |> String.replace("|", "\\|")
    |> String.replace(~r/[\r\n]+/, " ")
  end

  defp longest_backtick_run(markup) do
    Regex.scan(~r/`+/, markup)
    |> List.flatten()
    |> Enum.map(&byte_size/1)
    |> Enum.max(fn -> 0 end)
  end

  defp safe_destination(output) when is_binary(output) do
    if String.trim(output) == "" or String.contains?(output, <<0>>) do
      error(:path_rejected, "Output destination is invalid")
    else
      cwd = File.cwd!()
      destination = Path.expand(output, cwd)

      with true <- strict_descendant?(destination, @approved_root),
           true <- lexical_path_safe?(output, cwd, destination),
           :ok <- inspect_path_chain(destination) do
        {:ok, destination}
      else
        _ -> error(:path_rejected, "Output destination is outside the approved bundle directory")
      end
    end
  rescue
    _ -> error(:path_rejected, "Output destination is invalid")
  end

  defp safe_destination(_output),
    do: error(:path_rejected, "Output destination is invalid")

  defp lexical_path_safe?(output, cwd, destination) do
    {current, parts} =
      case Path.type(output) do
        :absolute ->
          [root | rest] = Path.split(output)
          {root, rest}

        :relative ->
          {cwd, Path.split(output)}
      end

    initial_project = within?(current, @repo_root)
    initial_approved = within?(current, @approved_root)

    result =
      Enum.reduce_while(parts, {:ok, current, initial_project, initial_approved}, fn part,
                                                                                     {:ok, path,
                                                                                      project_seen,
                                                                                      approved_seen} ->
        next =
          cond do
            part in ["", "."] -> path
            part == ".." -> Path.dirname(path)
            true -> Path.join(path, part)
          end

        project_seen = project_seen or within?(next, @repo_root)
        approved_seen = approved_seen or within?(next, @approved_root)

        if (project_seen and not within?(next, @repo_root)) or
             (approved_seen and not within?(next, @approved_root)) do
          {:halt, :error}
        else
          {:cont, {:ok, next, project_seen, approved_seen}}
        end
      end)

    case result do
      {:ok, _path, _project_seen, _approved_seen} -> Path.expand(output, cwd) == destination
      _ -> false
    end
  end

  defp inspect_path_chain(destination) do
    with {:ok, root_stat} <- File.lstat(@repo_root),
         true <- root_stat.type == :directory do
      relative = Path.relative_to(destination, @repo_root)
      components = String.split(relative, "/", trim: true)
      inspect_components(@repo_root, components, 0, length(components))
    else
      _ -> :error
    end
  end

  defp inspect_components(_current, [], _index, _count), do: :ok

  defp inspect_components(current, [component | rest], index, count) do
    path = Path.join(current, component)

    case File.lstat(path) do
      {:ok, %{type: :directory}} -> inspect_components(path, rest, index + 1, count)
      {:error, :enoent} when index == count - 1 -> :ok
      {:error, :enoent} -> :ok
      _ -> :error
    end
  end

  defp ensure_parent_directories(destination) do
    parent = Path.dirname(destination)
    relative = Path.relative_to(parent, @repo_root)
    components = String.split(relative, "/", trim: true)

    with {:ok, %{type: :directory}} <- File.lstat(@repo_root) do
      Enum.reduce_while(components, {:ok, @repo_root}, fn component, {:ok, current} ->
        next = Path.join(current, component)

        case File.lstat(next) do
          {:ok, %{type: :directory}} ->
            {:cont, {:ok, next}}

          {:error, :enoent} ->
            case File.mkdir(next) do
              :ok ->
                case File.lstat(next) do
                  {:ok, %{type: :directory}} -> {:cont, {:ok, next}}
                  _ -> {:halt, :error}
                end

              {:error, :eexist} ->
                case File.lstat(next) do
                  {:ok, %{type: :directory}} -> {:cont, {:ok, next}}
                  _ -> {:halt, :error}
                end

              _ ->
                {:halt, :error}
            end

          _ ->
            {:halt, :error}
        end
      end)
      |> case do
        {:ok, _parent} -> {:ok, parent}
        _ -> error(:path_rejected, "Output parent is not a safe directory")
      end
    else
      _ -> error(:path_rejected, "Output root is not a safe directory")
    end
  end

  defp publish(destination, artifacts) do
    case existing_destination(destination, artifacts) do
      :identical ->
        :ok

      :missing ->
        with {:ok, parent} <- ensure_parent_directories(destination),
             :ok <- inspect_path_chain(destination),
             {:ok, stage} <- create_stage(parent) do
          try do
            with :ok <- write_stage(stage, artifacts),
                 :ok <- inspect_path_chain(destination) do
              publish_stage(stage, destination, artifacts)
            end
          after
            cleanup_stage(stage)
          end
        else
          {:error, _} = error -> error
          _ -> error(:path_rejected, "Bundle publication failed")
        end

      {:error, _} = error ->
        error
    end
  rescue
    _ -> error(:path_rejected, "Bundle publication failed")
  end

  defp existing_destination(destination, artifacts) do
    case File.lstat(destination) do
      {:error, :enoent} -> :missing
      {:ok, %{type: :directory}} -> compare_existing(destination, artifacts)
      _ -> error(:path_rejected, "Output destination already exists and is unsafe")
    end
  end

  defp compare_existing(destination, artifacts) do
    with {:ok, files} <- File.ls(destination),
         true <- Enum.sort(files) == ["BUNDLE.md", "bundle.json"],
         :ok <- regular_file(Path.join(destination, "BUNDLE.md")),
         :ok <- regular_file(Path.join(destination, "bundle.json")),
         {:ok, markdown} <- File.read(Path.join(destination, "BUNDLE.md")),
         {:ok, json} <- File.read(Path.join(destination, "bundle.json")),
         true <- markdown == artifacts.markdown and json == artifacts.json do
      :identical
    else
      _ -> error(:path_rejected, "Output destination conflicts with an existing bundle")
    end
  end

  defp regular_file(path) do
    case File.lstat(path) do
      {:ok, %{type: :regular}} -> :ok
      _ -> :error
    end
  end

  defp create_stage(parent) do
    name = ".fablebook-bundle-stage-#{System.unique_integer([:positive, :monotonic])}"
    path = Path.join(parent, name)

    case File.mkdir(path) do
      :ok -> {:ok, path}
      _ -> error(:path_rejected, "Could not create bundle staging directory")
    end
  end

  defp write_stage(stage, artifacts) do
    with {:ok, %{type: :directory}} <- File.lstat(stage),
         :ok <-
           File.write(Path.join(stage, "BUNDLE.md"), artifacts.markdown, [:binary, :exclusive]),
         :ok <- File.write(Path.join(stage, "bundle.json"), artifacts.json, [:binary, :exclusive]),
         :ok <- regular_file(Path.join(stage, "BUNDLE.md")),
         :ok <- regular_file(Path.join(stage, "bundle.json")) do
      :ok
    else
      _ -> error(:path_rejected, "Could not stage the complete bundle")
    end
  end

  defp publish_stage(stage, destination, artifacts) do
    case File.lstat(destination) do
      {:error, :enoent} ->
        case File.rename(stage, destination) do
          :ok ->
            :ok

          {:error, _} ->
            case existing_destination(destination, artifacts) do
              :identical ->
                :ok

              _ ->
                error(:path_rejected, "Bundle publication collided with an existing destination")
            end
        end

      _ ->
        case existing_destination(destination, artifacts) do
          :identical -> :ok
          _ -> error(:path_rejected, "Bundle publication collided with an existing destination")
        end
    end
  end

  defp cleanup_stage(stage) do
    case File.lstat(stage) do
      {:ok, _} -> File.rm_rf(stage)
      _ -> :ok
    end
  end

  defp strict_descendant?(path, root), do: path != root and within?(path, root)

  defp within?(path, root), do: path == root or String.starts_with?(path, root <> "/")

  defp valid_sha?(value), do: is_binary(value) and Regex.match?(~r/\A[a-f0-9]{64}\z/, value)

  defp stable_json(value) do
    encoded =
      :json.encode(value, fn
        map, encode when is_map(map) ->
          map
          |> Enum.sort_by(fn {key, _value} -> key end)
          |> :json.encode_key_value_list(encode)

        other, encode ->
          :json.encode_value(other, encode)
      end)

    IO.iodata_to_binary(encoded) <> "\n"
  end

  defp digest(markup), do: :crypto.hash(:sha256, markup) |> Base.encode16(case: :lower)

  defp error(type, message), do: {:error, %Error{type: type, message: message, details: %{}}}
end
