defmodule OperatorHost.BundleGeneratedCases do
  use ExUnit.Case, async: false, register: false
  require Fablebook.Testing

  Fablebook.Testing.generate_tests(OperatorHost.Book)
end

defmodule OperatorHost.RatchetCases do
  use ExUnit.Case, async: false
  require Fablebook.Testing

  @moduletag :ratchet

  Fablebook.Testing.generate_tests(OperatorHost.Book,
    authoritative_records: %{
      persona: %{
        "persona-dispatcher" => %{id: "persona-dispatcher"},
        "persona-driver" => %{id: "persona-driver"}
      },
      job: %{
        "job-dispatcher" => %{id: "job-dispatcher"},
        "job-driver" => %{id: "job-driver"}
      }
    }
  )
end

defmodule OperatorHost.BundleTest do
  use ExUnit.Case, async: false
  import Phoenix.ConnTest

  alias Fablebook.{Catalog, Testing}

  @endpoint OperatorHost.Endpoint
  @selector "operator/dispatcher_recovery/failed_shipment"
  @canvas_path "/admin/dev/fablebook/canvas/operator/dispatcher_recovery/failed_shipment"
  @repo_root Path.expand("../../..", __DIR__)
  @approved_root Path.expand("../../../_build/operator_host/bundles", __DIR__)
  @bundle_golden Path.expand("fixtures/bundles/failed_shipment.md", __DIR__)
  @manifest_directory Path.expand("fixtures/manifest", __DIR__)
  @source_manifest Path.expand(
                     "../../../.planning/milestones/v0.7-phases/08-first-inspectable-book-and-local-host-path/08-LOGISTIFY-SOURCE.json",
                     __DIR__
                   )
  @source_lock Path.expand("../../../brand_sources.lock.json", __DIR__)
  @record_file Path.expand(
                 "../../../.cache/brand_sources/logistify-brand/records/logistify/logistify-records.json",
                 __DIR__
               )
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
  @screen_stories ~w(dispatch_board dispatcher_recovery driver_app scenario_controls scenario_empty_controls)
  @ratchet_records %{
    persona: %{
      "persona-dispatcher" => %{id: "persona-dispatcher"},
      "persona-driver" => %{id: "persona-driver"}
    },
    job: %{
      "job-dispatcher" => %{id: "job-dispatcher"},
      "job-driver" => %{id: "job-driver"}
    }
  }

  test "the ratchet cases cover every operator Scenario and Screen and scan for real words" do
    {scenarios, screens} =
      Enum.split_with(OperatorHost.RatchetCases.__ex_unit__().tests, & &1.tags[:scenario_id])

    assert screens |> Enum.map(& &1.tags.story_id) |> Enum.sort() == @screen_stories
    assert length(scenarios) == 24

    {:ok, catalog} = Catalog.build(OperatorHost.Book)
    assert "consignee" in Enum.map(Fablebook.Rules.avoided_words(catalog.canon), & &1.word)

    for %{tags: tags} <- scenarios do
      selection = {OperatorHost.Book, tags.story_id, tags.scenario_id}
      result = Testing.check_scenario(selection, %{authoritative_records: @ratchet_records})

      assert [%{status: :pass}] = Enum.filter(result.findings, &(&1.rule_id == "avoided_word")),
             "#{tags.story_id}/#{tags.scenario_id} was not scanned for avoided words"
    end
  end

  @tag :bundle_contract
  test "the bundle Contract matches the required Phoenix component declaration" do
    output = output_dir()
    invoke_bundle(output)

    markdown = output |> Path.join("BUNDLE.md") |> File.read!()
    bundle = output |> Path.join("bundle.json") |> File.read!() |> :json.decode()

    expected_contract = %{
      "status" => "present",
      "declaration" => %{
        "component" => "Fablebook.Render.operator_content/1",
        "doc" => "Renders the shared operator Scenario presentation fragment.",
        "attrs" => [
          %{
            "name" => "scenario",
            "type" => "map",
            "required" => true,
            "doc" => "Compiled operator Scenario data used by the shared presentational fragment."
          }
        ],
        "slots" => []
      }
    }

    assert bundle["contract"] == expected_contract
    assert apply(Fablebook.Render, :operator_contract, []) == expected_contract

    component_metadata =
      apply(Fablebook.Render, :__components__, []) |> Map.fetch!(:operator_content)

    [component] = Map.fetch!(component_metadata, :attrs)

    assert {component.name, component.type, component.required, component.doc} ==
             {:scenario, :map, true,
              "Compiled operator Scenario data used by the shared presentational fragment."}

    assert Map.fetch!(component_metadata, :slots) == []

    assert markdown =~ "**Status: present.**"
    assert markdown =~ "`Fablebook.Render.operator_content/1`"
    assert markdown =~ "`:scenario` (`:map`, required)"

    assert markdown =~
             "Compiled operator Scenario data used by the shared presentational fragment."

    assert markdown =~ "Declared slots: none."
    refute markdown =~ "BND-02 remains pending"
  end

  @tag :bundle_reproducibility
  test "two clean destinations reproduce the reviewed Markdown and JSON bytes" do
    first_output = output_dir()
    second_output = output_dir()
    invoke_bundle(first_output)
    invoke_bundle(second_output)

    first_markdown = first_output |> Path.join("BUNDLE.md") |> File.read!()
    second_markdown = second_output |> Path.join("BUNDLE.md") |> File.read!()
    expected_markdown = File.read!(@bundle_golden)
    first_json = first_output |> Path.join("bundle.json") |> File.read!()
    second_json = second_output |> Path.join("bundle.json") |> File.read!()
    bundle = :json.decode(first_json)

    assert first_markdown == expected_markdown, """
    The bundle Markdown differs from #{Path.relative_to(@bundle_golden, @repo_root)}.

    Actual:
    #{first_markdown}
    Expected:
    #{expected_markdown}
    """

    assert first_markdown == second_markdown
    assert first_json == second_json
    assert bundle["contract"] == Fablebook.Render.operator_contract()
    assert bundle["render_digest"] == digest(bundle["markup"])
    assert bundle["files"] == %{"markdown" => "BUNDLE.md", "json" => "bundle.json"}

    assert bundle["checks"] == %{
             "source_verification" => "pass",
             "uncaptured_evidence" => "not-run",
             "stale_evidence" => "not-run",
             "browser" => "not-run",
             "reproducibility" => "not-run"
           }

    assert bundle["est_tokens"] == div(byte_size(first_markdown) + 3, 4)
    assert bundle["est_tokens"] <= 3_000
    assert String.ends_with?(first_markdown, "\n")
  end

  @tag :bundle_reproducibility
  test "a changed Scenario value changes sanitized markup and render digest" do
    scenario = selected_scenario()
    [first_fact | rest] = scenario.facts

    changed_scenario = %{
      scenario
      | facts: [%{first_fact | value: first_fact.value <> " (changed)"} | rest]
    }

    original_result = render_evidence(scenario)
    changed_result = render_evidence(changed_scenario)

    assert {:ok, original} = original_result
    assert {:ok, changed} = changed_result
    assert original.markup != changed.markup
    assert original.render_digest == digest(original.markup)
    assert changed.render_digest == digest(changed.markup)
    refute original.render_digest == changed.render_digest
  end

  @tag :bundle_boundary
  test "the fixed command writes the inspected bundle and accepts an identical repeat" do
    output = output_dir()
    invoke_bundle(output)

    markdown_path = Path.join(output, "BUNDLE.md")
    json_path = Path.join(output, "bundle.json")
    markdown = File.read!(markdown_path)
    json = File.read!(json_path)
    bundle = :json.decode(json)
    markdown_stat = File.stat!(markdown_path)
    json_stat = File.stat!(json_path)

    assert bundle["schema"] == "fablebook.bundle/1"

    assert bundle["ids"] == %{
             "book" => "operator",
             "story" => "dispatcher_recovery",
             "scenario" => "failed_shipment"
           }

    assert bundle["contract"] == Fablebook.Render.operator_contract()
    assert bundle["contract"]["status"] == "present"
    assert bundle["checks"]["source_verification"] == "pass"
    assert bundle["checks"]["browser"] == "not-run"
    assert bundle["checks"]["uncaptured_evidence"] == "not-run"
    assert bundle["checks"]["stale_evidence"] == "not-run"
    assert bundle["checks"]["reproducibility"] == "not-run"
    assert bundle["markup"] =~ "LGX-0417-DE"
    assert bundle["render_digest"] == digest(bundle["markup"])
    assert Enum.map(bundle["citations"], & &1["pointer"]) == @pointers

    assert Enum.all?(
             bundle["citations"],
             &(&1["path"] == "records/logistify/logistify-records.json")
           )

    assert markdown =~ "**Status: present.**"
    refute markdown =~ "BND-02 remains pending"
    assert markdown =~ "not cleared for real-world use"
    assert markdown =~ "illustrative"
    assert section_positions(markdown) == Enum.sort(section_positions(markdown))

    assert Regex.match?(~r/\| Claim \| Repository path \| JSON Pointer \|/, markdown)

    for pointer <- @pointers do
      assert markdown =~ "`#{pointer}`"
      assert Enum.any?(bundle["citations"], &(&1["pointer"] == pointer))
    end

    refute markdown =~ @record_file
    refute json =~ @record_file
    assert File.stat!(Path.join(output, "BUNDLE.md")).inode == markdown_stat.inode
    assert File.stat!(Path.join(output, "bundle.json")).inode == json_stat.inode

    invoke_bundle(output)

    assert File.read!(markdown_path) == markdown
    assert File.read!(json_path) == json
    assert File.stat!(markdown_path).inode == markdown_stat.inode
    assert File.stat!(json_path).inode == json_stat.inode
  end

  @tag :bundle_boundary
  test "unknown identities are rejected without interning their names or creating output" do
    output = output_dir()
    unknown = "operator/unknown_#{System.unique_integer([:positive, :monotonic])}"
    refute existing_atom?(unknown)

    assert_raise Mix.Error, ~r/Unsupported Scenario selector/, fn ->
      invoke_task([unknown, "--out", output])
    end

    refute existing_atom?(unknown)
    refute File.exists?(output)
  end

  @tag :bundle_boundary
  test "malformed argument lists are rejected before output" do
    for args <- [
          [],
          [@selector],
          [@selector, "--out"],
          [@selector, "--out", ""],
          [@selector, "--out", output_dir(), "--out", output_dir()],
          [@selector, "--other", output_dir()]
        ] do
      assert_raise Mix.Error, fn -> invoke_task(args) end
    end
  end

  @tag :bundle_boundary
  test "absolute, relative, prefix-sibling and re-entering traversal paths are denied" do
    outside = external_dir()
    output = output_dir()
    sibling = Path.join(Path.dirname(@approved_root), "bundles-sibling-#{Path.basename(output)}")
    reentered = Path.join(@approved_root, "../bundles/reentered-#{Path.basename(output)}")
    escaping_relative = Path.relative_to(outside, File.cwd!())

    for denied <- [outside, escaping_relative, sibling, @approved_root, reentered] do
      assert_raise Mix.Error, ~r/Output destination/, fn ->
        invoke_task([@selector, "--out", denied])
      end
    end

    refute File.exists?(outside <> "/BUNDLE.md")
    refute File.exists?(sibling)
    refute File.exists?(reentered)
    assert File.ls!(outside) == []
  end

  @tag :bundle_boundary
  test "existing and dangling output symlinks are refused without changing the target" do
    root = output_dir()
    File.mkdir_p!(root)
    outside = external_dir()
    sentinel = Path.join(outside, "sentinel.txt")
    File.write!(sentinel, "keep-this-byte-for-byte")

    linked_output = Path.join(root, "linked-output")
    assert :ok = File.ln_s(outside, linked_output)

    dangling_parent = Path.join(root, "dangling-parent")
    assert :ok = File.ln_s(Path.join(outside, "missing-target"), dangling_parent)

    for denied <- [
          linked_output,
          Path.join(dangling_parent, "child"),
          Path.join(linked_output, "child")
        ] do
      assert_raise Mix.Error, ~r/Output destination/, fn ->
        invoke_task([@selector, "--out", denied])
      end
    end

    assert File.read!(sentinel) == "keep-this-byte-for-byte"
    assert File.ls!(outside) == ["sentinel.txt"]
  end

  @tag :bundle_boundary
  test "pre-existing artifact symlinks and conflicting directories remain untouched" do
    root = output_dir()
    File.mkdir_p!(root)
    outside = external_dir()
    sentinel = Path.join(outside, "sentinel.json")
    File.write!(sentinel, "outside-sentinel")

    symlink_destination = Path.join(root, "artifact-link")
    File.mkdir_p!(symlink_destination)
    File.write!(Path.join(symlink_destination, "BUNDLE.md"), "existing markdown")
    assert :ok = File.ln_s(sentinel, Path.join(symlink_destination, "bundle.json"))

    assert_raise Mix.Error, ~r/Output destination/, fn ->
      invoke_task([@selector, "--out", symlink_destination])
    end

    conflict = Path.join(root, "conflict")
    File.mkdir_p!(conflict)
    File.write!(Path.join(conflict, "BUNDLE.md"), "do not replace")
    File.write!(Path.join(conflict, "bundle.json"), "also preserve")

    assert_raise Mix.Error, ~r/Output destination/, fn ->
      invoke_task([@selector, "--out", conflict])
    end

    assert File.read!(sentinel) == "outside-sentinel"
    assert File.read!(Path.join(symlink_destination, "BUNDLE.md")) == "existing markdown"
    assert File.read!(Path.join(conflict, "BUNDLE.md")) == "do not replace"
    assert File.read!(Path.join(conflict, "bundle.json")) == "also preserve"
  end

  @tag :bundle_boundary
  test "synthetic bad source evidence fails before artifact construction and leaves the cache unchanged" do
    before = File.read!(@record_file)
    manifest = source_manifest()
    lock = source_lock()
    scenario = selected_scenario()
    entry = selected_entry()
    {:ok, markup} = Fablebook.Render.render(scenario, %{}, :bundle)

    bad_manifest =
      update_in(manifest["sources"], fn sources ->
        Enum.map(sources, fn source ->
          if source["path"] == "records/logistify/logistify-records.json" do
            Map.update!(source, "excerpts", fn excerpts ->
              Enum.map(excerpts, fn excerpt ->
                if excerpt["citation"] == "pointer: /cases/9" do
                  Map.put(excerpt, "base64", "not-base64")
                else
                  excerpt
                end
              end)
            end)
          else
            source
          end
        end)
      end)

    assert {:error, %Fablebook.Error{type: :broken_citation}} =
             OperatorHost.Bundle.build_artifacts(
               scenario,
               entry,
               bad_manifest,
               lock,
               IO.iodata_to_binary(markup)
             )

    assert File.read!(@record_file) == before
  end

  @tag :bundle_boundary
  test "duplicate source pointers fail before artifact construction and leave the cache unchanged" do
    before = File.read!(@record_file)
    manifest = source_manifest()
    lock = source_lock()
    scenario = selected_scenario()
    entry = selected_entry()
    {:ok, markup} = Fablebook.Render.render(scenario, %{}, :bundle)

    duplicate_manifest =
      update_in(manifest["sources"], fn sources ->
        Enum.map(sources, fn source ->
          if source["path"] == "records/logistify/logistify-records.json" do
            Map.update!(source, "excerpts", fn excerpts ->
              duplicate = Enum.find(excerpts, &(&1["citation"] == "pointer: /cases/9"))
              excerpts ++ [duplicate]
            end)
          else
            source
          end
        end)
      end)

    assert {:error, %Fablebook.Error{type: :broken_citation}} =
             OperatorHost.Bundle.build_artifacts(
               scenario,
               entry,
               duplicate_manifest,
               lock,
               IO.iodata_to_binary(markup)
             )

    assert File.read!(@record_file) == before
  end

  test "ignored host context is omitted and runtime attributes are stripped from the artifact" do
    scenario =
      selected_scenario()
      |> Map.put(:host_context, %{
        path: "/Users/private/path-canary",
        environment: "HOST_ENV_CANARY",
        api_key: "API_KEY_CANARY",
        session: "SESSION_CANARY",
        csrf_token: "CSRF_CANARY"
      })

    {:ok, raw_markup} = Fablebook.Render.render(scenario, %{}, :bundle)
    rendered = IO.iodata_to_binary(raw_markup)

    markup_with_runtime_attributes =
      String.replace_prefix(
        rendered,
        "<div class=\"operator-preview\"",
        "<div id=\"/Users/private/path-canary\" data-phx-session=\"SESSION_CANARY\" data-phx-csrf-token=\"CSRF_CANARY\" class=\"operator-preview\""
      )

    assert {:ok, artifacts} =
             OperatorHost.Bundle.build_artifacts(
               scenario,
               selected_entry(),
               source_manifest(),
               source_lock(),
               markup_with_runtime_attributes
             )

    for canary <- [
          "/Users/private/path-canary",
          "HOST_ENV_CANARY",
          "API_KEY_CANARY",
          "SESSION_CANARY",
          "CSRF_CANARY"
        ] do
      refute artifacts.markdown =~ canary
      refute artifacts.json =~ canary
    end

    refute artifacts.data["markup"] =~ "data-phx-session"
    refute artifacts.data["markup"] =~ "data-phx-csrf-token"
    refute artifacts.data["markup"] =~ "id=\""
  end

  test "recognized unsafe authored text is refused without producing an artifact pair" do
    output = output_dir()
    scenario = selected_scenario()
    entry = %{selected_entry() | description: "API_KEY=known-sensitive-canary"}
    {:ok, markup} = Fablebook.Render.render(scenario, %{}, :bundle)

    assert {:error, %Fablebook.Error{type: :invalid_scenario}} =
             OperatorHost.Bundle.build_artifacts(
               scenario,
               entry,
               source_manifest(),
               source_lock(),
               IO.iodata_to_binary(markup)
             )

    refute File.exists?(Path.join(output, "BUNDLE.md"))
    refute File.exists?(Path.join(output, "bundle.json"))
  end

  test "the actual Canvas fragment matches the generated presentation" do
    output = output_dir()
    invoke_bundle(output)
    bundle = Path.join(output, "bundle.json") |> File.read!() |> :json.decode()
    body = get(build_conn(), @canvas_path) |> html_response(200)
    canvas_markup = canvas_fragment(body)
    {:ok, catalog} = Catalog.build(OperatorHost.Book)

    {:ok, entry} =
      Catalog.resolve(catalog, "operator", "dispatcher_recovery", "failed_shipment")

    scenario = apply(entry.module, entry.function, [])
    {:ok, detached_markup} = Fablebook.Render.render(scenario, %{}, :bundle)

    {:ok, normalized_detached} =
      OperatorHost.Bundle.sanitize_markup(IO.iodata_to_binary(detached_markup))

    assert {:ok, normalized_canvas} = OperatorHost.Bundle.sanitize_markup(canvas_markup)
    assert normalized_canvas == bundle["markup"]
    assert normalized_detached == bundle["markup"]

    refute canvas_markup =~ "fictional demo name"

    refute body =~ "JSON Pointer"
    refute body =~ "source_sha"
  end

  test "generated case, Manifest and fixed Bundle share failed-shipment identity and provenance" do
    output = output_dir()
    invoke_bundle(output)

    generated = generated_failed_shipment_test()
    tags = generated.tags
    bundle = Path.join(output, "bundle.json") |> File.read!() |> :json.decode()

    manifest =
      @manifest_directory
      |> Path.join("index.json")
      |> File.read!()
      |> :json.decode()

    [manifest_row] =
      Enum.filter(manifest["scenarios"], &(&1["scenario_id"] == "failed_shipment"))

    assert {tags.book_id, tags.story_id, tags.scenario_id} ==
             {"operator", "dispatcher_recovery", "failed_shipment"}

    assert manifest_row["book_id"] == tags.book_id
    assert manifest_row["story_id"] == tags.story_id
    assert manifest_row["source"]["file"] == Path.join("hosts/operator", tags.source_file)
    assert manifest_row["source"]["line"] == tags.source_line
    assert bundle["ids"]["scenario"] == tags.scenario_id
    assert bundle["scenario_source"] == manifest_row["source"]

    assert :ok ==
             Testing.assert_manifest_current(OperatorHost.Book,
               root: @repo_root,
               output_dir: @manifest_directory
             )
  end

  test "the generated failed-shipment case reports missing authoritative records as a gap" do
    generated = generated_failed_shipment_test()

    assert_raise ExUnit.AssertionError, fn ->
      apply(OperatorHost.BundleGeneratedCases, generated.name, [%{}])
    end
  end

  defp invoke_bundle(output), do: invoke_task([@selector, "--out", output])

  defp invoke_task(args), do: Mix.Task.rerun("fablebook.bundle", args)

  defp output_dir do
    path = Path.join(@approved_root, "bundle-test-#{unique_suffix()}")
    File.mkdir_p!(path)
    on_exit(fn -> File.rm_rf!(path) end)
    Path.join(path, "out")
  end

  defp external_dir do
    path = Path.join(System.tmp_dir!(), "fablebook-bundle-test-#{unique_suffix()}")
    File.mkdir_p!(path)
    on_exit(fn -> File.rm_rf!(path) end)
    path
  end

  defp unique_suffix do
    random = :crypto.strong_rand_bytes(8) |> Base.encode16(case: :lower)
    "#{System.unique_integer([:positive, :monotonic])}-#{random}"
  end

  defp existing_atom?(value) do
    String.to_existing_atom(value)
    true
  rescue
    ArgumentError -> false
  end

  defp selected_scenario do
    {:ok, catalog} = Fablebook.Catalog.build(OperatorHost.Book)

    {:ok, entry} =
      Fablebook.Catalog.resolve(catalog, "operator", "dispatcher_recovery", "failed_shipment")

    apply(entry.module, entry.function, [])
  end

  defp selected_entry do
    {:ok, catalog} = Fablebook.Catalog.build(OperatorHost.Book)

    {:ok, entry} =
      Fablebook.Catalog.resolve(catalog, "operator", "dispatcher_recovery", "failed_shipment")

    entry
  end

  defp generated_failed_shipment_test do
    [generated] =
      OperatorHost.BundleGeneratedCases.__ex_unit__().tests
      |> Enum.filter(&(&1.tags[:scenario_id] == "failed_shipment"))

    generated
  end

  defp render_evidence(scenario) do
    case Code.ensure_loaded(OperatorHost.Bundle) do
      {:module, OperatorHost.Bundle} ->
        if function_exported?(OperatorHost.Bundle, :render_evidence, 1) do
          apply(OperatorHost.Bundle, :render_evidence, [scenario])
        else
          {:error, :render_evidence_unavailable}
        end

      _ ->
        {:error, :render_evidence_unavailable}
    end
  end

  defp source_manifest, do: @source_manifest |> File.read!() |> :json.decode()
  defp source_lock, do: @source_lock |> File.read!() |> :json.decode()

  defp digest(markup), do: :crypto.hash(:sha256, markup) |> Base.encode16(case: :lower)

  defp section_positions(markdown) do
    [
      "## Task",
      "## Situation",
      "## Contract",
      "## Rendered markup",
      "## Source evidence",
      "## Checks"
    ]
    |> Enum.map(fn section -> :binary.match(markdown, section) |> elem(0) end)
  end

  defp canvas_fragment(body) do
    [{start, _length}] = Regex.run(~r/<div class="operator-preview"[^>]*>/, body, return: :index)
    fragment = binary_part(body, start, byte_size(body) - start)

    Regex.scan(~r/<\/?div\b[^>]*>/, fragment, return: :index)
    |> Enum.map(&hd/1)
    |> Enum.reduce_while({0, 0}, fn {tag_start, tag_length}, {depth, _position} ->
      tag = binary_part(fragment, tag_start, tag_length)
      next_depth = if String.starts_with?(tag, "</"), do: depth - 1, else: depth + 1
      next_position = tag_start + tag_length

      if next_depth == 0 do
        {:halt, {0, next_position}}
      else
        {:cont, {next_depth, next_position}}
      end
    end)
    |> case do
      {0, length} when length > 0 -> binary_part(fragment, 0, length)
      _ -> flunk("Canvas Scenario fragment did not close")
    end
  end
end
