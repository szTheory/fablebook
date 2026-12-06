defmodule Fablebook.CatalogPerformanceTest do
  use ExUnit.Case, async: false

  alias Fablebook.Test.Work

  @moduletag :perf

  @ratio_bound 15
  @reductions_ceiling 3_000_000

  setup_all do
    fixture = compile_performance_fixture!()
    on_exit(fn -> remove_performance_fixture!(fixture) end)
    {:ok, fixture: fixture}
  end

  test "catalog build work scales below the ratio bound", %{fixture: fixture} do
    ratio =
      Work.assert_work_scaling(
        fn -> build_catalog!(fixture.book_500, 500) end,
        fn -> build_catalog!(fixture.book_5_000, 5_000) end,
        @ratio_bound
      )

    assert ratio > 1
  end

  test "a quadratic stand-in is rejected by the scaling helper" do
    assert_raise ExUnit.AssertionError, ~r/not below #{@ratio_bound}/, fn ->
      Work.assert_work_scaling(
        fn -> Work.burn(500 * 500) end,
        fn -> Work.burn(5_000 * 5_000) end,
        @ratio_bound
      )
    end
  end

  test "a linear stand-in is accepted by the scaling helper" do
    ratio =
      Work.assert_work_scaling(
        fn -> Work.burn(500 * 20) end,
        fn -> Work.burn(5_000 * 20) end,
        @ratio_bound
      )

    assert ratio < @ratio_bound
  end

  test "the 5,000 Scenario build stays within the reductions ceiling", %{fixture: fixture} do
    build_catalog!(fixture.book_5_000, 5_000)

    Work.assert_work_within(
      fn -> build_catalog!(fixture.book_5_000, 5_000) end,
      @reductions_ceiling
    )
  end

  test "a stand-in above the ceiling is rejected" do
    assert_raise ExUnit.AssertionError, ~r/over the budget of #{@reductions_ceiling}/, fn ->
      Work.assert_work_within(
        fn -> Work.burn(@reductions_ceiling + 1_000_000) end,
        @reductions_ceiling
      )
    end
  end

  test "a zero-work stand-in is rejected below the floor" do
    assert_raise ExUnit.AssertionError, ~r/under the floor/, fn ->
      Work.assert_work_within(fn -> :ok end, @reductions_ceiling)
    end
  end

  test "the 5,000 Scenario build makes no Code calls", %{fixture: fixture} do
    {_catalog, code_calls} =
      trace_elixir_code_calls(fn -> Fablebook.Catalog.build(fixture.book_5_000) end)

    {_positive, positive_calls} = trace_elixir_code_calls(fn -> Code.ensure_loaded?(Enum) end)

    assert code_calls == 0
    assert positive_calls > 0
  end

  defp build_catalog!(book_module, expected_scenarios) do
    assert {:ok, catalog} = Fablebook.Catalog.build(book_module)
    assert [story] = catalog.stories
    assert length(story.scenarios) == expected_scenarios
    catalog
  end

  defp compile_performance_fixture! do
    token = System.unique_integer([:positive])
    root = Path.join(System.tmp_dir!(), "fablebook-catalog-perf-#{token}")
    ebin = Path.join(root, "ebin")
    source = Path.join(root, "catalog_performance_fixture.ex")
    app = :fablebook_catalog_performance
    namespace = "Fablebook.CatalogPerformance.Run#{token}"

    File.mkdir_p!(ebin)
    File.write!(source, performance_source(namespace, app))

    {:ok, modules, _warnings} =
      Kernel.ParallelCompiler.compile_to_path([source], ebin, return_diagnostics: true)

    true = :code.add_patha(String.to_charlist(ebin))

    app_spec =
      {:application, app,
       [vsn: ~c"1.0.0", modules: modules, applications: [:kernel, :stdlib, :elixir]]}

    :ok = :application.load(app_spec)

    book_500 = Enum.find(modules, &String.ends_with?(Atom.to_string(&1), ".Book500"))
    book_5_000 = Enum.find(modules, &String.ends_with?(Atom.to_string(&1), ".Book5000"))
    true = is_atom(book_500) and is_atom(book_5_000)

    %{
      app: app,
      root: root,
      ebin: ebin,
      modules: modules,
      book_500: book_500,
      book_5_000: book_5_000
    }
  end

  defp performance_source(namespace, app) do
    """
    defmodule #{namespace}.Book500 do
      @moduledoc false
      def __fablebook_book__ do
        %{id: "performance_500", title: "500 Scenario fixture", description: "Generated outside the timed region.", path: "/fablebook", otp_app: #{inspect(app)}, namespace: __MODULE__, story_modules: :discover}
      end
    end

    defmodule #{namespace}.Book500.Story do
      use Fablebook.Story,
        subject: &Fablebook.CatalogFixtures.Subjects.Performance.render/1,
        tier: :primitive
      #{scenario_source(500)}
    end

    defmodule #{namespace}.Book5000 do
      @moduledoc false
      def __fablebook_book__ do
        %{id: "performance_5000", title: "5000 Scenario fixture", description: "Generated outside the timed region.", path: "/fablebook", otp_app: #{inspect(app)}, namespace: __MODULE__, story_modules: :discover}
      end
    end

    defmodule #{namespace}.Book5000.Story do
      use Fablebook.Story,
        subject: &Fablebook.CatalogFixtures.Subjects.Performance.render/1,
        tier: :primitive
      #{scenario_source(5_000)}
    end
    """
  end

  defp scenario_source(count) do
    Enum.map_join(1..count, "\n", fn index ->
      function = "scenario_#{index}"

      """
      @scenario title: "Scenario #{index}", desc: "Compiled performance fixture scenario #{index}."
      def #{function}, do: %{id: "scenario_#{index}"}
      """
    end)
  end

  defp trace_elixir_code_calls(callback) do
    pattern = {Code, :_, :_}
    tracer = self()
    :erlang.trace_pattern(pattern, true, [])

    tracee =
      spawn(fn ->
        receive do
          {:run, callback} ->
            result = callback.()
            send(tracer, {:trace_result, self(), result})
        end
      end)

    trace_flags = [:call, :procs, :set_on_spawn, {:tracer, tracer}]
    :erlang.trace(tracee, true, trace_flags)
    send(tracee, {:run, callback})

    monitor = Process.monitor(tracee)

    try do
      result =
        receive do
          {:trace_result, ^tracee, result} ->
            result

          {:DOWN, ^monitor, :process, ^tracee, reason} ->
            flunk("Trace worker exited: #{inspect(reason)}")
        end

      delivered = :erlang.trace_delivered(:all)

      {count, traced_processes} =
        collect_code_trace_messages(:all, delivered, 0, MapSet.new([tracee]))

      Enum.each(traced_processes, &disable_trace(&1, trace_flags))
      {result, count}
    after
      disable_trace(tracee, trace_flags)
      :erlang.trace_pattern(pattern, false, [])
      flush_code_trace_messages()
    end
  end

  defp collect_code_trace_messages(tracee, delivered, count, traced_processes) do
    receive do
      {:trace, pid, :call, {Code, _function, _arguments}} ->
        collect_code_trace_messages(
          tracee,
          delivered,
          count + 1,
          MapSet.put(traced_processes, pid)
        )

      {:trace, pid, :spawn, child, _mfa} ->
        collect_code_trace_messages(
          tracee,
          delivered,
          count,
          traced_processes |> MapSet.put(pid) |> MapSet.put(child)
        )

      {:trace_delivered, ^tracee, ^delivered} ->
        {count, traced_processes}

      {:trace, pid, _event, _details} ->
        collect_code_trace_messages(tracee, delivered, count, MapSet.put(traced_processes, pid))
    end
  end

  defp flush_code_trace_messages do
    receive do
      {:trace, _pid, _event, _details} -> flush_code_trace_messages()
      {:trace_delivered, _tracee, _reference} -> flush_code_trace_messages()
    after
      0 -> :ok
    end
  end

  defp disable_trace(pid, flags) do
    :erlang.trace(pid, false, flags)
  catch
    :error, :badarg ->
      0
  end

  defp remove_performance_fixture!(fixture) do
    Application.unload(fixture.app)
    :code.del_path(String.to_charlist(fixture.ebin))

    Enum.each(fixture.modules, fn module ->
      :code.purge(module)
      :code.delete(module)
    end)

    File.rm_rf!(fixture.root)
  end
end
