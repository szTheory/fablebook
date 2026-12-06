defmodule Fablebook.Contract.TierSweepAcceptanceTest do
  use Fablebook.Test.TierSweepCase, async: false

  alias Fablebook.Credo.BannedCalls
  alias Fablebook.Test.DebuggerSettings
  alias Fablebook.Test.SweepEvidence
  alias Fablebook.Test.TierSweepSupport

  @debugger_active_modules TierSweepSupport.attribute(:debugger_active_modules)
  @debugger_audit TierSweepSupport.attribute(:debugger_audit)
  @debugger_expected_family_mfas TierSweepSupport.attribute(:debugger_expected_family_mfas)
  @debugger_explicit_roots TierSweepSupport.attribute(:debugger_explicit_roots)
  @debugger_selected_file_mfa TierSweepSupport.attribute(:debugger_selected_file_mfa)
  @escript_debug_exclusion TierSweepSupport.attribute(:escript_debug_exclusion)
  @escript_debug_mfa TierSweepSupport.attribute(:escript_debug_mfa)
  @escript_debug_source_assertions_by_lane TierSweepSupport.attribute(
                                             :escript_debug_source_assertions_by_lane
                                           )
  @exclusions TierSweepSupport.attribute(:exclusions)

  @tag :debugger_remainder_receipt
  test "remainder receipt acceptance binds the fresh graph to complete current dispositions",
       ctx do
    test_started = System.monotonic_time(:millisecond)

    assert function_exported?(DebuggerSettings, :assert_remainder_receipt!, 4),
           "expected a remainder validator that starts from the fresh graph receipt"

    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)

    records = DebuggerSettings.records(ctx.graph.lane.name)
    receipt_lines = ctx.graph.receipt_lines

    result =
      DebuggerSettings.assert_remainder_receipt!(ctx.graph, evidence, records, receipt_lines)

    assert result.status == :verified
    assert result.lane == ctx.graph.lane.name
    assert result.owner == "01.1.1.3.1.2"
    assert result.selected_module == :dbg_wx_settings
    assert result.remainder_module_count == 20
    assert map_size(result.source_sha256) == result.remainder_module_count
    assert result.original_root_count >= 3
    assert result.observed_root_count == result.original_root_count
    assert result.receipt_sha256 == receipt_footer_sha256!(receipt_lines)

    assert result.inherited_pending == %{
             callback_body: "dbg_icmd:break_p/4",
             selected_roots: [
               "dbg_wx_mon:load_settings/2",
               "dbg_wx_mon:load_settings2/2",
               "dbg_wx_mon:start/2"
             ]
           }

    assert_raise ExUnit.AssertionError, fn ->
      DebuggerSettings.assert_remainder_receipt!(ctx.graph, evidence, records, [])
    end

    other_lane = if ctx.graph.lane.name == "core", do: "floor", else: "core"

    wrong_lane = rewrite_settings_meta_receipt(receipt_lines, &Map.put(&1, "lane", other_lane))

    assert_raise ExUnit.AssertionError, fn ->
      DebuggerSettings.assert_remainder_receipt!(ctx.graph, evidence, records, wrong_lane)
    end

    wrong_runtime =
      rewrite_settings_meta_receipt(receipt_lines, &Map.put(&1, "elixir", "0.0.0"))

    assert_raise ExUnit.AssertionError, fn ->
      DebuggerSettings.assert_remainder_receipt!(ctx.graph, evidence, records, wrong_runtime)
    end

    wrong_lock =
      rewrite_settings_meta_receipt(
        receipt_lines,
        &Map.put(&1, "lock_sha256", String.duplicate("0", 64))
      )

    assert_raise ExUnit.AssertionError, fn ->
      DebuggerSettings.assert_remainder_receipt!(ctx.graph, evidence, records, wrong_lock)
    end

    wrong_source_records = Map.put(records, :source_sha256, String.duplicate("0", 64))

    assert_raise ExUnit.AssertionError, fn ->
      DebuggerSettings.assert_remainder_receipt!(
        ctx.graph,
        evidence,
        wrong_source_records,
        receipt_lines
      )
    end

    assert_raise ExUnit.AssertionError, fn ->
      DebuggerSettings.assert_remainder_receipt!(
        ctx.graph,
        evidence,
        Map.put(records, :delegation_records, []),
        receipt_lines
      )
    end

    if System.get_env("FABLEBOOK_MEASURE_REMAINDER_RECEIPT") == "1" do
      elapsed_ms = System.monotonic_time(:millisecond) - test_started
      IO.puts("FABLEBOOK_REMAINDER_RECEIPT_TEST_MS=#{elapsed_ms}")
    end
  end

  @tag :debugger_installed_wide_acceptance
  @tag timeout: 180_000
  test "debugger installed-wide acceptance composes the current lane evidence", ctx do
    test_started = System.monotonic_time(:millisecond)
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)

    baseline_records = @debugger_audit
    parent_owner_records = debugger_parent_owner_records!()
    settings_records = DebuggerSettings.records(ctx.graph.lane.name)
    receipt_lines = ctx.graph.receipt_lines

    assertion_started = System.monotonic_time(:millisecond)

    result =
      assert_debugger_installed_wide_acceptance!(
        ctx.graph,
        evidence,
        baseline_records,
        parent_owner_records,
        settings_records,
        receipt_lines
      )

    assertion_ms = System.monotonic_time(:millisecond) - assertion_started
    result = Map.put(result, "assertion_ms", assertion_ms)

    current_baseline = Enum.find(baseline_records, &(&1.lane == ctx.graph.lane.name))
    assert current_baseline != nil, "expected the current lane's parent debugger baseline"
    omitted_baseline_records = List.delete(baseline_records, current_baseline)

    assert_raise ExUnit.AssertionError, fn ->
      assert_debugger_installed_wide_acceptance!(
        ctx.graph,
        evidence,
        omitted_baseline_records,
        parent_owner_records,
        settings_records,
        receipt_lines
      )
    end

    current_parent_owner_index =
      Enum.find_index(parent_owner_records, fn row ->
        row["t"] == "root" and row["lane"] == ctx.graph.lane.name and
          row["app"] == "debugger" and row["module"] == "dbg_wx_interpret" and
          row["function"] == "start" and row["arity"] == 4
      end)

    assert current_parent_owner_index != nil,
           "expected the adopted current-lane dbg_wx_interpret:start/4 owner row"

    current_parent_owner = Enum.at(parent_owner_records, current_parent_owner_index)
    assert current_parent_owner["owner"] == "01.1.1.3"

    drifted_parent_owner_records =
      List.update_at(parent_owner_records, current_parent_owner_index, fn row ->
        Map.put(row, "owner", "01.1.1.3.1.2")
      end)

    assert_raise ExUnit.AssertionError, fn ->
      assert_debugger_installed_wide_acceptance!(
        ctx.graph,
        evidence,
        baseline_records,
        drifted_parent_owner_records,
        settings_records,
        receipt_lines
      )
    end

    delegation = DebuggerSettings.load_delegation!()

    selected_start_index =
      Enum.find_index(delegation.records, fn row ->
        row["lane"] == ctx.graph.lane.name and row["t"] == "root" and
          row["app"] == "debugger" and row["module"] == "dbg_wx_mon" and
          row["function"] == "start" and row["arity"] == 2
      end)

    assert selected_start_index != nil,
           "expected the adopted current-lane dbg_wx_mon:start/2 root row"

    selected_start_row = Enum.at(delegation.records, selected_start_index)
    assert selected_start_row["owner"] == settings_records.owner

    drifted_delegation_records =
      List.update_at(delegation.records, selected_start_index, fn row ->
        Map.put(row, "owner", "01.1.1.3.1.2")
      end)

    drifted_start_row = Enum.at(drifted_delegation_records, selected_start_index)
    assert drifted_start_row["owner"] == "01.1.1.3.1.2"
    refute drifted_start_row["owner"] == selected_start_row["owner"]

    drifted_settings_records =
      Map.put(settings_records, :delegation_records, drifted_delegation_records)

    assert_raise ExUnit.AssertionError, fn ->
      assert_debugger_installed_wide_acceptance!(
        ctx.graph,
        evidence,
        baseline_records,
        parent_owner_records,
        drifted_settings_records,
        receipt_lines
      )
    end

    result =
      result
      |> Map.put(
        "control_ms",
        System.monotonic_time(:millisecond) - assertion_started - assertion_ms
      )
      |> Map.put("test_ms", System.monotonic_time(:millisecond) - test_started)

    IO.puts("FABLEBOOK_DEBUGGER_INSTALLED_WIDE_ACCEPTANCE=#{JSON.encode!(result)}")
  end

  test "debugger selected-file audit resolves its exact source, export and tier witness", ctx do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)
    records = @debugger_audit
    tier = BannedCalls.banned_mfas()

    assert_debugger_audit!(records, ctx.graph, tier, evidence, @exclusions)

    lane_record = Enum.find(records, &(&1.lane == evidence.lane.name))

    assert Map.has_key?(lane_record, :family_function_audit),
           "the debugger audit must source-dispose every discovered assigned function"

    record_index = Enum.find_index(records, &(&1.original_id == lane_record.original_id))

    assert Map.get(lane_record, :branch_citations) != nil,
           "the selected-file audit must cover local/global, cancel, empty/error and parser-filter branches"

    actual_family_universe = debugger_family_universe(ctx.graph, tier, @exclusions)
    omitted_mfa = {:dbg_istk, :from_external, 1}

    source_rows_without_mfa =
      lane_record.family_function_sources
      |> Enum.reject(&(elem(&1, 0) == omitted_mfa))
      |> Enum.map(&elem(&1, 0))

    review_rows_without_mfa =
      lane_record.family_function_audit
      |> Enum.reject(&(&1.mfa == omitted_mfa))
      |> Enum.map(& &1.mfa)

    expected_rows_without_mfa = Enum.reject(@debugger_expected_family_mfas, &(&1 == omitted_mfa))

    omission_error =
      assert_raise ExUnit.AssertionError, ~r/assigned function inventory differs/, fn ->
        assert_debugger_function_inventory!(
          actual_family_universe,
          source_rows_without_mfa,
          review_rows_without_mfa,
          expected_rows_without_mfa,
          evidence.lane.name
        )
      end

    assert omission_error.message =~ "owner=plan_02"
    assert omission_error.message =~ "caller-chain="

    graph_candidates = debugger_graph_candidates(ctx.graph)
    omitted_roots = Enum.reject(@debugger_explicit_roots, &(&1 == omitted_mfa))

    root_omission_error =
      assert_raise ExUnit.AssertionError, ~r/assigned root inventory differs/, fn ->
        assert_debugger_root_inventory!(graph_candidates, omitted_roots, evidence.lane.name)
      end

    assert root_omission_error.message =~ "owner=plan_02"
    assert root_omission_error.message =~ "caller-chain="

    assert_raise ExUnit.AssertionError, ~r/active debugger slice omitted baseline modules/, fn ->
      assert_debugger_active_scope!(
        ctx.graph,
        List.delete(@debugger_active_modules, :dbg_istk),
        evidence.lane.name
      )
    end

    assert_raise ExUnit.AssertionError, ~r/pending debugger modules are active/, fn ->
      assert_debugger_active_scope!(
        %{ctx.graph | active_modules: MapSet.put(ctx.graph.active_modules, :dbg_ieval)},
        @debugger_active_modules,
        evidence.lane.name
      )
    end

    new_name_export = {:dbg_istk, :unreviewed_family_entry, 0}

    graph_with_new_name_export = %{
      ctx.graph
      | full_exported: MapSet.put(ctx.graph.full_exported, new_name_export)
    }

    assert_raise ExUnit.AssertionError, ~r/independent installed universe/, fn ->
      assert_debugger_function_inventory!(
        debugger_family_universe(graph_with_new_name_export, tier, @exclusions),
        Enum.map(lane_record.family_function_sources, &elem(&1, 0)),
        Enum.map(lane_record.family_function_audit, & &1.mfa),
        @debugger_expected_family_mfas,
        evidence.lane.name
      )
    end

    wrong_lane_name = if evidence.lane.name == "core", do: "floor", else: "core"
    wrong_lane = %{evidence | lane: Map.put(evidence.lane, :name, wrong_lane_name)}

    assert_raise ExUnit.AssertionError, ~r/does not match inspected graph lane/, fn ->
      assert_debugger_audit!(records, ctx.graph, tier, wrong_lane, @exclusions)
    end

    missing_source_path = "#{evidence.lane.name}/debugger/src/dbg_idb.erl"

    missing_source_evidence = %{
      evidence
      | manifest:
          Map.update!(evidence.manifest, "files", fn files ->
            Enum.reject(files, &(&1["path"] == missing_source_path))
          end)
    }

    assert_raise ExUnit.AssertionError, ~r/missing exact-lane source record/, fn ->
      assert_debugger_audit!(records, ctx.graph, tier, missing_source_evidence, @exclusions)
    end

    absent_source_evidence = %{
      evidence
      | manifest:
          Map.update!(evidence.manifest, "files", fn files ->
            Enum.map(files, fn
              %{"path" => ^missing_source_path} = row -> Map.put(row, "status", "absent")
              row -> row
            end)
          end)
    }

    assert_raise ExUnit.AssertionError, ~r/claims absence or non-present status/, fn ->
      assert_debugger_audit!(records, ctx.graph, tier, absent_source_evidence, @exclusions)
    end

    corrupt_evidence =
      SweepEvidence.load_archive!(
        Path.expand("../fixtures/guards/exact_sources.tar.gz", __DIR__),
        SweepEvidence.archive_sha256()
      )
      |> Map.merge(%{lane: evidence.lane, lock_sha256: evidence.lock_sha256})

    corrupt_evidence =
      Map.put(
        corrupt_evidence,
        :installed,
        %{"debugger" => Path.join(corrupt_evidence.archive_root, "missing-installed")}
      )

    on_exit(fn -> File.rm_rf!(corrupt_evidence.archive_root) end)

    File.write!(
      Path.join(
        corrupt_evidence.archive_root,
        "#{evidence.lane.name}/debugger/src/dbg_idb.erl"
      ),
      "corrupt source bytes"
    )

    assert_raise SweepEvidence.Error, ~r/source_digest/, fn ->
      assert_debugger_audit!(records, ctx.graph, tier, corrupt_evidence, @exclusions)
    end

    assert_raise ExUnit.AssertionError, fn ->
      assert_debugger_audit!(
        List.delete_at(records, record_index),
        ctx.graph,
        tier,
        evidence,
        @exclusions
      )
    end

    assert_raise ExUnit.AssertionError, fn ->
      assert_debugger_audit!(
        records,
        %{
          ctx.graph
          | full_exported: MapSet.delete(ctx.graph.full_exported, @debugger_selected_file_mfa)
        },
        tier,
        evidence,
        @exclusions
      )
    end

    filter_mfa = {:dbg_wx_interpret, :filter_files, 2}

    graph_without_filter_root = %{
      ctx.graph
      | full_reached: MapSet.delete(ctx.graph.full_reached, filter_mfa),
        full_edges:
          Enum.reject(ctx.graph.full_edges, fn {caller, callee} ->
            caller == filter_mfa or callee == filter_mfa
          end)
    }

    assert_raise ExUnit.AssertionError, fn ->
      assert_debugger_audit!(records, graph_without_filter_root, tier, evidence, @exclusions)
    end

    unreviewed_export = {:dbg_wx_interpret, :unreviewed_selected_file_front, 0}

    graph_with_unreviewed_export = %{
      ctx.graph
      | full_exported: MapSet.put(ctx.graph.full_exported, unreviewed_export)
    }

    assert_raise ExUnit.AssertionError, fn ->
      assert_debugger_audit!(records, graph_with_unreviewed_export, tier, evidence, @exclusions)
    end

    branchless_record = %{lane_record | branch_citations: %{}}

    assert_raise ExUnit.AssertionError, fn ->
      assert_debugger_audit!(
        List.replace_at(records, record_index, branchless_record),
        ctx.graph,
        tier,
        evidence,
        @exclusions
      )
    end

    missing_function_source = %{
      lane_record
      | family_function_sources: List.delete_at(lane_record.family_function_sources, 0)
    }

    assert_raise ExUnit.AssertionError, fn ->
      assert_debugger_audit!(
        List.replace_at(records, record_index, missing_function_source),
        ctx.graph,
        tier,
        evidence,
        @exclusions
      )
    end

    assert_raise SweepEvidence.Error, ~r/source_line/, fn ->
      SweepEvidence.resolve!(evidence, "debugger/src/dbg_wx_interpret.erl:999999")
    end

    omitted_tier = Enum.reject(tier, &(&1 == @debugger_selected_file_mfa))

    assert_raise ExUnit.AssertionError, fn ->
      assert_debugger_audit!(records, ctx.graph, omitted_tier, evidence, @exclusions)
    end

    omitted_decoder_tier = Enum.reject(tier, &(&1 == {:dbg_istk, :from_external, 1}))

    assert_raise ExUnit.AssertionError,
                 ~r/exported stack decoder must retain its exact MFA tier/,
                 fn ->
                   assert_debugger_audit!(
                     records,
                     ctx.graph,
                     omitted_decoder_tier,
                     evidence,
                     @exclusions
                   )
                 end

    missing_seed_disposition = %{
      lane_record
      | seed_dispositions: List.delete_at(lane_record.seed_dispositions, 0)
    }

    assert_raise ExUnit.AssertionError, ~r/omitted or invented a source-only debugger seed/, fn ->
      assert_debugger_audit!(
        List.replace_at(records, record_index, missing_seed_disposition),
        ctx.graph,
        tier,
        evidence,
        @exclusions
      )
    end

    redundant_retention =
      {{:mfa, @debugger_selected_file_mfa}, :private_front,
       [hd(lane_record.citations) |> elem(0)]}

    assert_raise ExUnit.AssertionError, ~r/changed debugger exclusion match set/, fn ->
      assert_debugger_audit!(
        records,
        ctx.graph,
        tier,
        evidence,
        @exclusions ++ [redundant_retention]
      )
    end
  end

  test "escript debugger code is a private path behind its already tiered public front", ctx do
    graph = ctx.graph
    debug_mfa = @escript_debug_mfa
    parse_and_run = {:escript, :parse_and_run, 3}
    start = {:escript, :start, 1}

    assert MapSet.member?(graph.full_reached, debug_mfa)
    refute MapSet.member?(graph.historical_reached, debug_mfa)
    refute MapSet.member?(graph.full_exported, debug_mfa)
    refute MapSet.member?(graph.full_exported, {:escript, :hidden_apply, 4})
    assert MapSet.member?(graph.full_exported, start)
    assert {:escript, :start, :_} in BannedCalls.banned_mfas()
    assert MapSet.member?(graph.historical_reached, start)

    assert(
      disposition(
        debug_mfa,
        BannedCalls.banned_mfas(),
        BannedCalls.banned_names(),
        @exclusions
      ) == :private_front
    )

    debug_callers =
      for {caller, {:escript, :debug}} <- graph.full_edges, into: MapSet.new(), do: caller

    parse_callers =
      for {caller, {:escript, :parse_and_run}} <- graph.full_edges,
          into: MapSet.new(),
          do: caller

    assert debug_callers == MapSet.new([parse_and_run])
    assert parse_callers == MapSet.new([start])

    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)

    expected_citations =
      Map.fetch!(@escript_debug_source_assertions_by_lane, evidence.lane.name)

    record_citations = @escript_debug_exclusion |> elem(2) |> MapSet.new()

    expected_record_citations =
      @escript_debug_source_assertions_by_lane
      |> Map.values()
      |> List.flatten()
      |> Enum.map(&elem(&1, 0))
      |> MapSet.new()

    assert record_citations == expected_record_citations

    for {citation, expected} <- expected_citations do
      assert SweepEvidence.resolve!(evidence, citation).text =~ expected, citation
    end

    without_private_front = List.delete(@exclusions, @escript_debug_exclusion)

    assert_raise RuntimeError, ~r/escript, :debug, 3/, fn ->
      assert_no_new_active_failures!(
        graph.full_reached,
        graph.historical_reached,
        graph.historical_active_modules,
        BannedCalls.banned_mfas(),
        BannedCalls.banned_names(),
        graph.lane.name,
        without_private_front
      )
    end
  end
end
