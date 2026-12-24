defmodule OperatorHost.Bundle do
  @moduledoc false
  @behaviour Fablebook.Bundle

  alias Fablebook.{Error, Render}
  alias Fablebook.Bundle.{Builder, Markup, Redact}

  @ids %{
    "book" => "operator",
    "story" => "dispatcher_recovery",
    "scenario" => "failed_shipment"
  }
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
  @policy %{
    tags: ~w(div main article header p h1 dl dt dd section h2 span footer button),
    attributes: ~w(aria-disabled aria-label class data-screen data-tone role type),
    unlisted_attributes: :reject
  }
  @private_patterns [
    ~r{(?i)(?:/Users/|/home/|/private/tmp/|[A-Z]:\\Users\\)},
    ~r{(?i)\b(?:password|passwd|secret|api[_-]?key|authorization|bearer|cookie|session(?:[_-]?(?:id|token))?|csrf(?:[_-]?token)?)\b\s*[:=]\s*\S+},
    ~r{\b[A-Z][A-Z0-9_]*(?:SECRET|TOKEN|PASSWORD|CREDENTIAL|SESSION|CSRF|API_KEY)[A-Z0-9_]*\s*=\s*\S+}
  ]

  @impl Fablebook.Bundle
  def root, do: @approved_root

  @impl Fablebook.Bundle
  def enrich(%{ids: @ids, entry: entry}) do
    with :ok <- verify_source_pin(),
         {:ok, source_manifest} <- read_json(@source_manifest),
         {:ok, source_lock} <- read_json(@source_lock) do
      provider(apply(entry.module, entry.function, []), entry, source_manifest, source_lock)
    end
  rescue
    _ -> error(:render_failed, "Bundle generation failed")
  end

  def enrich(_context), do: {:ok, %{}}

  @doc false
  def sanitize_markup(markup) do
    Markup.sanitize(markup, policy: @policy, transform: Redact.transform(redaction()))
  end

  @doc false
  def render_evidence(scenario) do
    with {:ok, markup} <- Render.render(scenario, %{}, :bundle),
         {:ok, safe_markup} <- sanitize_markup(IO.iodata_to_binary(markup)) do
      {:ok, %{markup: safe_markup, render_digest: Builder.digest(safe_markup)}}
    end
  end

  @doc false
  def build_artifacts(scenario, entry, source_manifest, source_lock, markup)
      when is_binary(markup) do
    with {:ok, safe_markup} <- sanitize_markup(markup) do
      artifacts(scenario, entry, source_manifest, source_lock, safe_markup)
    end
  end

  def build_artifacts(
        scenario,
        entry,
        source_manifest,
        source_lock,
        %{markup: markup, render_digest: render_digest}
      )
      when is_binary(markup) and is_binary(render_digest) do
    with {:ok, safe_markup} <- sanitize_markup(markup),
         true <- render_digest == Builder.digest(safe_markup) do
      artifacts(scenario, entry, source_manifest, source_lock, safe_markup)
    else
      _ -> error(:render_failed, "Rendered markup digest is invalid")
    end
  end

  def build_artifacts(_scenario, _entry, _source_manifest, _source_lock, _render_evidence),
    do: error(:render_failed, "Rendered markup is invalid")

  defp artifacts(scenario, entry, source_manifest, source_lock, safe_markup) do
    Builder.artifacts(
      %{
        ids: @ids,
        entry: entry,
        markup: safe_markup,
        render_digest: Builder.digest(safe_markup)
      },
      redact: redaction(),
      project_root: @repo_root,
      enrich: fn _context -> provider(scenario, entry, source_manifest, source_lock) end
    )
  end

  defp redaction do
    Redact.new(env: System.get_env(), cwd: File.cwd!(), build_path: Mix.Project.build_path())
  end

  defp provider(scenario, entry, source_manifest, source_lock) do
    with :ok <- validate_fixed_scenario(scenario, entry),
         {:ok, source} <- verified_source(source_manifest, source_lock),
         {:ok, citations, values} <- citation_projection(scenario, source),
         :ok <- validate_claims(scenario, entry, values),
         :ok <- validate_public_content(scenario, entry, citations, source) do
      {:ok, enrichment(entry, citations, source)}
    end
  rescue
    _ -> error(:broken_citation, "Pinned source evidence is invalid")
  end

  defp enrichment(entry, citations, source) do
    %{
      task: "Review the rendered failed-shipment Scenario and trace its source-backed facts.",
      situation: %{
        "text" => entry.description,
        "authored" => true,
        "supporting_citations" => ["/flows/1", "/cases/9"]
      },
      citations: citations,
      checks: %{"source_verification" => "pass"},
      fields: %{
        "source_sha" => source.source_sha,
        "brandbook_inventory_pin" => %{
          "name" => "logistify-brand",
          "repository" => source.repository,
          "tag" => source.tag,
          "commit" => source.commit
        }
      },
      markdown: %{
        task: "Review the fixed failed-shipment Scenario and trace its source-backed facts.",
        evidence: evidence_markdown(citations, source),
        checks: [
          "- Pinned source verification: pass\n",
          "- Uncaptured and stale evidence: not-run\n",
          "- Browser checks: not-run\n",
          "- Reproducibility checks: not-run\n"
        ]
      }
    }
  end

  defp evidence_markdown(citations, source) do
    rows =
      Enum.map(citations, fn citation ->
        "| #{table_cell(citation["claim"])} | `#{citation["path"]}` | `#{citation["pointer"]}` |\n"
      end)

    [
      "## Source evidence\n\n",
      "Public source: `#{source.repository}` at tag `#{source.tag}` (revision `#{source.commit}`).\n\n",
      "| Claim | Repository path | JSON Pointer |\n| --- | --- | --- |\n",
      rows,
      "\n",
      "The Logistify name is a fictional demo name and is not cleared for real-world use. Records and actions are illustrative.\n\n"
    ]
  end

  defp table_cell(value) when is_binary(value) do
    value
    |> String.replace("|", "\\|")
    |> String.replace(~r/[\r\n]+/, " ")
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
      facts["Driver"] == driver["name"],
      facts["Window"] == display_window(shipment["window"], event["at"]),
      facts["Weight"] == display_weight(shipment["weightKg"]),
      facts["Status since"] == display_instant(shipment["statusSince"], event["at"]),
      scenario.summary == values["/copy/console-failed-note"]["text"],
      scenario.action == expected_actions,
      Enum.map(Map.get(scenario, :facts, []), &Map.get(&1, :label)) ==
        ["Shipment", "Route", "Driver", "Window", "Weight", "Status since"]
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

  defp display_window(%{"start" => start, "end" => finish}, reference) do
    with {:ok, start} <- parse_instant(start),
         {:ok, finish} <- parse_instant(finish),
         {:ok, reference} <- parse_instant(reference),
         day when is_binary(day) <- day_label(start.date, reference.date) do
      "#{day}, #{start.time} to #{finish.time} CET"
    else
      _ -> nil
    end
  end

  defp display_window(_window, _reference), do: nil

  defp display_instant(instant, reference) do
    with {:ok, instant} <- parse_instant(instant),
         {:ok, reference} <- parse_instant(reference),
         day when is_binary(day) <- day_label(instant.date, reference.date) do
      "#{day}, #{instant.time} CET"
    else
      _ -> nil
    end
  end

  defp display_weight(kilograms) when is_integer(kilograms) and kilograms >= 0 do
    thousands =
      kilograms
      |> Integer.to_string()
      |> String.reverse()
      |> String.replace(~r/(\d{3})(?=\d)/, "\\1,")
      |> String.reverse()

    "#{thousands} kg"
  end

  defp display_weight(_kilograms), do: nil

  defp day_label(date, date), do: "Today"
  defp day_label(_date, _reference), do: nil

  defp parse_instant(instant) when is_binary(instant) do
    case Regex.run(~r/\A(\d{4}-\d{2}-\d{2})T(\d{2}:\d{2}):\d{2}\+01:00\z/, instant) do
      [_, date, time] -> {:ok, %{date: date, time: time}}
      _ -> :error
    end
  end

  defp parse_instant(_instant), do: :error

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

  defp valid_sha?(value), do: is_binary(value) and Regex.match?(~r/\A[a-f0-9]{64}\z/, value)

  defp error(type, message), do: {:error, %Error{type: type, message: message, details: %{}}}
end
