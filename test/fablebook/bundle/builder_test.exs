defmodule Fablebook.Bundle.BuilderTest do
  use ExUnit.Case, async: false
  use ExUnitProperties

  @moduletag :tmp_dir

  alias Fablebook.Bundle.{Builder, Publish, Redact}
  alias Fablebook.BundleFixtures.{Echo, ExplodeStory, HangStory, RootBook, SecretsBook}
  alias Fablebook.Catalog
  alias Fablebook.Error
  alias Fablebook.Test.SecretSamples

  @ids %{"book" => "bundle_fixture", "story" => "journeys/badge", "scenario" => "ready"}
  @leak_settle_attempts 3_000
  @echo_ids %{"book" => "bundle_fixture_secrets", "story" => "card", "scenario" => "echo"}

  setup do
    on_exit(fn ->
      Enum.each([:bundle_echo_text, :bundle_echo_title, :bundle_leak], fn key ->
        Application.delete_env(:fablebook, key)
      end)

      System.delete_env(Echo.env_name())
    end)
  end

  defp entry(book \\ RootBook, ids \\ @ids) do
    {:ok, catalog} = Catalog.load(book, "bundle")
    {:ok, entry} = Catalog.resolve(catalog, ids["book"], ids["story"], ids["scenario"])
    entry
  end

  defp context(extra \\ []) do
    [env: %{}, cwd: "/work/bundle", build_path: "/work/bundle/_build"]
    |> Keyword.merge(extra)
    |> Redact.new()
  end

  defp secret_context(extra \\ []) do
    context(
      Keyword.merge(
        [
          env: SecretSamples.env(),
          cwd: SecretSamples.cwd(),
          build_path: SecretSamples.build_path()
        ],
        extra
      )
    )
  end

  defp options(extra),
    do: Keyword.merge([redact: context(), project_root: File.cwd!()], extra)

  defp build(entry, ids, extra),
    do: Builder.build(%{ids: ids, entry: entry}, options(extra))

  defp build!(entry \\ entry(), ids \\ @ids, extra \\ []) do
    assert {:ok, built} = build(entry, ids, extra)
    built
  end

  defp publish!(built, tmp_dir, ctx \\ context()) do
    cwd = File.cwd!()
    out = Path.join(tmp_dir, "out-#{System.unique_integer([:positive])}")
    assert {:ok, destination} = Publish.resolve(out, %{root: tmp_dir, cwd: cwd})

    options = %{
      root: tmp_dir,
      cwd: cwd,
      verify: fn name, bytes -> Redact.verify_artifact(ctx, name, bytes) end
    }

    assert :ok = Publish.write(destination, built, options)

    {File.read!(Path.join(destination, "BUNDLE.md")),
     File.read!(Path.join(destination, "bundle.json"))}
  end

  defp leak_context(file, secret) do
    case :binary.match(file, secret) do
      {at, length} ->
        binary_part(file, max(at - 60, 0), min(length + 120, byte_size(file) - max(at - 60, 0)))

      :nomatch ->
        nil
    end
  end

  defp sample(rule),
    do: rule |> SecretSamples.sample() |> StreamData.resize(20) |> Enum.take(1) |> hd()

  defp hostile_entry(story, function) do
    meta = story.__fablebook_story__()
    scenario = Enum.find(meta.scenarios, &(&1.function == function))

    %{
      id: Atom.to_string(function),
      function: function,
      arity: 0,
      module: story,
      subject: meta.subject,
      tier: :primitive,
      story_id: "hostile",
      title: "Hostile",
      description: scenario.metadata.desc,
      group: nil,
      state: nil,
      tags: nil,
      citations: [],
      source: scenario.source
    }
  end

  describe "tracer" do
    test "one Scenario goes from catalog entry to published files", %{tmp_dir: tmp_dir} do
      {markdown, json} = publish!(build!(), tmp_dir)
      json = :json.decode(json)

      assert json["schema"] == "fablebook.bundle/1"
      assert json["capture"] == "no-browser"
      assert json["checks"]["browser"] == "not-run"
      assert json["ids"] == @ids
      assert json["files"] == %{"markdown" => "BUNDLE.md", "json" => "bundle.json"}
      assert json["scenario_source"]["file"] == "test/support/fablebook/bundle_fixtures.ex"
      assert is_integer(json["scenario_source"]["line"])

      assert json["citations"] == [
               %{"kind" => "persona", "id" => "reviewer-v1"},
               %{"kind" => "job", "id" => "JOB-01"}
             ]

      assert %{"status" => "present", "declaration" => declaration} = json["contract"]
      assert declaration["component"] == "Fablebook.BundleFixtures.Badge.badge/1"

      assert [%{"name" => "label", "required" => true, "doc" => "Visible badge text."}] =
               Enum.map(declaration["attrs"], &Map.take(&1, ["name", "required", "doc"]))

      assert [%{"name" => "inner_block"}] = declaration["slots"]

      assert json["markup"] =~ ~s(<span class="badge" data-kind="status">Ready</span>)
      assert json["render_digest"] == Builder.digest(json["markup"])
      assert json["est_tokens"] == div(byte_size(markdown) + 3, 4)

      assert String.starts_with?(markdown, "# Fablebook Scenario Bundle\n")
      assert markdown =~ "- Capture: no-browser"
      assert markdown =~ "| persona | `reviewer-v1` |"
    end

    test "generic defaults are exact when no enrichment is given" do
      entry = entry()
      %{data: data} = build!(entry)

      assert data["task"] == "Review the rendered Scenario against its Contract."

      assert data["situation"] == %{
               "text" => entry.description,
               "authored" => true,
               "supporting_citations" => []
             }

      assert data["checks"] == %{
               "uncaptured_evidence" => "not-run",
               "stale_evidence" => "not-run",
               "browser" => "not-run",
               "reproducibility" => "not-run"
             }

      assert Enum.sort(Map.keys(data)) ==
               Enum.sort(~w(schema ids scenario_source task situation contract markup
                          render_digest citations files checks est_tokens capture))
    end

    test "a Scenario without citations says so" do
      ids = %{@ids | "scenario" => "quiet"}
      built = build!(entry(RootBook, ids), ids)

      assert built.data["citations"] == []
      assert built.markdown =~ "No citations declared."
      refute built.markdown =~ "Authored framing"
    end

    test "two builds are byte-identical" do
      first = build!()
      second = build!()

      assert first.markdown == second.markdown
      assert first.json == second.json
    end

    test "the render digest is taken over the final markup, never the content digest" do
      %{data: data} = build!()

      assert data["render_digest"] == Builder.digest(data["markup"])
      refute Map.has_key?(data, "content_digest")
    end
  end

  describe "enrichment" do
    test "supplies task, situation, citations, checks, provider fields and Markdown pieces" do
      enrich = fn input ->
        assert Enum.sort(Map.keys(input)) ==
                 [:entry, :ids, :markup, :project_root, :render_digest]

        assert input.render_digest == Builder.digest(input.markup)

        {:ok,
         %{
           task: "Trace the facts.",
           situation: %{
             "text" => "Framed.",
             "authored" => true,
             "supporting_citations" => ["/a"]
           },
           citations: [%{"claim" => "A claim", "pointer" => "/a"}],
           checks: %{"source_verification" => "pass"},
           fields: %{"source_sha" => "abc"},
           markdown: %{
             task: "Trace the facts.",
             situation_note: "Authored note.",
             evidence: "## Evidence\n\nrows\n\n",
             checks: "- Verified: pass\n"
           }
         }}
      end

      %{data: data, markdown: markdown} = build!(entry(), @ids, enrich: enrich)

      assert data["task"] == "Trace the facts."
      assert data["situation"]["supporting_citations"] == ["/a"]
      assert data["citations"] == [%{"claim" => "A claim", "pointer" => "/a"}]
      assert data["source_sha"] == "abc"
      assert data["checks"]["source_verification"] == "pass"
      assert data["checks"]["browser"] == "not-run"
      assert data["capture"] == "no-browser"

      assert markdown =~
               "## Task\n\nTrace the facts.\n\n## Situation"

      assert markdown =~ "Authored note.\n\n## Contract"
      assert markdown =~ "## Evidence\n\nrows\n\n## Checks\n\n- Verified: pass\n"
      refute markdown =~ "no-browser"
    end

    test "an invalid enrichment is rejected before any redaction (mutant: accept unknown keys)" do
      rejected = [
        unknown_key: %{extra: 1},
        frozen_collision: %{fields: %{"schema" => "x"}},
        capture_collision: %{fields: %{"capture" => "browser"}},
        atom_keyed_citation: %{citations: [%{claim: "x"}]},
        browser_claim: %{checks: %{"browser" => "pass"}},
        non_map: nil,
        bad_markdown_key: %{markdown: %{footer: "x"}}
      ]

      for {name, enrichment} <- rejected do
        assert {:error, %Error{type: :invalid_scenario, details: %{stage: :enrich}}} =
                 build(entry(), @ids, enrich: fn _input -> {:ok, enrichment} end),
               "#{name} must be rejected"
      end
    end

    test "a raising enrichment is a typed error" do
      assert {:error, %Error{type: :invalid_scenario, details: %{stage: :enrich}}} =
               build(entry(), @ids, enrich: fn _input -> raise "boom" end)
    end

    test "a host rejection passes through typed and redacted" do
      secret = "pass" <> "word=" <> "qzhostrejectvalue"
      error = Error.new(:evidence_missing, "Pins missing: #{secret}", %{detail: secret})

      assert {:error, %Error{type: :evidence_missing} = returned} =
               build(entry(), @ids, enrich: fn _input -> {:error, error} end)

      refute inspect(returned) =~ "qzhostrejectvalue"
    end

    test "the markup and digest are redacted once and never walked again (mutant: walk markup)" do
      ctx = context(hook: {Fablebook.BundleFixtures.Tilde, :redact})
      %{data: data} = build!(entry(), @ids, redact: ctx)

      assert data["markup"] == ~s(<span class="badge~" data-kind="status~">Ready~</span>)
      assert data["render_digest"] == Builder.digest(data["markup"])
    end
  end

  describe "Layer A hook" do
    test "built-ins run before the hook (mutant: hook first)" do
      ids = %{"book" => "bundle_fixture_secrets", "story" => "card", "scenario" => "echo"}
      secret = "AK" <> "IA" <> "QZORDERPROBEVALU"
      entry = %{entry(SecretsBook, ids) | description: "Note #{secret} end"}
      ctx = context(hook: {Fablebook.BundleFixtures.MarkerProbe, :redact})

      %{data: data} = build!(entry, ids, redact: ctx)

      assert data["situation"]["text"] == "Note REVEALED end"
    end

    test "the hook output reaches the bundle" do
      hooked = %{"book" => "bundle_fixture_hooked", "story" => "badge", "scenario" => "marked"}
      ctx = context(hook: {Fablebook.BundleFixtures.Redaction, :redact})

      %{data: data} =
        build!(entry(Fablebook.BundleFixtures.HookedBook, hooked), hooked, redact: ctx)

      assert data["situation"]["text"] ==
               "The marker word #{Redact.custom_marker()} appears in this description."
    end

    test "a failing hook is a typed error and nothing is returned (mutant: swallow hook failures)" do
      failing = %{
        "book" => "bundle_fixture_failing_hook",
        "story" => "badge",
        "scenario" => "failing"
      }

      ctx = context(hook: {Fablebook.BundleFixtures.Redaction, :explode})

      assert {:error, %Error{type: :invalid_scenario, details: %{stage: :redact_hook}}} =
               build(entry(Fablebook.BundleFixtures.FailingHookBook, failing), failing,
                 redact: ctx
               )
    end
  end

  describe "Layer B" do
    for rule <- SecretSamples.rules() do
      test "an encoded #{rule} secret emitted by the hook is refused (mutant: drop Layer B)" do
        {text, _secret} = sample(unquote(rule))

        Application.put_env(
          :fablebook,
          :bundle_leak,
          " " <> SecretSamples.numeric_reference(text)
        )

        ctx = secret_context(hook: {Fablebook.BundleFixtures.LeakyHook, :redact})

        assert {:error, %Error{type: :invalid_scenario, details: %{stage: :verify}}} =
                 build(entry(), @ids, redact: ctx)
      end

      test "a raw #{rule} secret emitted by the hook is redacted again (mutant: trust hook output)",
           %{tmp_dir: tmp_dir} do
        {text, secret} = sample(unquote(rule))
        Application.put_env(:fablebook, :bundle_leak, " " <> text)
        ctx = secret_context(hook: {Fablebook.BundleFixtures.LeakyHook, :redact})

        {markdown, json} = publish!(build!(entry(), @ids, redact: ctx), tmp_dir, ctx)

        refute markdown =~ secret
        refute json =~ secret
      end
    end
  end

  describe "bounded render" do
    test "a subject that never returns is a typed timeout without leaking processes" do
      assert_no_leak(fn ->
        assert {:error, %Error{type: :render_timeout}} =
                 build(hostile_entry(HangStory, :hang), @ids, timeout: 200)
      end)
    end

    test "a subject that raises is a typed failure without leaking processes" do
      assert_no_leak(fn ->
        assert {:error, %Error{type: :render_failed}} =
                 build(hostile_entry(ExplodeStory, :explode), @ids, [])
      end)
    end

    defp assert_no_leak(fun) do
      processes = Process.list()
      names = Process.registered()

      fun.()
      wait_until_clean(processes, names, @leak_settle_attempts)

      assert Process.list() -- processes == []
      assert Process.registered() -- names == []
    end

    defp wait_until_clean(_processes, _names, 0), do: :ok

    defp wait_until_clean(processes, names, attempts) do
      if Process.list() -- processes != [] or Process.registered() -- names != [] do
        Process.sleep(10)
        wait_until_clean(processes, names, attempts - 1)
      end
    end
  end

  describe "determinism" do
    property "key order of enrichment input never changes the bytes" do
      key = map(string(:alphanumeric, min_length: 1, max_length: 8), &("x_" <> &1))

      check all(
              pairs <-
                uniq_list_of({key, SecretSamples.safe_text()},
                  uniq_fun: &elem(&1, 0),
                  max_length: 40
                ),
              max_runs: 25
            ) do
        enrich = fn pairs ->
          fn _input -> {:ok, %{fields: Map.new(pairs), checks: Map.new(pairs)}} end
        end

        shuffled = Enum.sort_by(pairs, &:erlang.phash2/1)

        first = build!(entry(), @ids, enrich: enrich.(pairs))
        second = build!(entry(), @ids, enrich: enrich.(Enum.reverse(pairs)))
        third = build!(entry(), @ids, enrich: enrich.(shuffled))

        assert first.json == second.json
        assert first.json == third.json
        assert first.markdown == second.markdown
      end
    end
  end

  describe "SEC-04 end to end" do
    property "no secret survives any content carrier in either written file", %{tmp_dir: tmp_dir} do
      carrier = fixed_list(Enum.map(SecretSamples.rules(), &SecretSamples.embedded/1))

      path_carrier =
        [:env, :secret, :token]
        |> Enum.map(&SecretSamples.embedded/1)
        |> fixed_list()

      check all(
              carriers <- fixed_list(List.duplicate(carrier, 4) ++ [path_carrier]),
              max_runs: 100
            ) do
        [description, text, attr, citation, fragment] =
          Enum.map(carriers, fn embedded -> Enum.map_join(embedded, " ", &elem(&1, 0)) end)

        secrets = for embedded <- carriers, {_text, secret} <- embedded, do: secret
        ctx = secret_context()

        Application.put_env(:fablebook, :bundle_echo_text, text)
        Application.put_env(:fablebook, :bundle_echo_title, attr)

        entry =
          SecretsBook
          |> entry(@echo_ids)
          |> Map.merge(%{
            description: description,
            citations: [%{kind: :persona, id: citation}],
            source: %{file: Path.join([tmp_dir, "lib", fragment]), line: 7}
          })

        built =
          build!(entry, @echo_ids, redact: ctx, project_root: tmp_dir)

        {markdown, json} = publish!(built, tmp_dir, ctx)

        for {name, file} <- [{"BUNDLE.md", markdown}, {"bundle.json", json}], secret <- secrets do
          refute String.contains?(file, secret),
                 "#{name} leaked #{inspect(secret)} near #{inspect(leak_context(file, secret))}"

          refute String.contains?(file, SecretSamples.numeric_reference(secret)),
                 "#{name} leaked an encoded #{inspect(secret)}"
        end

        assert Redact.detect(ctx, markdown) == []
        assert Redact.verify_artifact(ctx, "bundle.json", json) == :ok
      end
    end

    property "an enrichment error detail never leaks (mutant: skip error redaction)" do
      check all(embedded <- SecretSamples.embedded_any(), max_runs: 100) do
        {text, secret} = embedded
        ctx = secret_context()

        error =
          Error.new(:evidence_missing, "Failed: #{text}", %{"nested" => [text], detail: text})

        assert {:error, %Error{} = returned} =
                 build(entry(), @ids, redact: ctx, enrich: fn _input -> {:error, error} end)

        refute String.contains?(inspect(returned), secret)
        refute String.contains?(returned.message, secret)
      end
    end

    test "Contract text from compile-time docs never carries a secret", %{tmp_dir: tmp_dir} do
      ctx = secret_context()
      built = build!(entry(SecretsBook, @echo_ids), @echo_ids, redact: ctx)
      {markdown, json} = publish!(built, tmp_dir, ctx)

      assert length(Echo.samples()) == length(SecretSamples.rules())

      for {_rule, _text, secret} <- Echo.samples(), file <- [markdown, json] do
        refute String.contains?(file, secret)
      end
    end

    test "a secret environment value rendered into a text node and an attribute is redacted",
         %{tmp_dir: tmp_dir} do
      value = "tq9" <> "mw2xk7vh4p"
      System.put_env(Echo.env_name(), value)
      ctx = secret_context(env: %{Echo.env_name() => value})

      built = build!(entry(SecretsBook, @echo_ids), @echo_ids, redact: ctx)
      {markdown, json} = publish!(built, tmp_dir, ctx)

      refute markdown =~ value
      refute json =~ value
      assert built.data["markup"] =~ "[redacted:env]"
    end
  end
end
