defmodule Fablebook.Bundle.Builder do
  @moduledoc false

  alias Fablebook.Bundle.{Bounded, Contract, Markdown, Markup, Redact}
  alias Fablebook.{Catalog, Error, Render}

  @schema "fablebook.bundle/1"
  @default_task "Review the rendered Scenario against its Contract."
  @default_timeout 10_000
  @frozen ~w(schema ids scenario_source task situation contract markup render_digest citations
    files checks est_tokens capture)
  @enrichment_keys [:task, :situation, :citations, :checks, :fields, :markdown]
  @markdown_keys [:task, :situation_note, :evidence, :checks]

  @spec build(%{ids: map(), entry: map()}, keyword()) ::
          {:ok, %{markdown: binary(), json: binary(), data: map()}} | {:error, Error.t()}
  def build(%{ids: ids, entry: entry}, opts) do
    with {:ok, evidence} <- render_evidence(entry, opts) do
      artifacts(Map.merge(evidence, %{ids: ids, entry: entry}), opts)
    end
  end

  @spec render_evidence(map(), keyword()) ::
          {:ok, %{markup: binary(), render_digest: binary()}} | {:error, Error.t()}
  def render_evidence(entry, opts) do
    ctx = context(opts)
    timeout = timeout(opts)

    result =
      with {:ok, markup} <- render(entry, timeout),
           {:ok, safe} <- sanitize(ctx, markup, timeout) do
        {:ok, %{markup: safe, render_digest: digest(safe)}}
      end

    protect(result, ctx)
  rescue
    _exception -> {:error, Error.new(:render_failed, "Bundle generation failed")}
  end

  @spec artifacts(map(), keyword()) ::
          {:ok, %{markdown: binary(), json: binary(), data: map()}} | {:error, Error.t()}
  def artifacts(%{ids: ids, entry: entry, markup: markup, render_digest: render_digest}, opts)
      when is_map(ids) and is_map(entry) and is_binary(markup) do
    ctx = context(opts)

    result =
      with :ok <- check_digest(markup, render_digest),
           {:ok, source} <- Catalog.relative_source(entry, Keyword.get(opts, :project_root, "")),
           {:ok, enrichment} <- enrich(ids, entry, markup, render_digest, opts),
           {:ok, redacted} <- redact(ctx, parts(ids, entry, source, enrichment), timeout(opts)) do
        assemble(ctx, redacted, markup, render_digest, enrichment)
      end

    protect(result, ctx)
  rescue
    _exception -> {:error, Error.new(:render_failed, "Bundle generation failed")}
  end

  def artifacts(_input, _opts),
    do: {:error, Error.new(:render_failed, "Rendered markup is invalid")}

  @spec digest(binary()) :: binary()
  def digest(markup), do: :crypto.hash(:sha256, markup) |> Base.encode16(case: :lower)

  defp context(opts), do: Keyword.get_lazy(opts, :redact, &Redact.new/0)

  defp timeout(opts), do: Keyword.get(opts, :timeout, @default_timeout)

  defp protect({:error, %Error{} = error}, ctx), do: {:error, Redact.error(ctx, error)}
  defp protect(result, _ctx), do: result

  defp render(entry, timeout) do
    case Bounded.run(fn -> Render.render(entry, %{}, :bundle) end, timeout) do
      {:ok, {:ok, iodata}} -> {:ok, IO.iodata_to_binary(iodata)}
      {:ok, {:error, %Error{} = error}} -> {:error, error}
      {:error, :timeout} -> {:error, Error.new(:render_timeout, "Scenario rendering timed out")}
      _failure -> {:error, Error.new(:render_failed, "Scenario rendering failed")}
    end
  end

  defp sanitize(ctx, markup, timeout) do
    Redact.guarded(
      ctx,
      fn ->
        Markup.sanitize(markup, policy: Markup.generic_policy(), transform: Redact.transform(ctx))
      end,
      timeout
    )
  end

  defp check_digest(markup, render_digest) do
    if digest(markup) == render_digest,
      do: :ok,
      else: {:error, Error.new(:render_failed, "Rendered markup digest is invalid")}
  end

  defp enrich(ids, entry, markup, render_digest, opts) do
    case Keyword.get(opts, :enrich) do
      nil ->
        {:ok, %{markdown: %{}}}

      enrich when is_function(enrich, 1) ->
        input = %{
          ids: ids,
          entry: entry,
          markup: markup,
          render_digest: render_digest,
          project_root: Keyword.get(opts, :project_root, "")
        }

        input |> call_enrich(enrich) |> validate_enrichment()
    end
  end

  defp call_enrich(input, enrich) do
    enrich.(input)
  rescue
    _exception -> {:error, enrichment_error()}
  catch
    _kind, _reason -> {:error, enrichment_error()}
  end

  defp validate_enrichment({:ok, enrichment})
       when is_map(enrichment) and not is_struct(enrichment) do
    with true <- Map.keys(enrichment) -- @enrichment_keys == [],
         true <- Enum.all?(enrichment, &valid_enrichment?/1),
         {:ok, markdown} <- markdown_overrides(Map.get(enrichment, :markdown, %{})) do
      {:ok, Map.put(enrichment, :markdown, markdown)}
    else
      _ -> {:error, enrichment_error()}
    end
  end

  defp validate_enrichment({:error, %Error{}} = error), do: error
  defp validate_enrichment(_other), do: {:error, enrichment_error()}

  defp valid_enrichment?({:task, task}), do: is_binary(task)
  defp valid_enrichment?({:situation, situation}), do: string_keyed?(situation)

  defp valid_enrichment?({:citations, rows}),
    do: is_list(rows) and Enum.all?(rows, &string_keyed?/1)

  defp valid_enrichment?({:checks, checks}), do: string_keyed?(checks) and honest_browser?(checks)
  defp valid_enrichment?({:fields, fields}), do: string_keyed?(fields) and free_keys?(fields)
  defp valid_enrichment?({:markdown, markdown}), do: is_map(markdown)

  defp string_keyed?(map),
    do: is_map(map) and not is_struct(map) and Enum.all?(Map.keys(map), &is_binary/1)

  defp honest_browser?(checks), do: Map.get(checks, "browser", "not-run") == "not-run"

  defp free_keys?(fields), do: Enum.all?(Map.keys(fields), &(&1 not in @frozen))

  defp markdown_overrides(markdown) do
    with true <- Map.keys(markdown) -- @markdown_keys == [] do
      {:ok, Map.new(markdown, fn {key, value} -> {key, IO.iodata_to_binary(value)} end)}
    end
  rescue
    _exception -> :error
  end

  defp enrichment_error,
    do: Error.new(:invalid_scenario, "Bundle enrichment is invalid", %{stage: :enrich})

  defp default_checks do
    %{
      "uncaptured_evidence" => "not-run",
      "stale_evidence" => "not-run",
      "browser" => "not-run",
      "reproducibility" => "not-run"
    }
  end

  defp parts(ids, entry, source, enrichment) do
    situation =
      Map.get(enrichment, :situation, %{
        "text" => entry.description,
        "authored" => true,
        "supporting_citations" => []
      })

    citations =
      Map.get_lazy(enrichment, :citations, fn ->
        Enum.map(entry.citations, &%{"kind" => to_string(&1.kind), "id" => &1.id})
      end)

    overrides =
      for {key, value} <- enrichment.markdown, do: {{:override, key}, override_kind(key), value}

    [
      {:ids, :text, ids},
      {:scenario_source, :text, %{"file" => source.file, "line" => source.line}},
      {:task, :text, Map.get(enrichment, :task, @default_task)},
      {:situation, :text, situation},
      {:contract, :contract, Contract.derive(entry)},
      {:citations, :citation, citations},
      {:checks, :text, Map.merge(default_checks(), Map.get(enrichment, :checks, %{}))},
      {:fields, :text, Map.get(enrichment, :fields, %{})},
      {:title, :text, entry.title}
      | overrides
    ]
  end

  defp override_kind(:evidence), do: :citation
  defp override_kind(_key), do: :text

  defp redact(ctx, parts, timeout) do
    Redact.guarded(ctx, fn -> redact_parts(ctx, parts) end, timeout)
  end

  defp redact_parts(ctx, parts) do
    Enum.reduce_while(parts, {:ok, %{}}, fn {name, kind, value}, {:ok, acc} ->
      case Redact.data(ctx, value, kind, [name]) do
        {:ok, redacted} -> {:cont, {:ok, Map.put(acc, name, redacted)}}
        {:error, _error} = error -> {:halt, error}
      end
    end)
  end

  defp assemble(ctx, redacted, markup, render_digest, enrichment) do
    situation = redacted.situation

    view = %{
      title: redacted.title,
      task: redacted.task,
      text: Map.get(situation, "text", ""),
      supporting_citations: Map.get(situation, "supporting_citations", []),
      contract: redacted.contract,
      markup: markup,
      citations: redacted.citations,
      overrides: overrides(redacted, enrichment)
    }

    markdown = Markdown.render(view)

    data =
      redacted.fields
      |> Map.merge(%{
        "schema" => @schema,
        "ids" => redacted.ids,
        "scenario_source" => redacted.scenario_source,
        "task" => redacted.task,
        "situation" => situation,
        "contract" => redacted.contract,
        "markup" => markup,
        "render_digest" => render_digest,
        "citations" => redacted.citations,
        "files" => %{"markdown" => "BUNDLE.md", "json" => "bundle.json"},
        "checks" => redacted.checks,
        "est_tokens" => div(byte_size(markdown) + 3, 4),
        "capture" => "no-browser"
      })

    # credo:disable-for-next-line Credo.Check.Design.AliasUsage
    json = Fablebook.Bundle.JSON.encode(data)

    with :ok <- verify(ctx, "BUNDLE.md", markdown),
         :ok <- verify(ctx, "bundle.json", json) do
      {:ok, %{markdown: markdown, json: json, data: data}}
    end
  end

  defp overrides(redacted, enrichment) do
    for {key, _value} <- enrichment.markdown, into: %{}, do: {key, redacted[{:override, key}]}
  end

  defp verify(ctx, name, bytes) do
    case Redact.verify_artifact(ctx, name, bytes) do
      :ok ->
        :ok

      {:error, rule} ->
        {:error,
         Error.new(:invalid_scenario, "Bundle contains unredacted private data", %{
           stage: :verify,
           rule: rule
         })}
    end
  end
end
