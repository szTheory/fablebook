defmodule OperatorHost.GenericBundleTest do
  use ExUnit.Case, async: false

  alias Fablebook.Bundle.{Builder, Redact, Selector}
  alias Fablebook.Catalog

  @selector "operator/dispatcher_recovery/bulk_reassignment"
  @repo_root Path.expand("../../..", __DIR__)
  @approved_root Path.expand("../../../_build/operator_host/bundles", __DIR__)
  @markdown_golden Path.expand("fixtures/bundles/bulk_reassignment.md", __DIR__)
  @json_golden Path.expand("fixtures/bundles/bulk_reassignment.json", __DIR__)
  @provider_keys ["source_sha", "brandbook_inventory_pin"]
  @host_names ~w(failed_shipment bulk_reassignment dispatcher_recovery logistify OperatorHost)

  defp resolved(selector \\ @selector) do
    {:ok, modules} = Catalog.compiled_modules(:operator_host)
    {:ok, triple} = Selector.parse(selector)
    {:ok, resolved} = Selector.resolve(modules, triple)
    Map.take(resolved, [:ids, :entry])
  end

  defp injected_context do
    Redact.new(env: %{}, cwd: "/work/operator-host", build_path: "/work/operator-host/_build")
  end

  defp output_dir do
    path = Path.join(@approved_root, "generic-bundle-test-#{unique_suffix()}")
    File.mkdir_p!(path)
    on_exit(fn -> File.rm_rf!(path) end)
    Path.join(path, "out")
  end

  defp unique_suffix do
    random = :crypto.strong_rand_bytes(8) |> Base.encode16(case: :lower)
    "#{System.unique_integer([:positive, :monotonic])}-#{random}"
  end

  defp invoke(args), do: Mix.Task.rerun("fablebook.bundle", args)

  defp digest(markup), do: :crypto.hash(:sha256, markup) |> Base.encode16(case: :lower)

  test "the second Scenario reproduces both committed goldens through the generic path" do
    assert {:ok, built} =
             Builder.build(resolved(),
               redact: injected_context(),
               project_root: @repo_root
             )

    assert built.markdown == File.read!(@markdown_golden)
    assert built.json == File.read!(@json_golden)
  end

  test "the task writes identical no-browser bundles into two clean destinations" do
    first = output_dir()
    second = output_dir()
    invoke([@selector, "--out", first])
    invoke([@selector, "--out", second])

    markdown = File.read!(Path.join(first, "BUNDLE.md"))
    json = File.read!(Path.join(first, "bundle.json"))

    assert markdown == File.read!(Path.join(second, "BUNDLE.md"))
    assert json == File.read!(Path.join(second, "bundle.json"))

    bundle = :json.decode(json)

    assert bundle["schema"] == "fablebook.bundle/1"
    assert bundle["capture"] == "no-browser"
    assert bundle["checks"]["browser"] == "not-run"
    assert bundle["contract"]["status"] == "present"
    assert bundle["render_digest"] == digest(bundle["markup"])
    assert bundle["est_tokens"] == div(byte_size(markdown) + 3, 4)
    assert bundle["ids"]["scenario"] == "bulk_reassignment"
    assert markdown =~ "no-browser"

    for key <- @provider_keys, do: refute(Map.has_key?(bundle, key))
    refute Map.has_key?(bundle["checks"], "source_verification")
  end

  test "both Scenarios of the operator Book build through the generic builder" do
    for scenario <- ["failed_shipment", "bulk_reassignment"] do
      selected = resolved("operator/dispatcher_recovery/" <> scenario)

      assert {:ok, %{data: %{"ids" => %{"scenario" => ^scenario}, "capture" => "no-browser"}}} =
               Builder.build(selected, redact: injected_context(), project_root: @repo_root)
    end
  end

  test "no Scenario id or host name of this host appears in the library bundle code" do
    sources =
      [Path.join(@repo_root, "lib/fablebook/bundle.ex")] ++
        Path.wildcard(Path.join(@repo_root, "lib/fablebook/bundle/*.ex")) ++
        [Path.join(@repo_root, "lib/mix/tasks/fablebook.bundle.ex")]

    assert length(sources) > 5

    for source <- sources, name <- @host_names do
      refute File.read!(source) =~ name, "#{Path.relative_to(source, @repo_root)} names #{name}"
    end
  end

  test "hostile arguments for the second Scenario are refused without output" do
    outside = Path.join(System.tmp_dir!(), "fablebook-generic-bundle-#{unique_suffix()}")
    File.mkdir_p!(outside)
    on_exit(fn -> File.rm_rf!(outside) end)
    output = output_dir()

    for args <- [
          [@selector, "--out", outside],
          [@selector, "--out", output, "--out", output <> "-again"]
        ] do
      assert_raise Mix.Error, fn -> invoke(args) end
    end

    assert File.ls!(outside) == []
    refute File.exists?(output)
  end

  test "the selector alone is refused because the default destination is outside this host's root" do
    default = Path.join(File.cwd!(), "_build/fablebook/bundles/bulk_reassignment")
    refute File.exists?(default)

    assert_raise Mix.Error,
                 ~r/Output destination is outside the approved bundle directory/,
                 fn -> invoke([@selector]) end

    refute File.exists?(default)
  end
end
