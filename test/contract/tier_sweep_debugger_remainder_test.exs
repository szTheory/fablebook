defmodule Fablebook.Contract.TierSweepDebuggerRemainderTest do
  use Fablebook.Test.TierSweepCase, async: false

  alias Fablebook.Credo.BannedCalls
  alias Fablebook.Test.DebuggerSettings
  alias Fablebook.Test.SweepEvidence
  alias Fablebook.Test.TierSweepSupport

  @debugger_remainder_guard_mfas TierSweepSupport.attribute(:debugger_remainder_guard_mfas)
  @exclusions TierSweepSupport.attribute(:exclusions)

  @tag :debugger_remainder_tracer
  test "auto-attach setter route binds exact source, installed BEAM and adopted owners", ctx do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)

    record = DebuggerSettings.records(evidence.lane.name)

    assert :ok ==
             DebuggerSettings.assert_auto_attach_trace!(
               record,
               ctx.graph,
               BannedCalls.banned_mfas(),
               evidence
             )

    missing_store = %{
      record
      | auto_attach_trace: Map.delete(record.auto_attach_trace, :stored_value)
    }

    assert_raise ExUnit.AssertionError, ~r/stored tuple/, fn ->
      DebuggerSettings.assert_auto_attach_trace!(
        missing_store,
        ctx.graph,
        BannedCalls.banned_mfas(),
        evidence
      )
    end

    missing_gate = %{
      record
      | auto_attach_trace: Map.delete(record.auto_attach_trace, :event_gate)
    }

    assert_raise ExUnit.AssertionError, ~r/event gate/, fn ->
      DebuggerSettings.assert_auto_attach_trace!(
        missing_gate,
        ctx.graph,
        BannedCalls.banned_mfas(),
        evidence
      )
    end

    missing_tuple = %{
      record
      | source_branches: Enum.reject(record.source_branches, &(&1.id == :auto_attach_two_tuple)),
        branch_citations: Map.delete(record.branch_citations, :auto_attach_two_tuple)
    }

    assert_raise ExUnit.AssertionError, ~r/missing source branches/, fn ->
      DebuggerSettings.assert_auto_attach_trace!(
        missing_tuple,
        ctx.graph,
        BannedCalls.banned_mfas(),
        evidence
      )
    end

    missing_dispatch = %{
      record
      | source_branches:
          Enum.reject(record.source_branches, &(&1.id == :auto_attach_event_match_spawn)),
        branch_citations: Map.delete(record.branch_citations, :auto_attach_event_match_spawn)
    }

    assert_raise ExUnit.AssertionError, ~r/missing source branches/, fn ->
      DebuggerSettings.assert_auto_attach_trace!(
        missing_dispatch,
        ctx.graph,
        BannedCalls.banned_mfas(),
        evidence
      )
    end

    wrong_owner = %{
      record
      | source_branches:
          Enum.map(record.source_branches, fn branch ->
            if branch.id == :auto_attach_tuple_store,
              do: %{branch | owner: "01.1.1.3.1.1"},
              else: branch
          end)
    }

    assert_raise ExUnit.AssertionError, ~r/retain the adopted remainder owner/, fn ->
      DebuggerSettings.assert_auto_attach_trace!(
        wrong_owner,
        ctx.graph,
        BannedCalls.banned_mfas(),
        evidence
      )
    end

    [store_citation | remaining_store_citations] =
      record.branch_citations.auto_attach_tuple_store

    wrong_hash = %{
      record
      | branch_citations:
          Map.put(record.branch_citations, :auto_attach_tuple_store, [
            %{store_citation | sha256: String.duplicate("0", 64)} | remaining_store_citations
          ])
    }

    assert_raise ExUnit.AssertionError, ~r/restore exact lane SHA/, fn ->
      DebuggerSettings.assert_auto_attach_trace!(
        wrong_hash,
        ctx.graph,
        BannedCalls.banned_mfas(),
        evidence
      )
    end
  end

  @tag :debugger_remainder_ownership
  @tag :debugger_remainder_monitor
  @tag timeout: 180_000
  test "monitor and file-window source branches include exact defaults and routes", ctx do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)

    record = DebuggerSettings.records(ctx.graph.lane.name)

    result =
      DebuggerSettings.assert_function_dispositions!(ctx.graph, evidence, record, :monitor)

    assert result.status == :verified

    assert result.module_names == [
             "dbg_wx_filedialog_win",
             "dbg_wx_mon",
             "dbg_wx_mon_win",
             "dbg_wx_win"
           ]

    required_branch_ids = [
      :monitor_start_error,
      :monitor_start_already_started,
      :startup_graphics_error,
      :startup_graphics_ready,
      :startup_init2_stop,
      :startup_init2_error,
      :startup_default_no_replay,
      :startup_default_loop,
      :startup_selected_replay,
      :load_menu_cancel,
      :load_menu_selected,
      :trace_windows_selected,
      :trace_windows_unselected,
      :monitor_dialog_default_path,
      :monitor_dialog_filter_default,
      :monitor_dialog_sort_default,
      :monitor_dialog_cancel,
      :monitor_dialog_selected,
      :monitor_dialog_filter_dispatch,
      :monitor_window_shortcut_atom,
      :monitor_window_module_atom,
      :monitor_window_reload_module_atom,
      :monitor_window_checkbox_atoms,
      :monitor_window_strings_checkbox_atom,
      :monitor_process_pid_parse,
      :monitor_backtrace_integer_scanner,
      :monitor_backtrace_integer_token_match,
      :monitor_edit_variable_term_scanner,
      :monitor_edit_variable_term_parser
    ]

    assert Enum.map(result.source_branches, & &1.id) == Enum.sort(required_branch_ids)

    prior_root_rows = Map.new(record.roots, &{&1.mfa, &1})

    assert Enum.all?(
             [
               {:dbg_wx_mon, :start, 2},
               {:dbg_wx_mon, :load_settings, 2},
               {:dbg_wx_mon, :load_settings2, 2}
             ],
             fn mfa ->
               root = Map.fetch!(prior_root_rows, mfa)
               root.owner == "01.1.1.3.1.1" and root.completion == :pending
             end
           )

    assert result.cross_owner.selected_roots
           |> Enum.any?(&(&1.mfa == "dbg_wx_mon:start/2" and &1.changed_route))

    assert result.cross_owner.selected_branches
           |> Enum.map(& &1.id)
           |> Enum.sort() == [
             :monitor_start_already_started,
             :monitor_start_error,
             :trace_windows_selected,
             :trace_windows_unselected
           ]

    source_functions =
      result.modules
      |> Enum.flat_map(& &1.dispositions)
      |> Map.new(&{&1.mfa, &1})

    expected_atom_lines =
      if ctx.graph.lane.name == "core",
        do: [534, 557, 565, 577, 596],
        else: [530, 553, 561, 573, 592]

    actual_atom_lines =
      source_functions["dbg_wx_mon_win:handle_event/2"].sink_facts
      |> Enum.filter(&(&1.kind == :atom_construction))
      |> Enum.map(& &1.line)
      |> Enum.sort()

    assert actual_atom_lines == expected_atom_lines

    assert Enum.any?(
             source_functions["dbg_wx_mon_win:clear_processes/2"].sink_facts,
             &(&1.kind == :pid_parser)
           )

    assert Enum.any?(
             source_functions["dbg_wx_filedialog_win:get_file_info/5"].sink_facts,
             &(&1.kind == :dynamic_fun_call)
           )

    verify_note = source_functions["dbg_wx_win:verify/2"]
    expected_verify_scanner_line = if ctx.graph.lane.name == "core", do: 279, else: 277
    expected_verify_parser_line = if ctx.graph.lane.name == "core", do: 281, else: 279

    assert Enum.any?(
             verify_note.sink_facts,
             &(&1.kind == :token_scanner and &1.line == expected_verify_scanner_line)
           )

    assert Enum.any?(
             verify_note.sink_facts,
             &(&1.kind == :term_parser and &1.line == expected_verify_parser_line)
           )

    assert String.contains?(verify_note.guard_remedy, "cannot intern")
    assert String.contains?(verify_note.defaults_and_options, "non-term clause")
    assert String.contains?(verify_note.defaults_and_options, "extended_parse_term")
  end

  @tag :debugger_remainder_ownership
  @tag :debugger_remainder_trace
  test "trace and breakpoint routes reconcile exact sources and current owner links", ctx do
    required_branch_ids = [
      :trace_breakpoint_menu_dispatch,
      :trace_edit_variable_term_entry,
      :trace_edit_variable_assignment,
      :trace_user_command_eval_dispatch,
      :trace_backtrace_integer_entry,
      :break_dialog_module_atom_live_edit,
      :break_dialog_module_atom_function_submit,
      :break_dialog_module_atom_line_submit,
      :break_dialog_atom_input_types,
      :break_dialog_module_list_lookup,
      :break_dialog_typed_input_wrapper,
      :break_dialog_typed_input_scanner,
      :break_dialog_conditional_callback_tuple,
      :trace_shortcut_atom,
      :trace_resize_fixed_closure_calls,
      :trace_resize_code_fixed_changeh_closure,
      :trace_resize_trace_fixed_changeh_closure,
      :trace_code_area_fixed_style_closure,
      :trace_source_view_fixed_style_closure,
      :trace_output_fixed_callback_invocation,
      :trace_eval_entry_user_command,
      :trace_view_module_source_lookup,
      :trace_trace_module_source_lookup,
      :view_breakpoint_action_dispatch,
      :break_process_fixed_worker,
      :view_process_fixed_worker
    ]

    actual_branch_ids = MapSet.new(DebuggerSettings.branch_ids())
    missing_branch_ids = MapSet.difference(MapSet.new(required_branch_ids), actual_branch_ids)

    assert MapSet.size(missing_branch_ids) == 0,
           "trace and breakpoint source routes are incomplete: #{inspect(MapSet.to_list(missing_branch_ids))}"

    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)

    record = DebuggerSettings.records(evidence.lane.name)

    result =
      DebuggerSettings.assert_function_dispositions!(ctx.graph, evidence, record, :trace)

    assert result.status == :verified
    assert result.group == :trace

    assert result.module_names == [
             "dbg_wx_break",
             "dbg_wx_break_win",
             "dbg_wx_code",
             "dbg_wx_src_view",
             "dbg_wx_trace",
             "dbg_wx_trace_win",
             "dbg_wx_view",
             "dbg_wx_winman"
           ]

    assert Enum.map(result.source_branches, & &1.id) == Enum.sort(required_branch_ids)

    refute Enum.any?(result.modules, fn module ->
             Enum.any?(module.dispositions, &(&1.mfa == "dbg_wx_win:verify/2"))
           end)

    assert result.cross_owner.prior_owner_break_branch == %{
             id: :conditional_callback_clause,
             mfa: "dbg_icmd:break_p/4",
             owner: "01.1.1.3.1.1"
           }

    assert result.cross_owner.remainder_break_dispatch_branch == %{
             id: :condition_break_p_called,
             mfa: "dbg_icmd:cmd/4",
             owner: "01.1.1.3.1.2"
           }

    assert result.cross_owner.current_callback_branch == %{
             id: :break_dialog_conditional_callback_tuple,
             mfa: "dbg_wx_break:gui_cmd/2",
             owner: "01.1.1.3.1.2"
           }

    assert Enum.map(result.cross_owner.interpreter_roots, & &1.mfa) == [
             "dbg_wx_interpret:filter_files/2",
             "dbg_wx_interpret:interpret_all/5",
             "dbg_wx_interpret:start/4"
           ]

    assert Enum.all?(result.cross_owner.interpreter_roots, &(&1.owner == "01.1.1.3.1.2"))
    refute "dbg_wx_interpret" in result.module_names

    source_functions =
      result.modules
      |> Enum.flat_map(& &1.dispositions)
      |> Map.new(&{&1.mfa, &1})

    expected_break_atom_lines =
      if ctx.graph.lane.name == "core", do: [192, 215, 224], else: [188, 211, 220]

    actual_break_atom_lines =
      source_functions["dbg_wx_break_win:handle_event/2"].sink_facts
      |> Enum.filter(&(&1.kind == :atom_construction))
      |> Enum.map(& &1.line)
      |> Enum.sort()

    assert actual_break_atom_lines == expected_break_atom_lines

    expected_shortcut_atom_line = if ctx.graph.lane.name == "core", do: 799, else: 795

    assert Enum.any?(
             source_functions["dbg_wx_trace_win:handle_event/2"].sink_facts,
             &(&1.kind == :atom_construction and &1.line == expected_shortcut_atom_line)
           )

    assert Enum.any?(
             source_functions["dbg_wx_break_win:check_input/2"].sink_facts,
             &(&1.kind == :token_scanner)
           )

    edit_route = source_functions["dbg_wx_trace:gui_cmd/2"]
    break_input = source_functions["dbg_wx_break_win:check_input/2"]
    break_wrapper = source_functions["dbg_wx_break_win:check_input/1"]
    break_route = source_functions["dbg_wx_break:gui_cmd/2"]
    trace_output = source_functions["dbg_wx_trace:meta_cmd/2"]
    code_style = source_functions["dbg_wx_code:code_area/1"]
    source_style = source_functions["dbg_wx_src_view:code_area/2"]
    trace_window = source_functions["dbg_wx_trace_win:handle_event/2"]

    assert String.contains?(trace_output.caller_input_origin, "dbg_ieval:trace/3")
    assert String.contains?(trace_output.caller_input_origin, "dbg_icmd:tell_attached/1")
    assert String.contains?(trace_output.guard_remedy, "resolved cross-owner fixed callback")
    assert String.contains?(code_style.guard_remedy, "resolved benign local capability")
    assert String.contains?(source_style.guard_remedy, "resolved benign local capability")
    assert String.contains?(trace_window.guard_remedy, "resolved benign local capability")

    resolved_fun_sites =
      result.resolved_dynamic
      |> Enum.filter(&(&1.kind == :dynamic_fun_call))
      |> Enum.map(&{&1.mfa, &1.line, &1.status})
      |> Enum.sort()

    expected_resolved_fun_sites =
      if ctx.graph.lane.name == "core" do
        [
          {"dbg_wx_code:code_area/1", 98, :resolved_fixed_local_closure},
          {"dbg_wx_src_view:code_area/2", 59, :resolved_fixed_local_closure},
          {"dbg_wx_trace:meta_cmd/2", 711, :resolved_cross_owner_fixed_callback},
          {"dbg_wx_trace_win:handle_event/2", 706, :resolved_fixed_local_closure},
          {"dbg_wx_trace_win:handle_event/2", 734, :resolved_fixed_local_closure},
          {"dbg_wx_trace_win:handle_event/2", 735, :resolved_fixed_local_closure},
          {"dbg_wx_trace_win:handle_event/2", 736, :resolved_fixed_local_closure},
          {"dbg_wx_trace_win:handle_event/2", 767, :resolved_fixed_local_closure}
        ]
      else
        [
          {"dbg_wx_code:code_area/1", 96, :resolved_fixed_local_closure},
          {"dbg_wx_src_view:code_area/2", 57, :resolved_fixed_local_closure},
          {"dbg_wx_trace:meta_cmd/2", 709, :resolved_cross_owner_fixed_callback},
          {"dbg_wx_trace_win:handle_event/2", 702, :resolved_fixed_local_closure},
          {"dbg_wx_trace_win:handle_event/2", 730, :resolved_fixed_local_closure},
          {"dbg_wx_trace_win:handle_event/2", 731, :resolved_fixed_local_closure},
          {"dbg_wx_trace_win:handle_event/2", 732, :resolved_fixed_local_closure},
          {"dbg_wx_trace_win:handle_event/2", 763, :resolved_fixed_local_closure}
        ]
      end

    assert resolved_fun_sites == Enum.sort(expected_resolved_fun_sites)

    refute Enum.any?(result.unresolved_dynamic, &(&1.kind == :dynamic_fun_call))
    break_inputs = source_functions["dbg_wx_break_win:create_win/5"]
    assert String.contains?(break_inputs.defaults_and_options, "integer")
    assert String.contains?(break_inputs.defaults_and_options, "C-Module")
    assert String.contains?(break_inputs.defaults_and_options, "C-Function")
    assert String.contains?(break_inputs.defaults_and_options, "before matching")
    assert String.contains?(edit_route.caller_input_origin, "Edit Variable")
    assert String.contains?(edit_route.guard_remedy, "int:meta")
    assert String.contains?(break_input.guard_remedy, "tokenization")
    assert String.contains?(break_input.guard_remedy, "existing-atom")
    assert String.contains?(break_input.guard_remedy, "whitelist")
    assert String.contains?(break_input.defaults_and_options, "before matching")
    assert String.contains?(break_wrapper.caller_input_origin, "check_input/2")
    assert String.contains?(break_route.caller_input_origin, "int:functions/1")
    assert String.contains?(break_route.guard_remedy, "membership")
  end

  @tag :debugger_remainder_ownership
  @tag :debugger_remainder_callbacks
  @tag timeout: 180_000
  test "callback and breakpoint function dispositions reconcile exact lane sources and ownership",
       ctx do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)

    record = DebuggerSettings.records(evidence.lane.name)

    assert function_exported?(DebuggerSettings, :assert_function_dispositions!, 4),
           "callback and breakpoint routes need complete exact-lane function dispositions"

    inventory = DebuggerSettings.assert_remainder_inventory!(ctx.graph, evidence, record)

    dispositions =
      DebuggerSettings.assert_function_dispositions!(ctx.graph, evidence, record, :callbacks)

    assert dispositions.status == :verified
    assert dispositions.group == :callbacks
    assert dispositions.lane == evidence.lane.name

    assert dispositions.module_names ==
             Enum.sort(["int", "i", "debugger", "dbg_iserver", "dbg_icmd"])

    assert Enum.all?(dispositions.modules, fn module ->
             inventory_module = Enum.find(inventory.modules, &(&1.module == module.module))

             module.owner == "01.1.1.3.1.2" and module.functions == inventory_module.functions and
               module.exports == inventory_module.exports and
               module.dispositions |> Enum.map(& &1.mfa) |> Enum.sort() ==
                 Enum.sort(inventory_module.functions)
           end)

    assert dispositions.source_branches != []
    assert dispositions.cross_owner == [{{:dbg_icmd, :break_p, 4}, "01.1.1.3.1.1", :pending}]
    assert dispositions.unresolved_dynamic != []
  end

  @tag :debugger_remainder_ownership
  @tag :debugger_remainder_interpreter
  @tag timeout: 180_000
  test "interpreter evaluator, loader and debugged-process dispositions reconcile exact lane sources and ownership",
       ctx do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)

    record = DebuggerSettings.records(evidence.lane.name)
    inventory = DebuggerSettings.assert_remainder_inventory!(ctx.graph, evidence, record)

    dispositions =
      DebuggerSettings.assert_function_dispositions!(ctx.graph, evidence, record, :interpreter)

    assert dispositions.status == :verified
    assert dispositions.group == :interpreter
    assert dispositions.lane == evidence.lane.name
    assert dispositions.module_names == ["dbg_debugged", "dbg_ieval", "dbg_iload"]

    assert Enum.all?(dispositions.modules, fn module ->
             inventory_module = Enum.find(inventory.modules, &(&1.module == module.module))
             function_mfas = Enum.map(module.dispositions, & &1.mfa) |> Enum.sort()

             module.owner == "01.1.1.3.1.2" and module.functions == inventory_module.functions and
               module.exports == inventory_module.exports and
               function_mfas == Enum.sort(inventory_module.functions) and
               Enum.all?(module.dispositions, &(&1.owner == "01.1.1.3.1.2"))
           end)

    assert MapSet.new(Enum.map(dispositions.source_branches, & &1.id)) ==
             MapSet.new([
               :interpreter_eval_reentry,
               :interpreter_eval_spawn_meta,
               :interpreter_meta_initial_eval,
               :interpreter_uninterpreted_top_apply,
               :interpreter_uninterpreted_nested_apply,
               :interpreter_external_function_lookup,
               :interpreter_remote_call,
               :interpreter_apply_fun,
               :interpreter_apply_three,
               :interpreter_safe_bif_dispatch,
               :interpreter_debugged_ready_apply,
               :interpreter_debugged_command_dispatch,
               :interpreter_debugged_reply_apply,
               :interpreter_debugged_reply_eval,
               :interpreter_loader_worker,
               :interpreter_loader_envelope_decode,
               :interpreter_loader_abstract_decode,
               :interpreter_load_package,
               :interpreter_server_loader_call
             ])

    assert Enum.all?(dispositions.source_branches, &(&1.owner == "01.1.1.3.1.2"))
    assert dispositions.cross_owner == []

    assert Enum.any?(dispositions.unresolved_dynamic, &(&1.kind == :dynamic_apply))
    assert Enum.any?(dispositions.unresolved_dynamic, &(&1.kind == :dynamic_remote_dispatch))

    find_function = fn mfa ->
      dispositions.modules
      |> Enum.flat_map(& &1.dispositions)
      |> Enum.find(&(&1.mfa == mfa))
    end

    assert Enum.any?(find_function.("dbg_ieval:expr/3").sink_facts, &(&1.kind == :dynamic_apply))

    assert Enum.any?(
             find_function.("dbg_iload:store_module/4").sink_facts,
             &(&1.kind == :term_decoder)
           )

    assert Enum.any?(
             find_function.("dbg_debugged:reply/1").sink_facts,
             &(&1.kind == :dynamic_apply)
           )

    assert find_function.("dbg_ieval:eval/3").caller_input_origin =~ "int:eval/3"
    assert find_function.("dbg_iload:store_module/4").caller_input_origin =~ "int:load/2"
    assert Enum.all?(dispositions.unresolved_dynamic, &(&1.status == :unresolved_static_target))
  end

  @tag :debugger_remainder_ownership
  @tag :debugger_remainder_inventory
  test "assigned remainder universe has a fail-closed exact-lane reconciliation contract" do
    assert Code.ensure_loaded?(DebuggerSettings)

    assert function_exported?(DebuggerSettings, :assert_remainder_inventory!, 3),
           "the current remainder universe needs an exact-lane source, function, export, root, and owner reconciliation contract"
  end

  @tag :debugger_remainder_ownership
  @tag :debugger_remainder_inventory
  test "remainder inventory retains exact sources, private functions, graph sets and both owner namespaces",
       ctx do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)

    record = DebuggerSettings.records(evidence.lane.name)
    inventory = DebuggerSettings.assert_remainder_inventory!(ctx.graph, evidence, record)

    assert inventory.status == :verified
    assert inventory.lane == evidence.lane.name
    assert inventory.owner == "01.1.1.3.1.2"
    assert inventory.module_names == Enum.sort(DebuggerSettings.required_source_modules())
    assert inventory.modules != []

    assert Enum.all?(inventory.modules, fn module ->
             module.owner == "01.1.1.3.1.2" and module.source.origin == :installed and
               module.source.sha256 == module.source_assignment["sha256"] and
               module.function_count == length(module.functions) and
               module.export_count == length(module.exports) and
               Enum.all?(module.zero_hit_functions, &(&1 in module.functions)) and
               Enum.all?(module.private_functions, &(&1 in module.functions))
           end)

    original_root_ids =
      MapSet.new(
        inventory.original_roots,
        &{&1["app"], &1["module"], &1["function"], &1["arity"]}
      )

    observed_root_ids =
      MapSet.new(
        inventory.observed_roots,
        &{&1["app"], &1["module"], &1["function"], &1["arity"]}
      )

    assert original_root_ids == observed_root_ids
    assert inventory.interpreter_root_observations != []
    assert Enum.all?(inventory.interpreter_root_observations, &(&1["owner"] == "01.1.1.3.1.2"))
    assert inventory.overlaps != []

    assert inventory.overlap_occurrence_count ==
             Enum.sum(Enum.map(inventory.overlaps, &length(&1["occurrences"] || [])))

    assert MapSet.new(inventory.selected_roots) ==
             MapSet.new([
               {"debugger", "dbg_wx_mon", "start", 2},
               {"debugger", "dbg_wx_mon", "load_settings", 2},
               {"debugger", "dbg_wx_mon", "load_settings2", 2}
             ])

    [break_p] = inventory.source_branches
    assert break_p["owner"] == "01.1.1.3.1.1"
    assert break_p["completion"] == "pending"

    assert inventory.graph.full_edge_count == length(ctx.graph.full_edges)
    assert inventory.graph.full_reached_count == MapSet.size(ctx.graph.full_reached)
    assert inventory.graph.full_export_count == MapSet.size(ctx.graph.full_exported)
    assert inventory.graph.assigned_edge_count == length(inventory.graph.assigned_edges)
    assert inventory.graph.assigned_reached_count == length(inventory.graph.assigned_reached)
    assert inventory.graph.assigned_export_count == length(inventory.graph.assigned_exports)
    assert String.length(inventory.graph.full_edges_sha256) == 64
    assert String.length(inventory.graph.full_reached_sha256) == 64
    assert String.length(inventory.graph.full_exports_sha256) == 64
  end

  @tag :debugger_remainder_ownership
  @tag :debugger_remainder_inventory
  test "installed remainder source citations reject lane, path, digest, file, line and text drift" do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)

    %{records: rows} = DebuggerSettings.load_delegation!()

    source =
      Enum.find(
        rows,
        &(&1["t"] == "exact_source" and &1["lane"] == evidence.lane.name and
            &1["owner"] == "01.1.1.3.1.2")
      )

    module = source["module"]

    declaration =
      String.split(
        File.read!(
          Path.join(
            evidence.installed["debugger"],
            String.replace_prefix(source["source_path"], "debugger/", "")
          )
        ),
        "\n",
        trim: false
      )
      |> Enum.find_index(&String.contains?(&1, "-module(#{module}"))

    citation = %{line: declaration + 1, expected_text: "-module(#{module}"}

    assert DebuggerSettings.assert_remainder_source!(evidence, source, citation).origin ==
             :installed

    wrong_lane =
      Map.put(source, "lane", if(evidence.lane.name == "core", do: "floor", else: "core"))

    assert_raise ExUnit.AssertionError, ~r/exact_source row/, fn ->
      DebuggerSettings.assert_remainder_source!(evidence, wrong_lane, citation)
    end

    escaped_path = Map.put(source, "source_path", "debugger/src/../outside.erl")

    assert_raise ExUnit.AssertionError, ~r/installed source path/, fn ->
      DebuggerSettings.assert_remainder_source!(evidence, escaped_path, citation)
    end

    wrong_digest = Map.put(source, "sha256", String.duplicate("0", 64))

    assert_raise ExUnit.AssertionError, ~r/exact_source digest/, fn ->
      DebuggerSettings.assert_remainder_source!(evidence, wrong_digest, citation)
    end

    missing_source =
      source
      |> Map.put("module", "fablebook_missing_probe")
      |> Map.put("source_path", "debugger/src/fablebook_missing_probe.erl")

    assert_raise ExUnit.AssertionError, ~r/installed source read=enoent/, fn ->
      DebuggerSettings.assert_remainder_source!(evidence, missing_source, citation)
    end

    assert_raise ExUnit.AssertionError, ~r/source citation remedy=use an existing line/, fn ->
      DebuggerSettings.assert_remainder_source!(evidence, source, %{citation | line: 999_999})
    end

    assert_raise ExUnit.AssertionError,
                 ~r/source citation remedy=restore expected source text/,
                 fn ->
                   DebuggerSettings.assert_remainder_source!(evidence, source, %{
                     citation
                     | expected_text: "missing text"
                   })
                 end
  end

  @tag :debugger_remainder_ownership
  @tag :debugger_remainder_inventory
  @tag timeout: 180_000
  test "remainder inventory rejects omitted functions, exports, roots and duplicate identities",
       ctx do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)

    record = DebuggerSettings.records(evidence.lane.name)
    inventory = DebuggerSettings.assert_remainder_inventory!(ctx.graph, evidence, record)
    first_module = hd(inventory.modules).module
    inspection = Enum.find(ctx.graph.inspected, &(&1.module == first_module))
    [omitted_function | _] = inspection.function_mfas

    incomplete_inspection = %{
      ctx.graph
      | inspected:
          Enum.map(ctx.graph.inspected, fn current ->
            if current.module == first_module,
              do: %{current | function_mfas: List.delete(current.function_mfas, omitted_function)},
              else: current
          end)
    }

    assert_raise ExUnit.AssertionError, ~r/function universe/, fn ->
      DebuggerSettings.assert_remainder_inventory!(incomplete_inspection, evidence, record)
    end

    [omitted_export | _] =
      Enum.filter(
        ctx.graph.full_exported,
        &(Atom.to_string(elem(&1, 0)) in inventory.module_names)
      )

    incomplete_exports = %{
      ctx.graph
      | full_exported: MapSet.delete(ctx.graph.full_exported, omitted_export)
    }

    assert_raise ExUnit.AssertionError, fn ->
      DebuggerSettings.assert_remainder_inventory!(incomplete_exports, evidence, record)
    end

    loaded = DebuggerSettings.load_delegation!()

    omitted_root_rows =
      Enum.reject(loaded.records, fn row ->
        row["t"] == "root" and row["lane"] == evidence.lane.name and
          row["owner"] == "01.1.1.3.1.2"
      end)

    omitted_root_record =
      Map.merge(record, %{
        delegation_metadata: loaded.metadata,
        delegation_records: omitted_root_rows
      })

    assert_raise ExUnit.AssertionError, fn ->
      DebuggerSettings.assert_remainder_inventory!(ctx.graph, evidence, omitted_root_record)
    end

    [first_row | _] = loaded.records

    duplicated_record =
      Map.merge(record, %{
        delegation_metadata: loaded.metadata,
        delegation_records: loaded.records ++ [first_row]
      })

    assert_raise ExUnit.AssertionError, ~r/duplicate typed identities/, fn ->
      DebuggerSettings.assert_remainder_inventory!(ctx.graph, evidence, duplicated_record)
    end
  end

  @tag :debugger_remainder_ownership
  test "remainder source branch route edits are rejected by the current validator", ctx do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)

    record = DebuggerSettings.records(evidence.lane.name)
    target_id = :monitor_edit_variable_term_parser
    original = Enum.find(record.source_branches, &(&1.id == target_id))
    assert original != nil

    forged = %{
      record
      | source_branches:
          Enum.map(record.source_branches, fn branch ->
            if branch.id == target_id,
              do: %{branch | trace: "forged route with no source link"},
              else: branch
          end)
    }

    assert_raise ExUnit.AssertionError, ~r/branch route trace/, fn ->
      DebuggerSettings.assert_function_dispositions!(
        ctx.graph,
        evidence,
        forged,
        :monitor
      )
    end
  end

  @tag :debugger_remainder_ownership
  @tag timeout: 180_000
  test "current remainder functions, roots, branches, guards and exclusions reconcile", ctx do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)

    lane = evidence.lane.name
    record = DebuggerSettings.records(lane)

    group_results =
      Enum.map([:callbacks, :interpreter, :monitor, :trace], fn group ->
        result =
          DebuggerSettings.assert_function_dispositions!(
            ctx.graph,
            evidence,
            record,
            group
          )

        assert result.status == :verified
        {group, result}
      end)

    inventory = hd(group_results) |> elem(1) |> Map.fetch!(:inventory)

    function_dispositions =
      Enum.flat_map(group_results, fn {_group, result} ->
        Enum.flat_map(result.modules, & &1.dispositions)
      end)

    expected_function_names =
      inventory.modules
      |> Enum.flat_map(& &1.functions)
      |> MapSet.new()

    actual_function_names = MapSet.new(function_dispositions, & &1.mfa)

    assert length(function_dispositions) == MapSet.size(actual_function_names)
    assert actual_function_names == expected_function_names

    pending_function_names =
      MapSet.new([
        "dbg_icmd:break_p/4",
        "dbg_wx_mon:start/2",
        "dbg_wx_mon:load_settings/2",
        "dbg_wx_mon:load_settings2/2"
      ])

    actual_pending_function_names =
      function_dispositions
      |> Enum.filter(&(&1.completion == :pending_cross_owner))
      |> Enum.map(& &1.mfa)
      |> MapSet.new()

    assert actual_pending_function_names == pending_function_names

    assert Enum.all?(function_dispositions, fn disposition ->
             if disposition.mfa in pending_function_names do
               disposition.owner == "01.1.1.3.1.1" and
                 disposition.completion == :pending_cross_owner
             else
               disposition.owner == "01.1.1.3.1.2" and
                 disposition.completion == :source_disposed_static
             end
           end)

    tier = BannedCalls.banned_mfas()
    assert MapSet.subset?(MapSet.new(@debugger_remainder_guard_mfas), MapSet.new(tier))

    guarded_modules = MapSet.new(@debugger_remainder_guard_mfas, &elem(&1, 0))

    refute Enum.any?(tier, fn {module, function, arity} ->
             module in guarded_modules and function == :_ and arity == :_
           end),
           "the remainder routes must stay function-scoped rather than module-wide"

    debugger_roots =
      (inventory.original_roots ++ inventory.observed_roots)
      |> Enum.filter(&(&1["app"] == "debugger"))

    root_names =
      MapSet.new(debugger_roots, fn root ->
        {root["module"], root["function"], root["arity"]}
      end)

    graph_root_names =
      ctx.graph.pending_mfas
      |> Enum.filter(fn {module, function, arity} ->
        MapSet.member?(root_names, {Atom.to_string(module), Atom.to_string(function), arity})
      end)
      |> MapSet.new(fn {module, function, arity} ->
        {Atom.to_string(module), Atom.to_string(function), arity}
      end)

    assert graph_root_names == root_names

    function_mfas =
      ctx.graph.inspected
      |> Enum.filter(&(&1.app == "debugger" and &1.module in inventory.module_names))
      |> Enum.flat_map(& &1.function_mfas)
      |> MapSet.new()

    root_mfas =
      Enum.filter(ctx.graph.pending_mfas, fn {module, function, arity} ->
        MapSet.member?(root_names, {Atom.to_string(module), Atom.to_string(function), arity})
      end)

    branch_mfas = MapSet.new(record.source_branches, & &1.mfa)
    exclusion_universe = MapSet.new() |> MapSet.union(function_mfas)
    exclusion_universe = MapSet.union(exclusion_universe, MapSet.new(root_mfas))
    exclusion_universe = MapSet.union(exclusion_universe, branch_mfas)
    exclusion_universe_list = MapSet.to_list(exclusion_universe) |> Enum.sort()

    exclusion_matches = DebuggerSettings.exclusion_matches(exclusion_universe_list, @exclusions)

    assert :ok ==
             DebuggerSettings.assert_exclusion_witnesses!(
               exclusion_matches,
               ctx.graph,
               tier,
               BannedCalls.banned_names(),
               @exclusions
             )

    exact_injected =
      {{:mfa, {:dbg_wx_mon, :start, 2}}, :injected_exact_control,
       ["synthetic exact-exclusion control"]}

    [exact_match] = DebuggerSettings.exclusion_matches(exclusion_universe_list, [exact_injected])
    assert exact_match.matched_mfas == [{:dbg_wx_mon, :start, 2}]

    assert_raise ExUnit.AssertionError, ~r/no individual active removal witness/, fn ->
      DebuggerSettings.assert_exclusion_witnesses!(
        [exact_match],
        ctx.graph,
        tier,
        BannedCalls.banned_names(),
        [exact_injected]
      )
    end

    broad_injected = {{:dbg_wx_mon, :_}, :injected_broad_control, ["synthetic broad control"]}

    [broad_match | _] =
      DebuggerSettings.exclusion_matches(exclusion_universe_list, [broad_injected])

    assert_raise ExUnit.AssertionError, ~r/blanket or non-exact/, fn ->
      DebuggerSettings.assert_exclusion_witnesses!(
        [broad_match],
        ctx.graph,
        tier,
        BannedCalls.banned_names(),
        [broad_injected]
      )
    end

    incomplete_match = %{broad_match | matched_mfas: []}

    assert_raise ExUnit.AssertionError, ~r/incomplete matches/, fn ->
      DebuggerSettings.assert_exclusion_witnesses!(
        [incomplete_match],
        ctx.graph,
        tier,
        BannedCalls.banned_names(),
        [broad_injected]
      )
    end

    assert inventory.status == :verified
    assert inventory.module_names == Enum.sort(DebuggerSettings.required_source_modules())

    selected_root_ids =
      MapSet.new(record.roots, fn %{mfa: {module, function, arity}} ->
        {"debugger", Atom.to_string(module), Atom.to_string(function), arity}
      end)

    assert MapSet.new(inventory.selected_roots) == selected_root_ids

    if audit_path = System.get_env("FABLEBOOK_REMAINDER_AUDIT_OUT") do
      summary = %{
        lane: lane,
        module_count: length(inventory.modules),
        function_count: MapSet.size(expected_function_names),
        export_count: Enum.sum(Enum.map(inventory.modules, & &1.export_count)),
        original_root_count: length(inventory.original_roots),
        observed_root_count: length(inventory.observed_roots),
        newly_owned_observation_count: length(inventory.new_owned_observations),
        interpreter_root_observation_count: length(inventory.interpreter_root_observations),
        overlap_count: length(inventory.overlaps),
        overlap_occurrence_count: inventory.overlap_occurrence_count,
        source_branch_count: length(record.source_branches),
        function_completion_pending_count: MapSet.size(pending_function_names),
        function_completion_static_count:
          Enum.count(function_dispositions, &(&1.completion == :source_disposed_static)),
        unresolved_dynamic_counts:
          Map.new(group_results, fn {group, result} ->
            {Atom.to_string(group), length(result.unresolved_dynamic)}
          end),
        guard_entry_count: length(@debugger_remainder_guard_mfas),
        exclusion_universe_count: length(exclusion_universe_list),
        exclusion_match_count: length(exclusion_matches),
        exclusion_matches:
          Enum.map(exclusion_matches, fn match ->
            %{
              matcher: inspect(match.original_identity),
              matched_mfas: Enum.map(match.matched_mfas, &inspect/1)
            }
          end)
      }

      File.write!(audit_path, JSON.encode!(summary))
    end
  end
end
