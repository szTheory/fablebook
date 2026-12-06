defmodule Fablebook.Contract.TierSweepExclusionsTest do
  use Fablebook.Test.TierSweepCase, async: false

  alias Fablebook.Credo.BannedCalls
  alias Fablebook.Test.GuardAggregateEvidencePaths
  alias Fablebook.Test.GuardAggregateReconciliationEvidence
  alias Fablebook.Test.InetsTraceCoreEvidence
  alias Fablebook.Test.InetsTraceFloorEvidence
  alias Fablebook.Test.InetsTraceIntegrationEvidence
  alias Fablebook.Test.InstalledOtp
  alias Fablebook.Test.SweepEvidence
  alias Fablebook.Test.TierSweepSupport

  @boundary_exclusions TierSweepSupport.attribute(:boundary_exclusions)
  @call_name_exclusions TierSweepSupport.attribute(:call_name_exclusions)
  @cn006_expected_matches_by_lane TierSweepSupport.attribute(:cn006_expected_matches_by_lane)
  @creator_audit TierSweepSupport.attribute(:creator_audit)
  @creator_expected_lanes TierSweepSupport.attribute(:creator_expected_lanes)
  @ct_make_audit TierSweepSupport.attribute(:ct_make_audit)
  @ct_make_expected_mfas TierSweepSupport.attribute(:ct_make_expected_mfas)
  @ct_make_source_by_lane TierSweepSupport.attribute(:ct_make_source_by_lane)
  @elixir_apps TierSweepSupport.attribute(:elixir_apps)
  @exclusions TierSweepSupport.attribute(:exclusions)
  @floor_roots TierSweepSupport.attribute(:floor_roots)
  @leex_expected_mfas TierSweepSupport.attribute(:leex_expected_mfas)
  @leex_source_assertions_by_lane TierSweepSupport.attribute(:leex_source_assertions_by_lane)
  @logger_family_specs TierSweepSupport.attribute(:logger_family_specs)

  @tag :guard_aggregate_reconciliation
  @tag :guard_aggregate_reconciliation
  @tag :guard_aggregate_reconciliation_preflight
  test "aggregate input identities and references are complete before writes", ctx do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)
    lane = to_string(evidence.lane.name)
    ledger = original_identity_ledger!()

    delivery_receipts =
      Path.expand("../../.planning/references/PHASE-DELIVERIES.json", __DIR__)
      |> File.read!()
      |> Jason.decode!()
      |> Map.fetch!("phases")
      |> Enum.filter(&(&1["status"] == "merged" and &1["phase"] in ["1", "2"]))
      |> Enum.sort_by(&{&1["milestone"], &1["phase"]})

    rows = aggregate_identity_rows!(lane, ledger, ctx.graph.full_exported, delivery_receipts)
    ids = Enum.map(rows, & &1.identity.id)
    true_exported = ctx.graph.full_exported != MapSet.new()
    true = lane in ["core", "floor"]
    true = length(ids) == 226 and length(ids) == length(Enum.uniq(ids))
    true = Enum.take(ids, 3) == ["CN-001", "CN-002", "CN-003"]
    true = Enum.any?(rows, &(&1.replacement_live_mfas != []))

    true =
      Enum.all?(
        rows,
        &(&1.mapping_status == "complete" and &1.identity.current_replacement_refs != [])
      )

    true = true_exported
    ex010 = Enum.find(rows, &(&1.identity.id == "EX-010"))
    ex107 = Enum.find(rows, &(&1.identity.id == "EX-107"))

    true =
      ex010.delivered_scope_mfas ==
        InetsTraceIntegrationEvidence.selected_mfas() |> Enum.to_list() |> Enum.sort()

    true =
      ex107.delivered_scope_mfas ==
        Enum.sort([
          {:asn1ct_rtt, :assert_defined, 1},
          {:asn1ct_rtt, :code, 0},
          {:asn1ct_rtt, :dependencies, 1}
        ])
  end

  @tag :guard_aggregate_reconciliation
  @tag :guard_aggregate_reconciliation
  @tag :guard_aggregate_reconciliation_records
  test "one-row tracer preserves EX-010 identity and lane evidence", ctx do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)
    ledger = original_identity_ledger!()
    tier = BannedCalls.banned_mfas()
    records = InetsTraceIntegrationEvidence.lane_records()

    ExUnit.CaptureIO.capture_io(fn ->
      assert_inets_trace_audit!(ctx.graph, evidence, ledger, tier)
    end)

    lane = to_string(evidence.lane.name)
    identity = Enum.find(ledger.exclusions, &(Map.get(&1, "id", Map.get(&1, :id)) == "EX-010"))
    lane_record = Enum.find(records, &(Map.get(&1, "lane", Map.get(&1, :lane)) == lane))

    lane_evidence =
      Map.new([
        {"lane", Map.get(lane_record, "lane", Map.get(lane_record, :lane))},
        {"selected_function_evidence",
         Map.get(
           lane_record,
           "selected_function_evidence",
           Map.get(lane_record, :selected_function_evidence)
         )},
        {"reviews", Map.get(lane_record, "reviews", Map.get(lane_record, :reviews))},
        {"exact_sources",
         Map.get(lane_record, "exact_sources", Map.get(lane_record, :exact_sources))},
        {"matched_mfas",
         Map.get(lane_record, "matched_mfas", Map.get(lane_record, :matched_mfas))},
        {"delegate_edges",
         Map.get(lane_record, "delegate_edges", Map.get(lane_record, :delegate_edges))},
        {"remainder_mfas",
         Map.get(lane_record, "remainder_mfas", Map.get(lane_record, :remainder_mfas))}
      ])

    selected_mfas = InetsTraceIntegrationEvidence.selected_mfas() |> Enum.to_list()
    live_mfas = Enum.filter(selected_mfas, &MapSet.member?(ctx.graph.exported, &1))
    lock = if lane == "core", do: "mix.lock", else: "mix.floor.lock"

    delivery =
      Path.expand("../../.planning/references/PHASE-DELIVERIES.json", __DIR__)
      |> File.read!()
      |> Jason.decode!()
      |> Map.fetch!("phases")
      |> Enum.find(&(&1["milestone"] == "v0.2" and &1["phase"] == "1"))

    input = %{
      lane: lane,
      identity: identity,
      selected_mfas: selected_mfas,
      live_mfas: live_mfas,
      lane_evidence: lane_evidence,
      delivery: delivery,
      runtime: %{"elixir" => System.version(), "otp" => System.otp_release()},
      lock_sha256:
        :crypto.hash(:sha256, File.read!(Path.expand("../../#{lock}", __DIR__)))
        |> Base.encode16(case: :lower)
    }

    delivery_receipts =
      Path.expand("../../.planning/references/PHASE-DELIVERIES.json", __DIR__)
      |> File.read!()
      |> Jason.decode!()
      |> Map.fetch!("phases")
      |> Enum.filter(&(&1["status"] == "merged" and &1["phase"] in ["1", "2"]))
      |> Enum.sort_by(&{&1["milestone"], &1["phase"]})

    assert Enum.map(delivery_receipts, &{&1["milestone"], &1["phase"]}) ==
             [{"v0.2", "1"}, {"v0.3", "2"}]

    aggregate_rows =
      aggregate_identity_rows!(lane, ledger, ctx.graph.full_exported, delivery_receipts)

    expected_ids = Enum.map(ledger.exclusions ++ ledger.metadata, & &1.id)
    assert Enum.map(aggregate_rows, & &1.identity.id) == expected_ids
    full_exports = ctx.graph.full_exported |> Enum.sort()
    assert length(aggregate_rows) == 226

    record =
      GuardAggregateReconciliationEvidence.build_lane!(
        Map.merge(input, %{
          aggregate_rows: aggregate_rows,
          delivery_receipts: delivery_receipts,
          live_nonoriginal_entries: ledger.live_nonoriginal_entries,
          inventory_universe: %{
            "kind" => "full_installed_otp_elixir_dependency_exports",
            "lane" => lane,
            "count" => length(full_exports),
            "exported_mfas" => full_exports
          }
        })
      )

    assert :ok = GuardAggregateReconciliationEvidence.validate_lane!(record)

    assert :ok =
             GuardAggregateReconciliationEvidence.validate_aggregate_lane!(record)

    assert record["membership_join_complete"]
    assert record["source_join_complete"] == false
    assert length(record["identity_rows"]) == 226

    expected_identities =
      aggregate_rows |> Enum.map(& &1.identity) |> Jason.encode!() |> Jason.decode!()

    assert Enum.map(record["identity_rows"], & &1["identity"]) == expected_identities
    assert record["live_mfas"] != []
    assert record["candidate"] == nil
    assert record["stops"]["implementation_authorized"] == false

    ex107 = Enum.find(record["identity_rows"], &(&1["identity"]["id"] == "EX-107"))
    assert length(ex107["delivered_mfas"]) == 3
    assert length(ex107["live_mfas"]) == 177
    assert length(ex107["pending_after_delivered_and_historical_mfas"]) == 161

    first_row = hd(record["identity_rows"])

    assert_raise MatchError, fn ->
      GuardAggregateReconciliationEvidence.validate_aggregate_lane!(
        Map.update!(record, "identity_rows", &[hd(&1) | &1])
      )
    end

    assert_raise MatchError, fn ->
      mutated =
        Map.update!(record, "identity_rows", fn rows ->
          List.update_at(
            rows,
            0,
            &Map.update!(&1, "identity", fn identity -> Map.put(identity, "owner", "changed") end)
          )
        end)

      GuardAggregateReconciliationEvidence.validate_aggregate_lane!(mutated)
    end

    ex010_original = Enum.find(record["identity_rows"], &(&1["identity"]["id"] == "EX-010"))
    assert length(ex010_original["live_mfas"]) >= 2

    equal_count_mutation =
      Map.update!(record, "identity_rows", fn rows ->
        Enum.map(rows, fn row ->
          if row["identity"]["id"] == "EX-010" do
            Map.put(
              row,
              "live_mfas",
              GuardAggregateReconciliationEvidence.equal_count_mfa_mutation!(
                row["live_mfas"],
                ["synthetic", "different", 0]
              )
            )
          else
            row
          end
        end)
      end)

    ex010_mutated =
      Enum.find(equal_count_mutation["identity_rows"], &(&1["identity"]["id"] == "EX-010"))

    assert length(ex010_mutated["live_mfas"]) == length(ex010_original["live_mfas"])
    assert ex010_mutated["live_mfas"] != ex010_original["live_mfas"]

    assert_raise MatchError, fn ->
      GuardAggregateReconciliationEvidence.validate_aggregate_lane!(equal_count_mutation)
    end

    assert_raise MatchError, fn ->
      GuardAggregateReconciliationEvidence.validate_aggregate_lane!(
        Map.put(record, "lane", if(lane == "core", do: "floor", else: "core"))
      )
    end

    assert first_row["identity"]["id"] == "CN-001"

    if System.get_env("FABLEBOOK_GUARD_AGGREGATE_WRITE") == "1" do
      name =
        if lane == "core",
          do: "03-CORE-AGGREGATE-EVIDENCE.json",
          else: "03-FLOOR-AGGREGATE-EVIDENCE.json"

      path =
        GuardAggregateEvidencePaths.phase3_writable_evidence_dir!()
        |> Path.join(name)

      temporary = path <> ".tmp"
      File.write!(temporary, Jason.encode_to_iodata!(record, pretty: true) ++ [10])
      File.rename!(temporary, path)
    end
  end

  @tag :guard_aggregate_reconciliation
  @tag :guard_aggregate_reconciliation
  @tag :guard_aggregate_reconciliation_records
  test "tracer input and lane identities fail closed", ctx do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)
    ledger = original_identity_ledger!()
    identity = Enum.find(ledger.exclusions, &(Map.get(&1, "id", Map.get(&1, :id)) == "EX-010"))
    lane = to_string(evidence.lane.name)

    lane_evidence = %{
      "lane" => lane,
      "selected_function_evidence" => [],
      "reviews" => [],
      "exact_sources" => [],
      "matched_mfas" => [],
      "delegate_edges" => [],
      "remainder_mfas" => []
    }

    input = %{
      lane: lane,
      identity: identity,
      selected_mfas: [],
      live_mfas: [],
      lane_evidence: lane_evidence,
      delivery: %{"status" => "merged", "ci_run" => "receipt"},
      runtime: %{"elixir" => System.version(), "otp" => System.otp_release()},
      lock_sha256: String.duplicate("a", 64)
    }

    record = GuardAggregateReconciliationEvidence.build_lane!(input)

    assert_raise KeyError, fn ->
      GuardAggregateReconciliationEvidence.build_lane!(Map.delete(input, :delivery))
    end

    assert_raise MatchError, fn ->
      GuardAggregateReconciliationEvidence.validate_lane!(
        Map.put(record, "source_and_caller_evidence", Map.put(lane_evidence, "lane", "other"))
      )
    end

    assert_raise MatchError, fn ->
      GuardAggregateReconciliationEvidence.check_bundle!(
        [record, record, record],
        %{}
      )
    end

    assert MapSet.member?(
             ctx.graph.exported,
             hd(InetsTraceIntegrationEvidence.selected_mfas() |> Enum.to_list())
           )
  end

  @tag :guard_aggregate_reconciliation
  @tag :guard_aggregate_reconciliation_bundle
  test "two lane records reproduce the complete original-identity crosswalk" do
    directory = GuardAggregateEvidencePaths.phase3_evidence_dir!()

    core =
      directory |> Path.join("03-CORE-AGGREGATE-EVIDENCE.json") |> File.read!() |> Jason.decode!()

    floor =
      directory
      |> Path.join("03-FLOOR-AGGREGATE-EVIDENCE.json")
      |> File.read!()
      |> Jason.decode!()

    phase4_directory = GuardAggregateEvidencePaths.phase4_evidence_dir!()

    phase4_manifest_path = Path.join(phase4_directory, "04-PROVENANCE-MANIFEST.json")
    phase4_validation_path = Path.join(phase4_directory, "04-VALIDATION.json")
    phase4_review_path = Path.join(phase4_directory, "04-EVIDENCE-REVIEW.json")
    phase4_trace_path = Path.join(phase4_directory, "04-COVERAGE-CALLER-TRACE.json")
    phase4_digest_path = Path.join(phase4_directory, "04-SIZING-DIGEST-PROOF.json")
    phase4_manifest = phase4_manifest_path |> File.read!() |> Jason.decode!()
    phase4_validation = phase4_validation_path |> File.read!() |> Jason.decode!()
    phase4_review = phase4_review_path |> File.read!() |> Jason.decode!()
    phase4_trace = phase4_trace_path |> File.read!() |> Jason.decode!()
    phase4_digest = phase4_digest_path |> File.read!() |> Jason.decode!()

    phase4_associations_path =
      Path.join(phase4_directory, "04-TARGET-SOURCE-ASSOCIATIONS-ENV06.jsonl")

    phase4_gaps_path = Path.join(phase4_directory, "04-TYPED-GAPS-ENV06.jsonl")

    file_sha256 = fn path ->
      bytes = File.read!(path)
      :crypto.hash(:sha256, bytes) |> Base.encode16(case: :lower)
    end

    phase4_associations =
      phase4_associations_path
      |> File.stream!()
      |> Enum.reject(&(String.trim(&1) == ""))
      |> Enum.map(&Jason.decode!/1)

    phase4_typed_gaps =
      phase4_gaps_path
      |> File.stream!()
      |> Enum.with_index(1)
      |> Enum.map(fn {line, line_number} ->
        line |> Jason.decode!() |> Map.put("phase4_line", line_number)
      end)

    phase4_supplement = %{
      "schema" => "fablebook.phase4.keyed-evidence-supplement/1",
      "generation" => phase4_manifest["generation"],
      "status" =>
        if(phase4_validation["validation_passed"] and phase4_validation["full_package_valid"],
          do: "pass_with_open_gaps",
          else: "fail"
        ),
      "source_access" => phase4_manifest["source_access"],
      "record_partition_complete" =>
        phase4_trace["record_partition"]["status"] == "supported_consistent",
      "source_resolution" => phase4_trace["source_resolution"]["status"],
      "caller_closure" => phase4_trace["caller_closure"]["status"],
      "legacy_digest" => phase4_digest["legacy_recipe"]["status"],
      "candidate" => nil,
      "implementation_authorized" => false,
      "independent_review" => phase4_review["status"],
      "source_associations" => phase4_associations,
      "typed_gaps" => phase4_typed_gaps,
      "unknown_target_sets" =>
        Map.new(["core", "floor"], fn lane ->
          {lane, phase4_manifest["lanes"][lane]["unknown_baseline_target_ids"]}
        end),
      "producer_helper_source_identity" =>
        phase4_digest["supplement"]["canonical_payload"]["selector"][
          "helper_source_identity"
        ],
      "proof" => %{
        "manifest_sha256" => file_sha256.(phase4_manifest_path),
        "validation_sha256" => file_sha256.(phase4_validation_path),
        "review_sha256" => file_sha256.(phase4_review_path),
        "trace_sha256" => file_sha256.(phase4_trace_path),
        "trace_path" => GuardAggregateEvidencePaths.phase4_recorded_trace_path(),
        "digest_proof_sha256" => file_sha256.(phase4_digest_path),
        "supplement_digest" => phase4_digest["supplement"]["digest"]
      }
    }

    core_with_supplement =
      GuardAggregateReconciliationEvidence.attach_target_sources!(
        core,
        [],
        String.duplicate("a", 64),
        phase4_supplement
      )

    floor_with_supplement =
      GuardAggregateReconciliationEvidence.attach_target_sources!(
        floor,
        [],
        String.duplicate("a", 64),
        phase4_supplement
      )

    lane_report =
      GuardAggregateReconciliationEvidence.render_crosswalk!(
        core_with_supplement,
        floor_with_supplement
      )

    assert lane_report["source_join_complete"] == false

    report =
      GuardAggregateReconciliationEvidence.render_crosswalk!(
        core,
        floor,
        phase4_supplement
      )

    assert report["scope"] == "complete-original-ledger"
    assert report["membership_join_complete"]
    assert report["source_join_complete"] == false
    assert report["record_partition_complete"]
    assert report["source_resolution"] == "unresolved"
    assert report["caller_closure"] == "incomplete"
    assert report["target_source_coverage_complete"] == false
    assert report["caller_closure_complete"] == false
    assert report["legacy_digest"] == "unresolved"
    assert report["candidate"] == nil
    assert report["implementation_authorized"] == false
    assert report["phase4_supplement"]["typed_gap_count"] == 9_716
    assert length(report["rows"]) == 226
    assert is_map(report["source_crosswalk"])
    assert length(report["source_crosswalk"]["rows"]) == 452
    assert is_map(report["static_caller_crosswalk"])
    assert length(report["static_caller_crosswalk"]["rows"]) == 3_481

    assert :ok =
             GuardAggregateReconciliationEvidence.validate_target_sources!(
               core,
               phase4_supplement
             )

    assert :ok =
             GuardAggregateReconciliationEvidence.validate_static_callers!(
               floor,
               phase4_supplement
             )

    effective_core =
      GuardAggregateReconciliationEvidence.attach_target_sources!(
        core,
        [],
        String.duplicate("a", 64),
        phase4_supplement
      )

    assert effective_core["record_partition_complete"]
    assert effective_core["target_source_coverage_complete"] == false
    assert length(effective_core["phase4_unknown_target_sets"]) == 6

    assert GuardAggregateReconciliationEvidence.attach_static_callers!(
             floor,
             %{},
             phase4_supplement
           )["caller_closure_complete"] == false

    source_gap_index =
      Enum.find_index(
        phase4_typed_gaps,
        &(&1["lane"] == "core" and &1["domain"] == "source")
      )

    corrupt_supplement =
      Map.put(
        phase4_supplement,
        "typed_gaps",
        List.delete_at(phase4_typed_gaps, source_gap_index)
      )

    assert_raise MatchError, fn ->
      GuardAggregateReconciliationEvidence.render_crosswalk!(
        core,
        floor,
        corrupt_supplement
      )
    end

    stale_proof =
      put_in(
        phase4_supplement,
        ["proof", "digest_proof_sha256"],
        String.duplicate("0", 64)
      )

    assert_raise MatchError, fn ->
      GuardAggregateReconciliationEvidence.render_crosswalk!(core, floor, stale_proof)
    end

    stale_gap_generation =
      Map.update!(phase4_supplement, "typed_gaps", fn [gap | rest] ->
        [Map.put(gap, "generation", "stale-generation") | rest]
      end)

    assert_raise MatchError, fn ->
      GuardAggregateReconciliationEvidence.render_crosswalk!(core, floor, stale_gap_generation)
    end

    stale_gap_input =
      Map.update!(phase4_supplement, "typed_gaps", fn [gap | rest] ->
        [Map.put(gap, "input_sha256", String.duplicate("0", 64)) | rest]
      end)

    assert_raise MatchError, fn ->
      GuardAggregateReconciliationEvidence.render_crosswalk!(core, floor, stale_gap_input)
    end

    stale_gap_pointer =
      Map.update!(phase4_supplement, "typed_gaps", fn [gap | rest] ->
        [Map.put(gap, "input_pointer", "/identity_rows/999") | rest]
      end)

    assert_raise MatchError, fn ->
      GuardAggregateReconciliationEvidence.render_crosswalk!(core, floor, stale_gap_pointer)
    end

    assert :ok =
             GuardAggregateReconciliationEvidence.check_bundle!(
               [core, floor],
               report,
               phase4_supplement
             )

    lane_record_sha256s =
      Map.new([{"core", core}, {"floor", floor}], fn {lane, _record} ->
        path = Path.join(directory, "03-#{String.upcase(lane)}-AGGREGATE-EVIDENCE.json")
        bytes = File.read!(path)
        {lane, :crypto.hash(:sha256, bytes) |> Base.encode16(case: :lower)}
      end)

    keyed_evidence_path = Path.join(directory, "03-03-KEYED-EVIDENCE.json")
    keyed_evidence = keyed_evidence_path |> File.read!() |> Jason.decode!()

    membership_set_metadata =
      Map.new(["core", "floor"], fn lane ->
        complement = keyed_evidence["lanes"][lane]["pending_complement"]

        {lane,
         %{
           "original_live_mfas" => complement["original_live_mfas"],
           "delivered_scope_mfas" => complement["delivered_scope_mfas"],
           "pending_complement" => %{
             "unique_mfas" => complement["unique_mfas"],
             "canonical_mfa_set_sha256" => complement["canonical_mfa_set_sha256"]
           }
         }}
      end)

    measurements = %{
      "membership_set_metadata" => membership_set_metadata,
      "method" => "direct_count_only_api",
      "model" => "gpt-6-luna",
      "endpoint" => "POST /v1/responses/input_tokens",
      "context_payload_sha256" =>
        "d794963538c8459e203f416d60882e1eee3c7429c381825d061aab89dad3d2eb",
      "task1_span_payload_sha256" =>
        "393a1fc7dcab55d86644ab4f3e49341a7321b02589b75be9d525582aec07c875",
      "combined_payload_sha256" =>
        "6fa45eff7d6fac8c0fababf36ce9858e810632cc294d34ec66d7f8005dd9d36b",
      "context_tokens" => 35_202,
      "task1_source_tokens" => 8_023,
      "task2_source_tokens" => 0,
      "combined_tokens" => 43_310,
      "framing_tokens" => 85,
      "output_tokens" => 5_000,
      "cushion_tokens" => 2_000,
      "reserve_tokens" => 31_000,
      "working_tokens" => 50_310,
      "total_tokens" => 81_310,
      "source_file_count" => 2,
      "task_count" => 2,
      "plan_count" => 5,
      "effort_upper_working_days" => 3,
      "lane_record_sha256s" => lane_record_sha256s,
      "task2_reuse_receipt" => %{
        "schedule_sha256" => "20a4489ca75b33c86e5b50e67787ecb78b39ca2cf84616df43ab2dc338a23313",
        "sizing_input_sha256" =>
          "96763b2312124fa5109a204bd51063cd425bbda60c83930e32e27557e8f3711a",
        "context_tokens" => 41_459,
        "context_payload_sha256" =>
          "23a3758e6aa1bffd98a88cec3c22768b3ddaaf85cc1b55cc32cd5e71b8312a84",
        "context_plus_reuse_tokens" => 41_634,
        "combined_payload_sha256" =>
          "561305eb66edc64a23e497249a455878751c30f310f503abf35ca6f716701e03",
        "reused_task1_span_tokens" => 8_023,
        "new_source_body_reads" => 0,
        "working_tokens" => 56_657,
        "total_tokens" => 87_657,
        "report_bytes_selected" => 730,
        "report_sha256" => "662cdcb1f88c3fe5e266ad18f0fdf804b947891852178e8afac8a67196964dd4"
      }
    }

    sizing_core =
      GuardAggregateReconciliationEvidence.attach_static_callers!(
        core,
        nil,
        phase4_supplement
      )

    sizing_floor =
      GuardAggregateReconciliationEvidence.attach_static_callers!(
        floor,
        nil,
        phase4_supplement
      )

    sizing =
      GuardAggregateReconciliationEvidence.build_sizing_record!(
        sizing_core,
        sizing_floor,
        measurements
      )

    assert :ok = GuardAggregateReconciliationEvidence.validate_sizing!(sizing)
    assert sizing["candidate"] == nil
    assert sizing["candidates"] == []
    assert sizing["evidence_complete"] == false
    assert sizing["candidate_fit"]["context_tokens"] == nil
    assert sizing["candidate_fit"]["source_tokens"] == nil
    assert sizing["implementation_authorized"] == false
    assert sizing["actual_library_collision"] == nil
    assert sizing["forward_effort"]["upper_bound_working_days"] == nil
    assert sizing["forward_effort"]["status"] == "unknown_fails_closed"
    assert sizing["forward_effort"]["items"] != []
    assert sizing["owner_decision"]["no_later_work_authorized"]

    stale_sizing =
      put_in(
        sizing,
        ["measurements", "lane_record_sha256s", "core"],
        String.duplicate("0", 64)
      )

    assert {:error, :stale_lane_record} =
             GuardAggregateReconciliationEvidence.validate_sizing!(stale_sizing)

    Enum.each(["core", "floor"], fn lane ->
      expected = membership_set_metadata[lane]["pending_complement"]
      actual = sizing["lane_records"][lane]["membership"]["pending_complement"]
      assert actual["count"] == expected["unique_mfas"]
      assert actual["canonical_mfa_set_sha256"] == expected["canonical_mfa_set_sha256"]
    end)

    if System.get_env("FABLEBOOK_GUARD_AGGREGATE_SIZING_WRITE") == "1" do
      sizing_path = Path.join(directory, "03-SIZING.json")
      temporary_sizing = sizing_path <> ".tmp"
      File.write!(temporary_sizing, Jason.encode_to_iodata!(sizing, pretty: true))
      File.rename!(temporary_sizing, sizing_path)
    end

    path = Path.join(directory, "03-RECONCILIATION.md")

    if System.get_env("FABLEBOOK_GUARD_AGGREGATE_REPORT_WRITE") == "1" do
      measurements = sizing["measurements"]

      content = [
        "# Phase 03 aggregate reconciliation\n\n",
        "All original exclusion and lane-metadata identities are joined across the pinned core and floor inventories. Source join remains open; candidate selection is null.\n\n",
        "## Candidate sizing\n\n",
        "Candidate: null. Target-source and caller/delegate evidence gaps remain open, so candidate-specific source, context, and effort fit are unmeasured.\n\n",
        "The fresh execution-context count is #{measurements["context_tokens"]} context tokens, #{measurements["task1_source_tokens"]} Task 1 span tokens, and #{measurements["combined_tokens"]} combined tokens. With 5,000 output tokens and 2,000 cushion, projected working use is #{measurements["working_tokens"]}/69,000; adding the fixed 31,000 reserve gives #{measurements["total_tokens"]}/100,000.\n\n",
        "Implementation remains unauthorized; aggregate gate is open; Walking Skeleton is blocked; SEC-01 is Pending.\n\n",
        "## Forward effort and owner decision\n\n",
        "The three-working-day upper-bound gate is not established: candidate effort remains unknown while both lane source and caller closure are incomplete.\n\n",
        Enum.map(sizing["forward_effort"]["items"], fn item ->
          "- #{item["work"]} Upper bound: unknown. Blocker: #{item["blocked_by"]}.\n"
        end),
        "\nIndependent review is bounded to two passes; hosted CI and delivery waits are separate from active effort. Historical observations are non-certifying.\n\n",
        "Owner choice: review the complete rejoin and no-candidate result, then separately authorize bounded evidence-closure work, or approve a scoped remedy/reconsider the strategy. This plan authorizes no later increment, phase, disposition, or implementation.\n\n",
        "```json\n",
        Jason.encode_to_iodata!(report, pretty: true),
        "\n```\n"
      ]

      temporary = path <> ".tmp"
      File.write!(temporary, content)
      File.rename!(temporary, path)
    end

    stored = File.read!(path)
    assert String.contains?(stored, Jason.encode!(report["generation"]))
    assert String.contains?(stored, "## Candidate sizing")
    assert String.contains?(stored, "Candidate: null")
    assert String.contains?(stored, "## Forward effort and owner decision")
    assert String.contains?(stored, "This plan authorizes no later increment")

    assert :ok =
             GuardAggregateReconciliationEvidence.check_bundle!(
               [core, floor],
               report,
               phase4_supplement
             )
  end

  @tag :guard_aggregate_reconciliation
  @tag :guard_aggregate_reconciliation_sources
  test "target source links preserve exact identities and enumerate every gap" do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)
    lane = to_string(evidence.lane.name)

    directory = GuardAggregateEvidencePaths.phase3_evidence_dir!()

    path = Path.join(directory, "03-#{String.upcase(lane)}-AGGREGATE-EVIDENCE.json")
    original = path |> File.read!() |> Jason.decode!()

    enriched =
      GuardAggregateReconciliationEvidence.attach_target_sources!(
        original,
        evidence.manifest["files"],
        SweepEvidence.archive_sha256()
      )

    assert enriched["membership_sha256"] == original["membership_sha256"]
    assert enriched["identity_rows"] == original["identity_rows"]

    assert GuardAggregateReconciliationEvidence.validate_target_sources!(enriched) ==
             :ok

    expected_targets =
      Enum.reduce(enriched["identity_rows"], 0, fn row, count ->
        count + length(row["live_mfas"])
      end)

    assert Enum.count(enriched["target_source_associations"], &(&1["mfa"] != nil)) ==
             expected_targets

    ex010_refs =
      Enum.filter(enriched["target_source_associations"], fn association ->
        association["identity_id"] == "EX-010" and
          association["status"] == "cited_static_evidence"
      end)

    assert length(ex010_refs) == 2
    assert enriched["target_source_gaps"] != []

    Enum.each(enriched["target_source_records"], fn source ->
      assert source["status"] == "source_identity_verified_by_locked_archive"
      assert source["citations"] != []

      Enum.each(source["citations"], fn citation ->
        resolved = SweepEvidence.resolve!(evidence, hd(citation))
        assert resolved.sha256 == source["sha256"]
      end)
    end)

    [first_source | other_sources] = enriched["target_source_records"]

    assert_raise MatchError, fn ->
      other_lane = if lane == "core", do: "floor", else: "core"

      changed = %{
        enriched
        | "target_source_records" => [Map.put(first_source, "lane", other_lane) | other_sources]
      }

      GuardAggregateReconciliationEvidence.validate_target_sources!(changed)
    end

    assert_raise MatchError, fn ->
      changed = %{
        enriched
        | "target_source_records" => [
            Map.put(first_source, "sha256", String.duplicate("0", 64)) | other_sources
          ]
      }

      GuardAggregateReconciliationEvidence.validate_target_sources!(changed)
    end

    assert_raise MatchError, fn ->
      changed = %{
        enriched
        | "target_source_records" => [first_source, first_source | other_sources]
      }

      GuardAggregateReconciliationEvidence.validate_target_sources!(changed)
    end

    assert_raise MatchError, fn ->
      changed = %{
        enriched
        | "target_source_associations" => tl(enriched["target_source_associations"])
      }

      GuardAggregateReconciliationEvidence.validate_target_sources!(changed)
    end

    assert_raise SweepEvidence.Error, fn ->
      SweepEvidence.resolve!(evidence, "../unsafe/file.erl:1")
    end

    if System.get_env("FABLEBOOK_GUARD_AGGREGATE_WRITE") == "1" do
      write_directory = GuardAggregateEvidencePaths.phase3_writable_evidence_dir!()
      write_path = Path.join(write_directory, Path.basename(path))
      temporary = write_path <> ".tmp"
      File.write!(temporary, Jason.encode_to_iodata!(enriched, pretty: true))
      File.rename!(temporary, write_path)

      core =
        write_directory
        |> Path.join("03-CORE-AGGREGATE-EVIDENCE.json")
        |> File.read!()
        |> Jason.decode!()

      floor =
        write_directory
        |> Path.join("03-FLOOR-AGGREGATE-EVIDENCE.json")
        |> File.read!()
        |> Jason.decode!()

      if Enum.all?([core, floor], &(&1["target_source_coverage_complete"] == true)) and
           System.get_env("FABLEBOOK_GUARD_AGGREGATE_REPORT_WRITE") == "1" do
        report =
          GuardAggregateReconciliationEvidence.render_crosswalk!(core, floor)

        report =
          GuardAggregateReconciliationEvidence.with_source_crosswalk!(
            report,
            [core, floor]
          )

        report_path = Path.join(write_directory, "03-RECONCILIATION.md")

        content = [
          "# Phase 03 aggregate reconciliation\n\n",
          "All original exclusion and lane-metadata identities are joined across the pinned core and floor inventories. Source links and gaps are keyed per lane/row/MFA; candidate selection remains null.\n\n",
          "```json\n",
          Jason.encode_to_iodata!(report, pretty: true),
          "\n```\n"
        ]

        temporary_report = report_path <> ".tmp"
        File.write!(temporary_report, content)
        File.rename!(temporary_report, report_path)
      end
    end
  end

  @tag :guard_aggregate_reconciliation
  @tag :guard_aggregate_reconciliation_records
  test "source join completeness follows gaps" do
    e = GuardAggregateReconciliationEvidence
    id = %{id: "EX-010", identity_class: :exclusion, owner: "m", current_replacement_refs: ["r"]}

    ev = fn lane ->
      %{
        lane: lane,
        selected_function_evidence: [],
        reviews: [],
        exact_sources: [],
        matched_mfas: [],
        delegate_edges: [],
        remainder_mfas: []
      }
    end

    build = fn lane, ms ->
      row = %{
        identity: id,
        baseline_mfas: [],
        original_live_mfas: ms,
        replacement_live_mfas: ms,
        delivered_scope_mfas: [],
        mapping_status: "complete"
      }

      r =
        e.build_lane!(%{
          lane: lane,
          identity: id,
          selected_mfas: ms,
          live_mfas: ms,
          lane_evidence: ev.(lane),
          delivery: %{status: :merged, ci_run: "x"},
          runtime: %{},
          lock_sha256: String.duplicate("a", 64),
          aggregate_rows: [row],
          delivery_receipts: [%{}, %{}],
          inventory_universe: %{"exported_mfas" => ms, count: max(length(ms), 1)},
          live_nonoriginal_entries: %{}
        })

      e.attach_target_sources!(r, [], String.duplicate("b", 64))
    end

    with_caller_gap = fn record, lane ->
      gap = %{
        "key" => "caller-gap:fixture-#{lane}",
        "lane" => lane,
        "identity_id" => "EX-010",
        "mfa" => nil,
        "reason" => "current_graph_reconciliation_missing",
        "remedy" => "Fixture keeps caller closure explicitly incomplete."
      }

      caller_evidence = %{
        "schema" => "guard-aggregate-static-caller-evidence/1",
        "lane" => lane,
        "graph_observation" => %{"scope" => "test fixture"},
        "edges" => [],
        "source_records" => [],
        "records" => [],
        "required_evidence_gaps" => [gap],
        "complete" => false,
        "recommendation_gate" => false
      }

      record
      |> Map.put("static_caller_evidence", caller_evidence)
      |> Map.put("required_evidence_gaps", [gap])
    end

    c = build.("core", [])
    assert c["target_source_gaps"] == [] and c["source_join_complete"]
    assert hd(c["target_source_associations"])["status"] == "not_applicable"
    g = build.("core", [["p", "f", 0]])
    assert g["target_source_gaps"] != [] and not g["source_join_complete"]

    floor = build.("floor", []) |> with_caller_gap.("floor")
    complete_source_core = with_caller_gap.(c, "core")
    crosswalk = e.render_crosswalk!(complete_source_core, floor)
    assert crosswalk["source_join_complete"]
  end

  @tag :guard_aggregate_reconciliation
  @tag :guard_aggregate_reconciliation_callers
  test "caller graph records preserve exact observations and explicit gaps" do
    module = GuardAggregateReconciliationEvidence
    Code.ensure_loaded!(module)
    assert function_exported?(module, :attach_static_callers!, 2)

    if function_exported?(module, :attach_static_callers!, 2) do
      evidence = SweepEvidence.source_roots!()
      on_exit(fn -> File.rm_rf!(evidence.archive_root) end)
      lane = to_string(evidence.lane.name)

      directory = GuardAggregateEvidencePaths.phase3_evidence_dir!()

      record_path = Path.join(directory, "03-#{String.upcase(lane)}-AGGREGATE-EVIDENCE.json")
      original = record_path |> File.read!() |> Jason.decode!()

      sourced =
        module.attach_target_sources!(
          original,
          evidence.manifest["files"],
          SweepEvidence.archive_sha256()
        )

      graph_path =
        Path.expand(
          "../../.planning/milestones/v0.2-phases/01-bounded-guard-continuation/01-GRAPH-OBSERVATIONS.json",
          __DIR__
        )

      graph_bytes = File.read!(graph_path)
      graph_document = Jason.decode!(graph_bytes)

      graph_observation =
        graph_document
        |> Map.fetch!("lanes")
        |> Map.fetch!(lane)
        |> Map.put("lane", lane)
        |> Map.put("observation_path", Path.relative_to(graph_path, File.cwd!()))
        |> Map.put(
          "observation_sha256",
          :crypto.hash(:sha256, graph_bytes) |> Base.encode16(case: :lower)
        )

      enriched =
        GuardAggregateReconciliationEvidence.attach_static_callers!(
          sourced,
          graph_observation
        )

      caller_evidence = enriched["static_caller_evidence"]
      records = caller_evidence["records"]
      known = Enum.filter(records, &(&1["identity_id"] == "EX-010"))

      assert enriched["membership_sha256"] == original["membership_sha256"]
      assert enriched["identity_rows"] == original["identity_rows"]

      assert length(records) ==
               Enum.sum(Enum.map(original["identity_rows"], &length(&1["live_mfas"])))

      assert Enum.any?(known, &(&1["mfa"] == ["inets", "enable_trace", 2]))
      assert Enum.any?(known, &(&1["mfa"] == ["inets", "enable_trace", 3]))
      assert Enum.all?(known, &(&1["status"] == "observed_scoped_graph"))
      assert Enum.all?(known, &(&1["observed_outgoing_edges"] != []))
      assert Enum.all?(known, &(&1["delegate_paths"] != []))

      assert Enum.all?(caller_evidence["edges"], fn edge ->
               is_binary(edge["caller_source_key"]) and is_binary(edge["callee_source_key"]) and
                 is_binary(edge["delegate_path_key"]) and
                 edge["callee_arity"] == "linked_from_scoped_delegate" and edge["citations"] != []
             end)

      assert caller_evidence["required_evidence_gaps"] != []
      assert caller_evidence["recommendation_gate"] == false
      assert enriched["candidate"] == nil
      assert enriched["aggregate_gate"] == "open"
      assert enriched["implementation_authorized"] == false
      assert enriched["sec_01"] == "Pending"
      assert enriched["walking_skeleton"] == "blocked"

      other_lane = if lane == "core", do: "floor", else: "core"

      assert_raise MatchError, fn ->
        GuardAggregateReconciliationEvidence.attach_static_callers!(
          sourced,
          Map.put(graph_observation, "lane", other_lane)
        )
      end

      missing_edges = Map.put(graph_observation, "active_projection_edges", [])

      missing_edge_record =
        GuardAggregateReconciliationEvidence.attach_static_callers!(sourced, missing_edges)

      assert Enum.any?(
               missing_edge_record["static_caller_evidence"]["records"],
               fn caller_record ->
                 caller_record["identity_id"] == "EX-010" and
                   "selected_graph_edges_missing" in Enum.map(
                     caller_record["gaps"],
                     & &1["reason"]
                   )
               end
             )

      duplicated_permuted =
        Map.update!(graph_observation, "active_projection_edges", fn edges ->
          [hd(edges) | Enum.reverse(edges)]
        end)

      permuted_record =
        GuardAggregateReconciliationEvidence.attach_static_callers!(
          sourced,
          duplicated_permuted
        )

      assert permuted_record["static_caller_evidence"]["edges"] == caller_evidence["edges"]

      cycle_edge = %{
        "module" => "inets_trace",
        "function" => "enable",
        "arity" => 2,
        "callee_module" => "inets",
        "callee_function" => "enable_trace",
        "callee_arity" => 2,
        "kind" => "active_edge"
      }

      cycle_graph =
        Map.update!(graph_observation, "active_projection_edges", fn edges ->
          [cycle_edge | edges]
        end)

      cycle_record =
        GuardAggregateReconciliationEvidence.attach_static_callers!(sourced, cycle_graph)

      assert Enum.count(
               cycle_record["static_caller_evidence"]["edges"],
               &(&1["cycle_marker"] == "two_edge_cycle")
             ) == 2

      no_delegate_record =
        put_in(sourced, ["source_and_caller_evidence", "delegate_edges"], [])
        |> then(
          &GuardAggregateReconciliationEvidence.attach_static_callers!(&1, graph_observation)
        )

      assert Enum.any?(
               no_delegate_record["static_caller_evidence"]["required_evidence_gaps"],
               fn gap ->
                 gap["reason"] == "delegate_path_provenance_missing"
               end
             )

      invalid_gaps =
        put_in(enriched, ["static_caller_evidence", "required_evidence_gaps"], [])

      assert_raise MatchError, fn ->
        GuardAggregateReconciliationEvidence.validate_static_callers!(invalid_gaps)
      end

      if System.get_env("FABLEBOOK_GUARD_AGGREGATE_CALLER_WRITE") == "1" do
        for output_lane <- ["core", "floor"] do
          output_path =
            Path.join(directory, "03-#{String.upcase(output_lane)}-AGGREGATE-EVIDENCE.json")

          output_record = output_path |> File.read!() |> Jason.decode!()

          output_observation =
            graph_document
            |> Map.fetch!("lanes")
            |> Map.fetch!(output_lane)
            |> Map.put("lane", output_lane)
            |> Map.put("observation_path", Path.relative_to(graph_path, File.cwd!()))
            |> Map.put(
              "observation_sha256",
              :crypto.hash(:sha256, graph_bytes) |> Base.encode16(case: :lower)
            )

          enriched_record =
            GuardAggregateReconciliationEvidence.attach_static_callers!(
              output_record,
              output_observation
            )

          temporary = output_path <> ".tmp"
          File.write!(temporary, Jason.encode_to_iodata!(enriched_record, pretty: true))
          File.rename!(temporary, output_path)
        end

        core =
          directory
          |> Path.join("03-CORE-AGGREGATE-EVIDENCE.json")
          |> File.read!()
          |> Jason.decode!()

        floor =
          directory
          |> Path.join("03-FLOOR-AGGREGATE-EVIDENCE.json")
          |> File.read!()
          |> Jason.decode!()

        report = module.render_crosswalk!(core, floor)
        report = module.with_source_crosswalk!(report, [core, floor])
        report = module.with_static_caller_crosswalk!(report, [core, floor])
        :ok = module.check_bundle!([core, floor], report)

        report_path = Path.join(directory, "03-RECONCILIATION.md")

        content = [
          "# Phase 03 aggregate reconciliation\n\n",
          "Lane and row membership is preserved. Caller edges below are scoped to saved graph observations; missing graph/source/callback provenance remains explicit and blocks recommendation. Dynamic and native boundaries remain unproven.\n\n",
          "```json\n",
          Jason.encode_to_iodata!(report, pretty: true),
          "\n```\n"
        ]

        temporary_report = report_path <> ".tmp"
        File.write!(temporary_report, content)
        File.rename!(temporary_report, report_path)
      end
    end
  end

  @tag :guard_aggregate_reconciliation
  test "caller-chain index preserves duplicate edges and lowest caller arity" do
    start_mfa = {:fablebook_index_target, :run, 9}
    caller = {:fablebook_index_middle, :route}
    sink = {:fablebook_index_sink, :stop}

    parent = %{
      {:fablebook_index_target, :run} => caller,
      caller => sink,
      sink => nil
    }

    edges = [
      {{:fablebook_index_middle, :route, 3}, sink},
      {{:fablebook_index_middle, :route, 1}, sink},
      {{:fablebook_index_middle, :route, 1}, sink},
      {{:fablebook_index_middle, :route, 0}, {:fablebook_index_other, :stop}}
    ]

    expected_index =
      edges
      |> Enum.group_by(
        fn {{module, function, _arity}, next} -> {{module, function}, next} end,
        fn {caller_mfa, _next} -> caller_mfa end
      )
      |> Map.new(fn {key, candidates} ->
        caller_mfa =
          candidates
          |> Enum.uniq()
          |> Enum.sort_by(fn {module, function, arity} ->
            {Atom.to_string(module), Atom.to_string(function), arity}
          end)
          |> List.first()

        {key, caller_mfa}
      end)

    assert caller_chain_index(edges) == expected_index

    assert caller_chain(parent, start_mfa, caller_chain_index(edges)) == [
             start_mfa,
             {:fablebook_index_middle, :route, 1}
           ]

    assert caller_chain(
             %{{:fablebook_index_target, :run} => nil},
             start_mfa,
             caller_chain_index([])
           ) == [
             start_mfa
           ]

    assert_raise RuntimeError, ~r/installed OTP inventory caller-chain edge missing/, fn ->
      caller_chain(parent, start_mfa, caller_chain_index([]))
    end
  end

  @tag :guard_aggregate_reconciliation
  test "sizing validation fails closed on unknown limits and incomplete candidate evidence" do
    module = GuardAggregateReconciliationEvidence

    measurement = %{
      "context_tokens" => 52_000,
      "task1_source_tokens" => 10_000,
      "task2_source_tokens" => 0,
      "combined_tokens" => 62_000,
      "output_tokens" => 5_000,
      "cushion_tokens" => 2_000,
      "reserve_tokens" => 31_000,
      "source_file_count" => 5,
      "task_count" => 3,
      "plan_count" => 5,
      "effort_upper_working_days" => 3
    }

    base = %{
      "measurements" => measurement,
      "candidate" => nil,
      "candidates" => [],
      "evidence_complete" => false,
      "source_join_complete" => false,
      "caller_closure_complete" => false,
      "global_gaps" => ["source_or_caller_evidence_incomplete"],
      "lanes" => %{},
      "actual_library_collision" => nil
    }

    assert :ok = module.validate_sizing!(base)

    assert {:error, :measurement_unknown} =
             module.validate_sizing!(put_in(base, ["measurements", "context_tokens"], nil))

    assert {:error, :context_limit_exceeded} =
             module.validate_sizing!(put_in(base, ["measurements", "context_tokens"], 52_001))

    assert {:error, :source_limit_exceeded} =
             module.validate_sizing!(
               put_in(base, ["measurements", "task1_source_tokens"], 10_001)
             )

    assert {:error, :working_limit_exceeded} =
             module.validate_sizing!(put_in(base, ["measurements", "combined_tokens"], 62_001))

    assert {:error, :combined_count_underreported} =
             module.validate_sizing!(put_in(base, ["measurements", "combined_tokens"], 61_999))

    assert {:error, :reserve_mismatch} =
             module.validate_sizing!(put_in(base, ["measurements", "reserve_tokens"], 30_999))

    assert {:error, :reserve_mismatch} =
             module.validate_sizing!(put_in(base, ["measurements", "reserve_tokens"], 31_001))

    assert {:error, :task2_source_reads_not_zero} =
             module.validate_sizing!(put_in(base, ["measurements", "task2_source_tokens"], 1))

    assert {:error, :measurement_unknown} =
             module.validate_sizing!(put_in(base, ["measurements", "context_tokens"], -1))

    assert {:error, :working_limit_exceeded} =
             module.validate_sizing!(
               put_in(base, ["measurements", "combined_tokens"], 1_000_000_000_000_000_000_000)
             )

    assert :ok =
             module.validate_sizing!(
               base
               |> put_in(["measurements", "context_tokens"], 51_999)
               |> put_in(["measurements", "task1_source_tokens"], 9_999)
             )

    assert {:error, :source_file_limit_exceeded} =
             module.validate_sizing!(put_in(base, ["measurements", "source_file_count"], 6))

    assert {:error, :task_count_out_of_range} =
             module.validate_sizing!(put_in(base, ["measurements", "task_count"], 4))

    assert {:error, :plan_count_out_of_range} =
             module.validate_sizing!(put_in(base, ["measurements", "plan_count"], 6))

    assert {:error, :effort_limit_exceeded} =
             module.validate_sizing!(
               put_in(base, ["measurements", "effort_upper_working_days"], 4)
             )

    candidate = %{
      "core" => [{:core_target, :run, 1}],
      "floor" => [{:floor_target, :run, 1}]
    }

    incomplete_candidate = %{
      base
      | "candidate" => candidate,
        "candidates" => [candidate]
    }

    assert {:error, :candidate_requires_complete_evidence} =
             module.validate_sizing!(incomplete_candidate)

    complete = %{
      base
      | "evidence_complete" => true,
        "source_join_complete" => true,
        "caller_closure_complete" => true,
        "actual_library_collision" => false,
        "global_gaps" => [],
        "candidate" => candidate,
        "candidates" => [candidate],
        "lanes" => %{
          "core" => %{
            "original_live_mfas" => [{:core_target, :run, 1}, {:core_target, :run, 2}],
            "delivered_scope_mfas" => [{:core_target, :run, 2}],
            "pending_mfas" => [{:core_target, :run, 1}]
          },
          "floor" => %{
            "original_live_mfas" => [{:floor_target, :run, 1}],
            "delivered_scope_mfas" => [],
            "pending_mfas" => [{:floor_target, :run, 1}]
          }
        }
    }

    assert :ok = module.validate_sizing!(complete)

    collision = %{complete | "actual_library_collision" => true}
    assert {:error, :actual_library_collision} = module.validate_sizing!(collision)

    overlap = put_in(complete, ["candidate", "core"], [{:core_target, :run, 2}])
    overlap = put_in(overlap, ["candidates", Access.at(0), "core"], [{:core_target, :run, 2}])
    assert {:error, :delivered_overlap} = module.validate_sizing!(overlap)

    empty_scope = put_in(complete, ["candidate", "core"], [])
    empty_scope = put_in(empty_scope, ["candidates", Access.at(0), "core"], [])
    assert {:error, :empty_candidate_scope} = module.validate_sizing!(empty_scope)

    two_candidates = %{complete | "candidates" => [candidate, candidate]}
    assert {:error, :candidate_cardinality_exceeded} = module.validate_sizing!(two_candidates)
  end

  @tag :audit_readiness
  test "discovers and traces a compile-only app outside historical active membership", ctx do
    dir =
      Path.join(
        System.tmp_dir!(),
        "fablebook-inventory-probe-#{System.unique_integer([:positive])}"
      )

    File.mkdir_p!(dir)
    on_exit(fn -> File.rm_rf!(dir) end)

    otp_lib = Path.join(dir, "lib")
    app = "mix_pruned_probe"
    app_atom = :mix_pruned_probe
    module = :fablebook_inventory_pruned_probe
    install_probe_app!(otp_lib, app, app_atom, "1.2.3", module)

    installed = InstalledOtp.discover!(otp_lib)

    discovered = Enum.find(installed, &(&1.app == app))

    assert discovered != nil, "installation discovery omitted #{app}"
    assert discovered.version == "1.2.3"
    assert Enum.any?(discovered.beams, &(&1.module == Atom.to_string(module)))
    assert :code.is_loaded(module) == false

    known = Enum.find(ctx.graph.discovered, &(&1.app == "kernel"))
    assert known != nil, "installed discovery omitted kernel"
    assert Enum.any?(known.beams, &(&1.module == "application"))

    inspected = InstalledOtp.inspect!([discovered], lane: ctx.graph.lane.name)
    {:ok, _} = :xref.start(:inventory_probe, xref_mode: :functions)

    try do
      :ok = :xref.set_default(:inventory_probe, warnings: false, verbose: false, builtins: true)

      ingested =
        InstalledOtp.add_directory!(:inventory_probe, discovered, lane: ctx.graph.lane.name)

      missing_source_ref = "src/#{Atom.to_string(module)}.erl"

      [source_app] =
        InstalledOtp.source_inventory!(
          [discovered],
          [%{hd(inspected) | source: missing_source_ref}],
          lane: ctx.graph.lane.name
        )

      assert source_app.source_dir_status == "missing"
      assert source_app.missing_source_beams == 1

      assert [
               %{source: ^missing_source_ref, status: "missing", bytes: nil}
             ] = source_app.beams

      assert InstalledOtp.assert_parity!(
               [discovered],
               inspected,
               ingested,
               ctx.graph.lane.name
             ) == :ok

      receipt = %{
        lane: ctx.graph.lane,
        lock_sha256: ctx.graph.lock_sha256,
        discovered: [discovered],
        inspected: inspected,
        ingested: ingested
      }

      lines = InstalledOtp.receipt_lines(receipt)
      verified = InstalledOtp.verify_receipt_lines!(lines)
      assert verified.lane == ctx.graph.lane.name
      assert Enum.any?(verified.beams, &(&1["module"] == Atom.to_string(module)))

      assert_raise InstalledOtp.Error, ~r/identity_parity/, fn ->
        InstalledOtp.assert_parity!(
          [discovered],
          inspected,
          [],
          ctx.graph.lane.name
        )
      end
    after
      :stopped = :xref.stop(:inventory_probe)
    end
  end

  test "full installed graph preserves the historical active view and exposes pending apps",
       ctx do
    graph = ctx.graph
    discovered_apps = MapSet.new(graph.discovered, & &1.app)
    historical_apps = MapSet.new(graph.historical_active_otp_apps)

    active_ct_exports =
      graph.exported
      |> Enum.filter(&(elem(&1, 0) == :ct_make))
      |> MapSet.new()

    assert MapSet.subset?(historical_apps, discovered_apps)
    assert graph.pending_apps != []
    assert Enum.all?(graph.pending_apps, &(not MapSet.member?(historical_apps, &1.app)))
    assert Enum.any?(graph.pending_apps, &(&1.app == "common_test"))
    refute "common_test" in graph.historical_active_otp_apps
    assert MapSet.member?(graph.active_modules, :ct_make)
    refute Enum.any?(graph.pending_modules, &(&1.module_atom == :ct_make))
    assert active_ct_exports == MapSet.new(@ct_make_expected_mfas)
    assert MapSet.subset?(graph.historical_active_exported, graph.exported)
    assert MapSet.subset?(MapSet.new(graph.historical_active_edges), MapSet.new(graph.edges))
    assert MapSet.size(graph.exported) > MapSet.size(graph.historical_active_exported)

    active_apps =
      graph.active_membership
      |> Enum.filter(&(&1["kind"] == "active_app"))
      |> Enum.map(& &1["app"])
      |> MapSet.new()

    expected_active_apps =
      graph.historical_active_otp_apps ++
        Enum.map(@elixir_apps, &Atom.to_string/1) ++ graph.closure

    assert active_apps == MapSet.new(expected_active_apps)

    refute Enum.any?(graph.active_membership, fn row ->
             row["kind"] == "active_app" and row["app"] == "common_test"
           end)

    assert Enum.any?(graph.active_membership, fn row ->
             row["kind"] == "active_module" and row["app"] == "common_test" and
               row["module"] == "ct_make"
           end)

    assert MapSet.subset?(graph.historical_active_exported, graph.full_exported)
    assert MapSet.subset?(MapSet.new(graph.historical_active_edges), MapSet.new(graph.full_edges))
    assert MapSet.size(graph.historical_active_modules) > 0
  end

  @tag :audit_readiness
  test "full installed BEAM identities reject omissions before accepting selected source", ctx do
    graph = ctx.graph

    discovered_apps = MapSet.new(graph.discovered, & &1.app)
    app_roots = InstalledOtp.app_roots!(:code.lib_dir() |> to_string(), lane: graph.lane.name)
    app_root_names = MapSet.new(app_roots, & &1.app)

    discovered_beam_apps =
      graph.discovered |> Enum.filter(&(&1.beams != [])) |> MapSet.new(& &1.app)

    inspected_apps = MapSet.new(graph.inspected, & &1.app)
    ingested_apps = MapSet.new(graph.ingested, & &1.app)

    assert discovered_apps == app_root_names
    assert discovered_beam_apps == inspected_apps
    assert discovered_beam_apps == ingested_apps

    first = hd(graph.inspected)
    omitted = Enum.reject(graph.inspected, &(&1.app == first.app and &1.module == first.module))

    error =
      assert_raise InstalledOtp.Error, fn ->
        InstalledOtp.assert_parity!(graph.discovered, omitted, graph.ingested, graph.lane.name)
      end

    assert error.reason == :identity_parity
    assert error.detail.lane == graph.lane.name
    assert Exception.message(error) =~ first.module

    assert :ok =
             InstalledOtp.assert_parity!(
               graph.discovered,
               graph.inspected,
               graph.ingested,
               graph.lane.name
             )

    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)
    resolved = SweepEvidence.resolve!(evidence, "kernel/src/file.erl:1")

    assert resolved.line == 1
    assert resolved.origin in [:installed, :archive]
    assert resolved.sha256 =~ ~r/^[a-f0-9]{64}$/
  end

  @tag :audit_readiness
  test "source evidence rejects a wrong runtime patch before resolving citations" do
    error =
      assert_raise Fablebook.Test.SweepEvidence.Error, fn ->
        SweepEvidence.lane!(%{elixir: "1.20.4", otp: "29.1.1"})
      end

    assert error.reason == :runtime_identity
  end

  @tag :audit_readiness
  test "source evidence resolves the caller-file atom trace on the exact running lane" do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)
    resolved = SweepEvidence.resolve!(evidence, "kernel/src/file.erl:1")

    assert resolved.line == 1
    assert resolved.sha256 =~ ~r/^[a-f0-9]{64}$/
    assert resolved.origin in [:installed, :archive]
    assert evidence.lane.otp in ["29.1.2", "27.3.4.9"]

    trailing = SweepEvidence.resolve!(evidence, "kernel/src/inet_config.erl:1")
    data = File.read!(trailing.path)
    assert String.ends_with?(data, "\n\n")
    last_line = length(String.split(data, "\n")) - 1
    assert SweepEvidence.resolve!(evidence, "kernel/src/inet_config.erl:#{last_line}").text == ""

    trace =
      if evidence.lane.name == "core" do
        [
          {"kernel/src/file.erl:2314", "path_consult(Path, File)"},
          {"kernel/src/file.erl:2317", "consult_stream(Fd)"},
          {"kernel/src/file.erl:2905", "io:read(Fd"},
          {"stdlib/src/io.erl:765", "erl_scan,tokens"},
          {"stdlib/src/erl_scan.erl:788", "list_to_atom(Wcs)"}
        ]
      else
        [
          {"kernel/src/file.erl:2304", "path_consult(Path, File)"},
          {"kernel/src/file.erl:2307", "consult_stream(Fd)"},
          {"kernel/src/file.erl:2895", "io:read(Fd"},
          {"stdlib/src/io.erl:734", "erl_scan,tokens"},
          {"stdlib/src/erl_scan.erl:761", "list_to_atom(Wcs)"}
        ]
      end

    for {citation, expected} <- trace do
      assert SweepEvidence.resolve!(evidence, citation).text =~ expected
    end

    assert SweepEvidence.resolve!(evidence, "elixir/src/elixir_aliases.erl:1").origin == :archive
  end

  test "ct_make four-export caller, default and load traces resolve from exact sources", ctx do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)
    lane = evidence.lane.name
    expected = Map.fetch!(@ct_make_source_by_lane, lane)
    otp_ref = evidence.manifest["refs"][lane]["otp"] |> Enum.at(1)
    records = Enum.filter(@ct_make_audit, &(&1.lane == lane))

    source =
      Enum.find(
        evidence.manifest["files"],
        &(&1["path"] == "#{lane}/common_test/src/ct_make.erl")
      )

    assert source["lane"] == lane
    assert source["source_path"] == "common_test/src/ct_make.erl"
    assert source["sha256"] == expected.sha256
    assert source["status"] == "present"
    assert source["url"] =~ "/#{otp_ref}/lib/common_test/src/ct_make.erl"

    assert MapSet.new(Enum.map(records, &hd(&1.matched_mfas))) ==
             MapSet.new(@ct_make_expected_mfas)

    assert MapSet.new(
             ctx.graph.full_exported
             |> Enum.filter(&(elem(&1, 0) == :ct_make))
           ) == MapSet.new(@ct_make_expected_mfas)

    for record <- records, {citation, expected_source} <- record.citations do
      resolved = SweepEvidence.resolve!(evidence, citation)
      assert resolved.origin in [:archive, :installed], citation
      assert resolved.sha256 == expected.sha256, citation
      assert resolved.text =~ expected_source, citation
    end
  end

  test "CT audit maps each export and rejects incomplete matches, sources and redundant retention",
       ctx do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)
    records = @ct_make_audit
    tier = BannedCalls.banned_mfas()
    names = BannedCalls.banned_names()

    assert_ct_make_audit!(records, ctx.graph, tier, evidence)

    lane_records = Enum.filter(records, &(&1.lane == evidence.lane.name))
    record = Enum.find(lane_records, &(&1.matched_mfas == [{:ct_make, :all, 0}]))
    record_index = Enum.find_index(records, &(&1.original_id == record.original_id))

    assert_raise ExUnit.AssertionError, fn ->
      assert_ct_make_audit!(
        Enum.reject(records, &(&1.original_id == record.original_id)),
        ctx.graph,
        tier,
        evidence
      )
    end

    wrong_lane = %{record | lane: "wrong-lane"}
    missing_mfa = %{record | matched_mfas: []}
    two_tuple = %{record | matched_mfas: [{:ct_make, :all}]}
    missing_verdict = %{record | verdict: :unreviewed}
    missing_citations = %{record | citations: []}

    for malformed <- [wrong_lane, missing_mfa, two_tuple, missing_verdict, missing_citations] do
      assert_raise ExUnit.AssertionError, fn ->
        assert_ct_make_audit!(
          List.replace_at(records, record_index, malformed),
          ctx.graph,
          tier,
          evidence
        )
      end
    end

    missing_source = %{
      record
      | citations: [{"common_test/src/ct_make.erl:999999", "all() ->"}]
    }

    assert_raise SweepEvidence.Error, ~r/source_line/, fn ->
      SweepEvidence.resolve!(evidence, "common_test/src/ct_make.erl:999999")
    end

    assert_raise ExUnit.AssertionError, fn ->
      assert_ct_make_audit!(
        List.replace_at(records, record_index, missing_source),
        ctx.graph,
        tier,
        evidence
      )
    end

    omitted_tier = Enum.reject(tier, &(&1 == {:ct_make, :all, 0}))

    assert_raise ExUnit.AssertionError, fn ->
      assert_ct_make_audit!(records, ctx.graph, omitted_tier, evidence)
    end

    redundant_retention =
      {{:mfa, {:ct_make, :all, 0}}, :private_front, [hd(record.citations) |> elem(0)]}

    assert_raise ExUnit.AssertionError, fn ->
      assert_ct_make_audit!(
        records,
        ctx.graph,
        tier,
        evidence,
        @exclusions ++ [redundant_retention]
      )
    end

    for mfa <- @ct_make_expected_mfas do
      assert mfa in undisposed(ctx.graph, Enum.reject(tier, &(&1 == mfa)), names),
             "removing only #{inspect(mfa)} must expose that previously covered front"
    end
  end

  @tag :cn001
  test "original exclusion and lane metadata identities remain lossless and owned" do
    ledger = original_identity_ledger!()
    assert_original_identity_ledger!(ledger, ledger)

    assert length(ledger.exclusions) == 221

    assert Enum.frequencies_by(ledger.exclusions, & &1.table) == %{
             "CN" => 6,
             "EX" => 182,
             "BD" => 33
           }

    assert length(ledger.metadata) == 5
    assert Enum.frequencies_by(ledger.metadata, & &1.table) == %{"CN-LANE" => 1, "BD-LANE" => 4}

    sampled = Enum.filter(ledger.exclusions, &(&1.semantic_status != :pending))

    assert MapSet.new(Enum.map(sampled, & &1.id)) ==
             MapSet.new([
               "CN-001",
               "CN-002",
               "CN-003",
               "CN-004",
               "CN-005",
               "CN-006",
               "BD-002",
               "EX-159",
               "EX-165",
               "EX-010"
             ])

    assert Enum.count(ledger.exclusions, &(&1.semantic_status == :pending)) == 211

    assert Enum.all?(
             ledger.metadata,
             &(&1.owner == "01.1.1.4" and &1.semantic_status == :pending)
           )

    cn001 = Enum.find(ledger.exclusions, &(&1.id == "CN-001"))
    cn005 = Enum.find(ledger.exclusions, &(&1.id == "CN-005"))
    cn006 = Enum.find(ledger.exclusions, &(&1.id == "CN-006"))
    ex165 = Enum.find(ledger.exclusions, &(&1.id == "EX-165"))
    cn_lane_001 = Enum.find(ledger.metadata, &(&1.id == "CN-LANE-001"))

    assert cn001.identity_class == :exclusion
    assert cn_lane_001.identity_class == :lane_metadata
    assert cn_lane_001.table == "CN-LANE"
    assert cn_lane_001.original_entry_raw == "{{Mix.Compilers.Protocol, [:compile]}, :latest}"
    assert cn_lane_001.original_matcher_raw == "{Mix.Compilers.Protocol, [:compile]}"
    assert cn_lane_001.lane_payload_raw == ":latest"
    assert cn_lane_001.current_replacement_refs == ["source:CN-LANE:1"]
    refute cn001.id == cn_lane_001.id

    assert cn005.semantic_status == :calibrated_retained
    assert cn005.owner == "01.1.1.5"
    assert cn006.semantic_status == :cn006_retained
    assert cn006.owner == "01.1.1.6"
    assert cn006.current_replacement_refs == [current_call_name_ref!({:re, [:compile]})]
    assert ex165.semantic_status == :leex_replaced_by_tier
    assert ex165.owner == "01.1.1.14"
    assert ex165.original_matcher_raw == "{:leex, [:file]}"
    assert ex165.original_reason_raw == ":compiler_pass"

    assert Map.new(ex165.lane_matches, fn {lane, matches} -> {lane, MapSet.new(matches)} end) ==
             Map.new(@creator_expected_lanes, fn lane ->
               {lane, MapSet.new(["leex:file/1", "leex:file/2"])}
             end)

    assert ex165.current_replacement_refs == ["creator:EX-165:core", "creator:EX-165:floor"]

    assert Enum.all?(ledger.exclusions, fn row ->
             row.remaining_semantic_owner == "01.1.1.4" and row.current_replacement_refs != []
           end)

    assert Enum.all?(ledger.exclusions, fn row ->
             expected_owner =
               case row.id do
                 "CN-001" ->
                   "01.1.1.13"

                 id when id in ["CN-002", "CN-003", "CN-006"] ->
                   "01.1.1.6"

                 "CN-004" ->
                   "01.1.1.13"

                 id when id in ["CN-005", "BD-002", "EX-159"] ->
                   "01.1.1.5"

                 "EX-165" ->
                   "01.1.1.14"

                 "EX-010" ->
                   "v0.2/1"

                 _id ->
                   "01.1.1.4"
               end

             row.owner == expected_owner
           end)

    omitted = %{ledger | exclusions: List.delete_at(ledger.exclusions, 0)}

    assert_raise ExUnit.AssertionError, fn ->
      assert_original_identity_ledger!(omitted, ledger)
    end

    omitted_lane_metadata = %{
      ledger
      | metadata: Enum.reject(ledger.metadata, &(&1.id == "CN-LANE-001"))
    }

    assert_raise ExUnit.AssertionError, fn ->
      assert_original_identity_ledger!(omitted_lane_metadata, ledger)
    end

    duplicate = %{ledger | exclusions: [hd(ledger.exclusions) | ledger.exclusions]}

    assert_raise ExUnit.AssertionError, fn ->
      assert_original_identity_ledger!(duplicate, ledger)
    end

    same_count_substitution =
      update_in(ledger.exclusions, fn rows ->
        List.update_at(rows, 4, &%{&1 | id: "CN-999"})
      end)

    assert_raise ExUnit.AssertionError, fn ->
      assert_original_identity_ledger!(same_count_substitution, ledger)
    end

    wrong_owner =
      update_in(ledger.exclusions, fn rows ->
        List.update_at(rows, 0, &%{&1 | owner: "01.1.1.5"})
      end)

    assert_raise ExUnit.AssertionError, fn ->
      assert_original_identity_ledger!(wrong_owner, ledger)
    end

    wrong_payload =
      update_in(ledger.exclusions, fn rows ->
        List.update_at(rows, 0, &%{&1 | original_reason_raw: ":pure_data"})
      end)

    assert_raise ExUnit.AssertionError, fn ->
      assert_original_identity_ledger!(wrong_payload, ledger)
    end

    metadata_as_exclusion =
      update_in(ledger.metadata, fn rows ->
        List.update_at(rows, 0, &%{&1 | identity_class: :exclusion})
      end)

    assert_raise ExUnit.AssertionError, fn ->
      assert_original_identity_ledger!(metadata_as_exclusion, ledger)
    end
  end

  test "calibration documents bind complete selected exact-lane evidence and recorded source review",
       ctx do
    root = Path.expand("../..", __DIR__)

    phase_dir =
      Path.join(
        root,
        ".planning/milestones/v0.1-phases/01.1.1.5-complete-atom-creator-fronts-and-audit-calibration"
      )

    calibration_path = Path.join(phase_dir, "01.1.1.5-CALIBRATION.md")
    validation_path = Path.join(phase_dir, "01.1.1.5-VALIDATION.md")
    summary_path = Path.join(phase_dir, "01.1.1.5-03-SUMMARY.md")
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)
    ledger = original_identity_ledger!()
    assert_original_identity_ledger!(ledger, ledger)

    calibration_text = File.read!(calibration_path)
    validation_text = File.read!(validation_path)
    summary_text = File.read!(summary_path)
    calibration = single_json_comment!(calibration_text, "fablebook.calibration-evidence")
    validation = single_json_comment!(validation_text, "fablebook.calibration-evidence")
    review = single_json_comment!(summary_text, "fablebook.review-effort")
    reviewed_revision = summary_reviewed_revision!(summary_text)

    assert_calibration_artifact_binding!(
      calibration,
      validation,
      review,
      reviewed_revision,
      ctx.graph,
      evidence,
      ledger,
      root
    )

    lane = evidence.lane.name
    expected_mfas = expected_sample_matches!(ctx.graph, ledger, lane)

    bad_mfa =
      update_in(calibration, ["lanes", lane, "matched_mfas", "CN-005"], fn mfas ->
        ["Elixir.Regex:compile/999" | tl(mfas)]
      end)

    expect_calibration_rejected!(
      bad_mfa,
      bad_mfa,
      review,
      reviewed_revision,
      ctx.graph,
      evidence,
      ledger,
      root
    )

    bad_source =
      update_in(calibration, ["lanes", lane, "sources", Access.at(0)], fn source ->
        %{source | "path" => "kernel/src/not-the-matched-source.erl"}
      end)

    expect_calibration_rejected!(
      bad_source,
      bad_source,
      review,
      reviewed_revision,
      ctx.graph,
      evidence,
      ledger,
      root
    )

    bad_total =
      put_in(
        calibration,
        ["lanes", lane, "source_bytes"],
        calibration["lanes"][lane]["source_bytes"] + 1
      )

    expect_calibration_rejected!(
      bad_total,
      bad_total,
      review,
      reviewed_revision,
      ctx.graph,
      evidence,
      ledger,
      root
    )

    bad_runtime = put_in(calibration, ["lanes", lane, "otp"], "0.0.0")

    expect_calibration_rejected!(
      bad_runtime,
      bad_runtime,
      review,
      reviewed_revision,
      ctx.graph,
      evidence,
      ledger,
      root
    )

    ref_index =
      Enum.find_index(
        calibration["lanes"][lane]["evidence_refs"],
        &String.starts_with?(&1, "source:")
      )

    bad_ref =
      update_in(calibration, ["lanes", lane, "evidence_refs", Access.at(ref_index)], fn _ ->
        "source:kernel/src/missing.erl:1"
      end)

    expect_calibration_rejected!(
      bad_ref,
      bad_ref,
      review,
      reviewed_revision,
      ctx.graph,
      evidence,
      ledger,
      root
    )

    bad_review_ref =
      update_in(calibration, ["lanes", lane, "evidence_refs"], fn refs ->
        Enum.map(
          refs,
          &String.replace(
            &1,
            "01.1.1.5-03-SUMMARY.md#fablebook.review-effort/",
            "missing.md#fablebook.review-effort/"
          )
        )
      end)

    expect_calibration_rejected!(
      bad_review_ref,
      bad_review_ref,
      review,
      reviewed_revision,
      ctx.graph,
      evidence,
      ledger,
      root
    )

    assert_raise ExUnit.AssertionError, ~r/exactly one fablebook\.review-effort marker/, fn ->
      single_json_comment!(
        String.replace(summary_text, ~r/^<!-- fablebook\.review-effort: .* -->\n?/m, ""),
        "fablebook.review-effort"
      )
    end

    assert_raise ExUnit.AssertionError, ~r/valid JSON/, fn ->
      single_json_comment!(
        String.replace(
          summary_text,
          ~r/(?<=fablebook\.review-effort: ).*(?= -->)/,
          "{malformed}"
        ),
        "fablebook.review-effort"
      )
    end

    core_intervals = review["lanes"]["core"]["intervals"]

    overlapped_review =
      put_in(
        review,
        ["lanes", "core", "intervals", Access.at(1), "start_ns"],
        hd(core_intervals)["end_ns"] - 1
      )

    expect_calibration_rejected!(
      calibration,
      validation,
      overlapped_review,
      reviewed_revision,
      ctx.graph,
      evidence,
      ledger,
      root
    )

    incomplete_review =
      update_in(review, ["lanes", "core", "intervals", Access.at(0), "sample_ids"], fn ids ->
        List.delete(ids, "EX-159")
      end)

    expect_calibration_rejected!(
      calibration,
      validation,
      incomplete_review,
      reviewed_revision,
      ctx.graph,
      evidence,
      ledger,
      root
    )

    bad_archive =
      put_in(
        review,
        ["lanes", lane, "provenance", "source_archive_sha256"],
        String.duplicate("0", 64)
      )

    expect_calibration_rejected!(
      calibration,
      validation,
      bad_archive,
      reviewed_revision,
      ctx.graph,
      evidence,
      ledger,
      root
    )

    bad_source_digest =
      put_in(
        review,
        ["lanes", lane, "provenance", "source_set_sha256"],
        String.duplicate("0", 64)
      )

    expect_calibration_rejected!(
      calibration,
      validation,
      bad_source_digest,
      reviewed_revision,
      ctx.graph,
      evidence,
      ledger,
      root
    )

    bad_review_seconds =
      put_in(
        calibration,
        ["lanes", lane, "review_seconds"],
        calibration["lanes"][lane]["review_seconds"] + 1.0
      )

    expect_calibration_rejected!(
      bad_review_seconds,
      bad_review_seconds,
      review,
      reviewed_revision,
      ctx.graph,
      evidence,
      ledger,
      root
    )

    bad_review_method = put_in(calibration, ["lanes", lane, "review_method"], "CI and wait time")

    expect_calibration_rejected!(
      bad_review_method,
      bad_review_method,
      review,
      reviewed_revision,
      ctx.graph,
      evidence,
      ledger,
      root
    )

    assert Map.new(expected_mfas) == calibration["lanes"][lane]["matched_mfas"]
  end

  test "CN-005 and BD-002 audit complete exact-lane matchers with source-backed removal witnesses",
       ctx do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)
    ledger = original_identity_ledger!()
    records = calibration_records!(ctx.graph, evidence, ledger)

    assert_calibration_records!(records, ctx.graph, evidence, ledger)
    assert Enum.count(records, &(&1.original_id == "CN-005")) == 1
    assert Enum.count(records, &(&1.original_id == "BD-002")) == 1
    assert Enum.all?(records, &(&1.removal_witness != [] and &1.overlap_mfas == []))

    lane_record = Enum.find(records, &(&1.original_id == "CN-005"))
    omitted_match = %{lane_record | matched_mfas: tl(lane_record.matched_mfas)}

    assert_raise ExUnit.AssertionError, fn ->
      assert_calibration_records!(
        List.replace_at(
          records,
          Enum.find_index(records, &(&1.original_id == "CN-005")),
          omitted_match
        ),
        ctx.graph,
        evidence,
        ledger
      )
    end

    omitted_arity =
      Map.update!(lane_record, :matched_mfas, fn mfas ->
        Enum.map(mfas, fn
          "Elixir.Regex:compile/2" -> "Elixir.Regex:compile/1"
          mfa -> mfa
        end)
      end)

    assert_raise ExUnit.AssertionError, fn ->
      assert_calibration_records!(
        List.replace_at(
          records,
          Enum.find_index(records, &(&1.original_id == "CN-005")),
          omitted_arity
        ),
        ctx.graph,
        evidence,
        ledger
      )
    end

    wrong_lane = %{lane_record | lane: if(lane_record.lane == "core", do: "floor", else: "core")}

    assert_raise ExUnit.AssertionError, fn ->
      assert_calibration_records!(
        List.replace_at(
          records,
          Enum.find_index(records, &(&1.original_id == "CN-005")),
          wrong_lane
        ),
        ctx.graph,
        evidence,
        ledger
      )
    end

    missing_citation = %{lane_record | citations: tl(lane_record.citations)}

    assert_raise ExUnit.AssertionError, fn ->
      assert_calibration_records!(
        List.replace_at(
          records,
          Enum.find_index(records, &(&1.original_id == "CN-005")),
          missing_citation
        ),
        ctx.graph,
        evidence,
        ledger
      )
    end

    false_safe = %{lane_record | verdict: "caller-controlled text is safe"}

    assert_raise ExUnit.AssertionError, fn ->
      assert_calibration_records!(
        List.replace_at(
          records,
          Enum.find_index(records, &(&1.original_id == "CN-005")),
          false_safe
        ),
        ctx.graph,
        evidence,
        ledger
      )
    end

    vacuous_witness = %{lane_record | removal_witness: []}

    assert_raise ExUnit.AssertionError, fn ->
      assert_calibration_records!(
        List.replace_at(
          records,
          Enum.find_index(records, &(&1.original_id == "CN-005")),
          vacuous_witness
        ),
        ctx.graph,
        evidence,
        ledger
      )
    end

    overlap = %{lane_record | overlap_mfas: lane_record.matched_mfas}

    assert_raise ExUnit.AssertionError, fn ->
      assert_calibration_records!(
        List.replace_at(
          records,
          Enum.find_index(records, &(&1.original_id == "CN-005")),
          overlap
        ),
        ctx.graph,
        evidence,
        ledger
      )
    end
  end

  test "EX-165 core caller path resolves to Leex filename and action atom sinks" do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)

    caller_sources =
      Enum.filter(
        evidence.manifest["files"],
        &(&1["source_path"] == "mix/lib/mix/tasks/compile.leex.ex")
      )

    assert Enum.map(caller_sources, & &1["lane"]) |> Enum.sort() == ~w(core floor)

    archive_only_core = %{
      evidence
      | lane: %{evidence.lane | name: "core"},
        installed:
          evidence.installed
          |> Map.put("mix", Path.join(evidence.archive_root, "missing-mix"))
          |> Map.put("parsetools", Path.join(evidence.archive_root, "missing-parsetools"))
    }

    citations = Map.fetch!(@leex_source_assertions_by_lane, "core")

    for {citation, expected_line} <- citations do
      source = SweepEvidence.resolve!(archive_only_core, citation)
      assert source.origin == :archive, citation
      assert source.text =~ expected_line, citation
    end
  end

  test "EX-165 retains its exact lane sets with source-backed Leex tier replacements", ctx do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)
    records = Enum.filter(@creator_audit, &(&1.original_id == "EX-165"))
    ledger = original_identity_ledger!()
    tier = BannedCalls.banned_mfas()
    names = BannedCalls.banned_names()
    exclusions = @exclusions

    assert_leex_audit!(records, ctx.graph, tier, names, evidence, ledger, exclusions)

    assert_raise ExUnit.AssertionError, fn ->
      assert_leex_audit!(
        Enum.reject(records, &(&1.original_id == "EX-165" and &1.lane == "core")),
        ctx.graph,
        tier,
        names,
        evidence,
        ledger,
        exclusions
      )
    end

    lane_record = Enum.find(records, &(&1.lane == evidence.lane.name))
    record_index = Enum.find_index(records, &(&1.lane == lane_record.lane))
    without_file_two = %{lane_record | matched_mfas: [{:leex, :file, 1}]}

    assert_raise ExUnit.AssertionError, fn ->
      assert_leex_audit!(
        List.replace_at(records, record_index, without_file_two),
        ctx.graph,
        tier,
        names,
        evidence,
        ledger,
        exclusions
      )
    end

    without_verdict = %{lane_record | verdict: nil}

    assert_raise ExUnit.AssertionError, fn ->
      assert_leex_audit!(
        List.replace_at(records, record_index, without_verdict),
        ctx.graph,
        tier,
        names,
        evidence,
        ledger,
        exclusions
      )
    end

    other_lane = if evidence.lane.name == "core", do: "floor", else: "core"
    wrong_lane_citation = hd(Map.fetch!(@leex_source_assertions_by_lane, other_lane))

    wrong_lane_record = %{
      lane_record
      | citations: [wrong_lane_citation | Enum.drop(lane_record.citations, 1)]
    }

    assert_raise ExUnit.AssertionError, fn ->
      assert_leex_audit!(
        List.replace_at(records, record_index, wrong_lane_record),
        ctx.graph,
        tier,
        names,
        evidence,
        ledger,
        exclusions
      )
    end

    missing_identity = %{
      ledger
      | exclusions: Enum.reject(ledger.exclusions, &(&1.id == "EX-165"))
    }

    assert_raise ExUnit.AssertionError, fn ->
      assert_leex_audit!(records, ctx.graph, tier, names, evidence, missing_identity, exclusions)
    end

    for mfa <- @leex_expected_mfas do
      tier_without_mfa = Enum.reject(tier, &(&1 == mfa))

      assert_raise ExUnit.AssertionError, fn ->
        assert_leex_audit!(
          records,
          ctx.graph,
          tier_without_mfa,
          names,
          evidence,
          ledger,
          exclusions
        )
      end
    end

    overlap = {{:mfa, hd(@leex_expected_mfas)}, :callback, "test-only overlap"}

    assert_raise ExUnit.AssertionError, fn ->
      assert_leex_audit!(records, ctx.graph, tier, names, evidence, ledger, [overlap | exclusions])
    end

    assert_raise ExUnit.AssertionError, fn ->
      assert_leex_audit!(records, ctx.graph, tier, [:file | names], evidence, ledger, exclusions)
    end
  end

  @tag :generator_dispatch_011118
  test "EX-107 keeps its full lane unions while tracing the bounded ASN.1 table slice", ctx do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)
    ledger = original_identity_ledger!()
    tier = BannedCalls.banned_mfas()

    assert_asn1_table_audit!(ctx.graph, evidence, ledger, tier)
    assert_asn1_parser_tokenizer_audit!(ctx.graph, evidence, ledger, tier)
    assert_asn1_external_transform_audit!(ctx.graph, evidence, ledger, tier)
    assert_asn1_generator_dispatch_audit!(ctx.graph, evidence, ledger, tier)
  end

  @tag :inets_trace_integration
  test "EX-010 integrates both independently reviewed lanes with final static dispositions" do
    integration = Fablebook.Test.InetsTraceIntegrationEvidence
    assert Code.ensure_loaded?(integration), "missing integrated EX-010 static dispositions"

    assert integration.selected_mfas() == [
             {:inets, :enable_trace, 2},
             {:inets, :enable_trace, 3}
           ]

    assert integration.dispositions() == %{
             {:inets, :enable_trace, 2} => :retained_callback_front,
             {:inets, :enable_trace, 3} => :retained_callback_front
           }

    assert integration.guard_patterns() == []
    assert Enum.map(integration.lane_records(), & &1.lane) == ["core", "floor"]
  end

  @tag :inets_trace_integration
  test "EX-010 complete integration rejects missing, wrong-lane and unsupported evidence", ctx do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)
    ledger = original_identity_ledger!()
    tier = BannedCalls.banned_mfas()
    records = InetsTraceIntegrationEvidence.lane_records()
    assert_inets_trace_audit!(ctx.graph, evidence, ledger, tier)

    assert_raise ExUnit.AssertionError, ~r/retention rationale changed/, fn ->
      assert_inets_trace_basis!("The caller code is runtime safe and proves SEC-01 complete.")
    end

    permuted_records =
      records
      |> Enum.map(fn record ->
        record
        |> Map.update!(:selected_function_evidence, &Enum.reverse/1)
        |> Map.update!(:reviews, &Enum.reverse/1)
        |> Map.update!(:exact_sources, &Enum.reverse/1)
        |> Map.update!(:matched_mfas, &Enum.reverse/1)
        |> Map.update!(:delegate_edges, &Enum.reverse/1)
      end)
      |> Enum.reverse()

    permuted_graph = %{ctx.graph | full_edges: Enum.reverse(ctx.graph.full_edges)}

    assert_inets_trace_audit!(
      permuted_graph,
      Map.put(evidence, :inets_trace_records, permuted_records),
      %{
        ledger
        | exclusions: Enum.reverse(ledger.exclusions),
          metadata: Enum.reverse(ledger.metadata)
      },
      Enum.reverse(tier)
    )

    for invalid <- [[], tl(records), [hd(records), hd(records)]] do
      assert_raise ExUnit.AssertionError, ~r/lane record membership/, fn ->
        assert_inets_trace_audit!(
          ctx.graph,
          Map.put(evidence, :inets_trace_records, invalid),
          ledger,
          tier
        )
      end
    end

    for lane <- ["core", "floor"],
        mutation <- [
          &%{&1 | lane: "wrong-lane"},
          &%{&1 | exact_sources: tl(&1.exact_sources)},
          &%{&1 | reviews: tl(&1.reviews)},
          &%{&1 | selected_function_evidence: tl(&1.selected_function_evidence)},
          &%{&1 | delegate_edges: []},
          &%{
            &1
            | selected_function_evidence:
                Enum.map(&1.selected_function_evidence, fn finding ->
                  %{finding | disposition: :runtime_safe, callback_boundary: ""}
                end)
          }
        ] do
      invalid =
        Enum.map(records, fn record ->
          if record.lane == lane, do: mutation.(record), else: record
        end)

      assert_raise ExUnit.AssertionError, fn ->
        assert_inets_trace_audit!(
          ctx.graph,
          Map.put(evidence, :inets_trace_records, invalid),
          ledger,
          tier
        )
      end
    end

    record = Enum.find(records, &(&1.lane == evidence.lane.name))
    selected = InetsTraceIntegrationEvidence.selected_mfas()
    assert_inets_trace_partition!(ctx.graph, record, Enum.reverse(selected))

    for invalid <- [[], tl(selected), selected ++ [hd(selected)]] do
      assert_raise ExUnit.AssertionError, fn ->
        assert_inets_trace_partition!(ctx.graph, record, invalid)
      end
    end

    assert_raise ExUnit.AssertionError, ~r/live matcher set/, fn ->
      assert_inets_trace_partition!(
        %{
          ctx.graph
          | full_exported: MapSet.put(ctx.graph.full_exported, {:inets, :enable_trace, 4})
        },
        record,
        selected
      )
    end

    assert_raise ExUnit.AssertionError, ~r/selected and remainder/, fn ->
      assert_inets_trace_partition!(
        ctx.graph,
        %{record | remainder_mfas: [hd(selected)]},
        selected
      )
    end

    for collection <- [:exclusions, :metadata],
        mutation <- [
          &tl/1,
          fn rows -> [hd(rows) | rows] end,
          fn [row | rest] -> [%{row | owner: nil} | rest] end,
          fn [row | rest] -> [%{row | semantic_status: nil} | rest] end
        ] do
      assert_raise ExUnit.AssertionError, ~r/original identity mapping/, fn ->
        assert_inets_trace_preservation!(Map.update!(ledger, collection, mutation), ledger)
      end
    end

    ex011_changed =
      Map.update!(ledger, :exclusions, fn rows ->
        Enum.map(rows, fn row ->
          if row.id == "EX-011", do: %{row | semantic_status: :inets_trace_retained}, else: row
        end)
      end)

    assert_raise ExUnit.AssertionError, ~r/original identity mapping/, fn ->
      assert_inets_trace_preservation!(ex011_changed, ledger)
    end
  end

  @tag :inets_trace_guards
  test "EX-010 retains an individually necessary matcher on each live lane", ctx do
    tier = BannedCalls.banned_mfas()
    assert_inets_trace_guards!(ctx.graph, tier, @exclusions)
    assert_inets_trace_guards!(ctx.graph, Enum.reverse(tier), Enum.reverse(@exclusions))

    assert_raise ExUnit.AssertionError, ~r/original matcher/, fn ->
      assert_inets_trace_guards!(
        ctx.graph,
        tier,
        List.delete(@exclusions, {{:inets, [:enable_trace]}, :own_native})
      )
    end

    for overlap <- [
          {{:mfa, {:inets, :enable_trace, 2}}, :own_native, "inets/src/inets_app/inets.erl:1"},
          {{:inets, [:enable_trace]}, :callback}
        ] do
      assert_raise ExUnit.AssertionError, ~r/overlapping matcher/, fn ->
        assert_inets_trace_guards!(ctx.graph, tier, @exclusions ++ [overlap])
      end
    end

    assert_raise ExUnit.AssertionError, ~r/retained static disposition/, fn ->
      assert_inets_trace_guards!(ctx.graph, [{:inets, :enable_trace, :_} | tier], @exclusions)
    end
  end

  @tag :core
  @tag :inets_trace_core_source
  test "EX-010 records exact core source evidence without closing callback ownership", ctx do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)
    record = InetsTraceCoreEvidence.record()
    ledger = original_identity_ledger!()
    original = Enum.find(ledger.exclusions, &(&1.id == "EX-010"))

    assert record.lane == "core"
    assert record.original_id == original.id
    assert original.owner == "v0.2/1"
    assert original.semantic_status == :inets_trace_retained
    assert record.owner == "01.1.1.4"
    assert record.semantic_status == :pending
    assert original.original_matcher_raw =~ "enable_trace"
    assert Enum.map(record.selected_function_evidence, & &1.mfa) == record.matched_mfas
    assert MapSet.new(record.matched_mfas) |> MapSet.subset?(ctx.graph.full_exported)
    assert record.remainder_mfas == []
    assert record.incoming_edges == []

    expected_delegates = [
      {{:inets, :enable_trace, 2}, {:inets_trace, :enable, 2}},
      {{:inets, :enable_trace, 3}, {:inets_trace, :enable, 3}}
    ]

    assert Enum.map(record.delegate_edges, &{&1.caller, &1.callee}) == expected_delegates

    graph_delegates =
      MapSet.new(expected_delegates, fn {caller, {module, function, _arity}} ->
        {caller, {module, function}}
      end)

    assert graph_delegates |> MapSet.subset?(MapSet.new(ctx.graph.full_edges))

    exact_sources =
      Map.new(record.exact_sources, fn {path, bytes, sha} -> {path, {bytes, sha}} end)

    assert map_size(exact_sources) == 3

    archive_only = %{
      evidence
      | installed:
          evidence.installed
          |> Map.put("inets", Path.join(evidence.archive_root, "missing-inets"))
          |> Map.put("runtime_tools", Path.join(evidence.archive_root, "missing-runtime-tools"))
    }

    assert_inets_trace_core_evidence!(record, ctx.graph, evidence, archive_only)

    permuted_graph = %{
      ctx.graph
      | full_exported: Enum.reverse(ctx.graph.full_exported),
        full_edges: Enum.reverse(ctx.graph.full_edges)
    }

    permuted_manifest = %{
      evidence
      | manifest: Map.update!(evidence.manifest, "files", &Enum.reverse/1)
    }

    assert_inets_trace_core_evidence!(record, permuted_graph, permuted_manifest, archive_only)

    for review <- record.reviews do
      {bytes, sha} = Map.fetch!(exact_sources, review.source_path)
      assert {review.bytes, review.sha256} == {bytes, sha}
      assert review.reviewed_lines == 1..Range.size(review.reviewed_lines)

      source_row =
        Enum.find(evidence.manifest["files"], fn row ->
          row["lane"] == record.lane and row["source_path"] == review.source_path
        end)

      assert source_row["status"] == "present"
      assert {source_row["bytes"], source_row["sha256"]} == {bytes, sha}

      for {citation, expected_line} <- review.citations do
        resolved = SweepEvidence.resolve!(archive_only, citation)
        assert resolved.origin == :archive
        assert resolved.sha256 == sha
        assert resolved.line in review.reviewed_lines
        assert resolved.text =~ expected_line
      end
    end

    assert Enum.all?(record.selected_function_evidence, fn selected ->
             selected.disposition == :retained_callback_front_pending_integration and
               is_binary(selected.callback_boundary) and byte_size(selected.callback_boundary) > 0 and
               is_binary(selected.fixed_native_boundary) and
               byte_size(selected.fixed_native_boundary) > 0
           end)
  end

  @tag :floor
  @tag :inets_trace_floor_source
  test "EX-010 records exact floor source evidence without closing callback ownership", ctx do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)
    record = InetsTraceFloorEvidence.record()
    ledger = original_identity_ledger!()
    original = Enum.find(ledger.exclusions, &(&1.id == "EX-010"))

    assert record.lane == "floor"
    assert record.original_id == original.id
    assert original.owner == "v0.2/1"
    assert original.semantic_status == :inets_trace_retained
    assert record.owner == "01.1.1.4"
    assert record.semantic_status == :pending
    assert original.original_matcher_raw =~ "enable_trace"
    assert Enum.map(record.selected_function_evidence, & &1.mfa) == record.matched_mfas
    assert MapSet.new(record.matched_mfas) |> MapSet.subset?(ctx.graph.full_exported)
    assert record.remainder_mfas == []
    assert record.incoming_edges == []

    delegates = [
      {{:inets, :enable_trace, 2}, {:inets_trace, :enable, 2}},
      {{:inets, :enable_trace, 3}, {:inets_trace, :enable, 3}}
    ]

    assert Enum.map(record.delegate_edges, &{&1.caller, &1.callee}) == delegates

    graph_delegates =
      MapSet.new(delegates, fn {caller, {module, function, _arity}} ->
        {caller, {module, function}}
      end)

    assert graph_delegates |> MapSet.subset?(MapSet.new(ctx.graph.full_edges))

    archive_only = %{
      evidence
      | installed:
          evidence.installed
          |> Map.put("inets", Path.join(evidence.archive_root, "missing-inets"))
          |> Map.put("runtime_tools", Path.join(evidence.archive_root, "missing-runtime-tools"))
    }

    assert_inets_trace_floor_sources!(record, ctx.graph, evidence, archive_only)

    permuted_graph = %{
      ctx.graph
      | full_exported: Enum.reverse(ctx.graph.full_exported),
        full_edges: Enum.reverse(ctx.graph.full_edges)
    }

    permuted_manifest = %{
      evidence
      | manifest: Map.update!(evidence.manifest, "files", &Enum.reverse/1)
    }

    assert_inets_trace_floor_sources!(record, permuted_graph, permuted_manifest, archive_only)

    assert_raise ExUnit.AssertionError, ~r/lane mismatch/, fn ->
      assert_inets_trace_floor_sources!(
        %{record | lane: "core"},
        ctx.graph,
        evidence,
        archive_only
      )
    end

    assert_raise ExUnit.AssertionError, ~r/floor exact source identities changed/, fn ->
      changed_sources = put_elem(hd(record.exact_sources), 2, String.duplicate("0", 64))

      assert_inets_trace_floor_sources!(
        %{record | exact_sources: [changed_sources | tl(record.exact_sources)]},
        ctx.graph,
        evidence,
        archive_only
      )
    end

    assert_raise ExUnit.AssertionError, ~r/floor selected source findings changed/, fn ->
      [first | rest] = record.selected_function_evidence

      assert_inets_trace_floor_sources!(
        %{
          record
          | selected_function_evidence: [%{first | finding: "unsupported body claim"} | rest]
        },
        ctx.graph,
        evidence,
        archive_only
      )
    end

    assert_raise ExUnit.AssertionError, ~r/floor live matcher coverage changed/, fn ->
      assert_inets_trace_floor_sources!(
        %{record | matched_mfas: tl(record.matched_mfas)},
        ctx.graph,
        evidence,
        archive_only
      )
    end

    assert_raise ExUnit.AssertionError, ~r/floor delegate edge evidence changed/, fn ->
      assert_inets_trace_floor_sources!(
        %{record | delegate_edges: tl(record.delegate_edges)},
        ctx.graph,
        evidence,
        archive_only
      )
    end

    ex011 = Enum.find(ledger.exclusions, &(&1.id == "EX-011"))
    assert ex011.owner == "01.1.1.4"
    assert ex011.semantic_status == :pending
  end

  @tag :floor
  @tag :inets_trace_floor_controls
  @tag :tmp_dir
  test "EX-010 floor findings have individual exclusion-removal witnesses",
       %{tmp_dir: dir} = ctx do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)
    record = InetsTraceFloorEvidence.record()

    archive_only = %{
      evidence
      | installed:
          evidence.installed
          |> Map.put("inets", Path.join(evidence.archive_root, "missing-inets"))
          |> Map.put("runtime_tools", Path.join(evidence.archive_root, "missing-runtime-tools"))
    }

    assert_inets_trace_floor_witnesses!(record, ctx.graph)
    assert dir != nil

    permuted_graph = %{ctx.graph | full_exported: Enum.reverse(ctx.graph.full_exported)}
    assert :ok == assert_inets_trace_floor_witnesses!(record, permuted_graph)

    assert_raise ExUnit.AssertionError, ~r/floor matcher witness lane changed/, fn ->
      assert_inets_trace_floor_witnesses!(%{record | lane: "core"}, ctx.graph)
    end

    assert_raise ExUnit.AssertionError, ~r/complete live matcher set changed/, fn ->
      assert_inets_trace_floor_witnesses!(
        %{record | matched_mfas: tl(record.matched_mfas)},
        ctx.graph
      )
    end

    assert_raise ExUnit.AssertionError, ~r/floor selected matcher identity\/order changed/, fn ->
      assert_inets_trace_floor_witnesses!(
        %{record | matched_mfas: Enum.reverse(record.matched_mfas)},
        ctx.graph
      )
    end

    assert_raise ExUnit.AssertionError, ~r/duplicate floor matcher MFA/, fn ->
      assert_inets_trace_floor_witnesses!(
        %{record | matched_mfas: record.matched_mfas ++ [hd(record.matched_mfas)]},
        ctx.graph
      )
    end

    assert_raise ExUnit.AssertionError, ~r/individual removal witness evidence changed/, fn ->
      [first | rest] = record.individual_exclusion_witnesses

      assert_inets_trace_floor_witnesses!(
        %{
          record
          | individual_exclusion_witnesses: [%{first | removed_matcher_exposes_mfa: false} | rest]
        },
        ctx.graph
      )
    end

    assert_raise ExUnit.AssertionError, ~r/floor review citation evidence changed/, fn ->
      assert_inets_trace_floor_sources!(
        %{record | reviews: tl(record.reviews)},
        ctx.graph,
        evidence,
        archive_only
      )
    end

    assert_raise ExUnit.AssertionError, ~r/floor review citation evidence changed/, fn ->
      assert_inets_trace_floor_sources!(
        %{record | reviews: record.reviews ++ [hd(record.reviews)]},
        ctx.graph,
        evidence,
        archive_only
      )
    end

    assert_raise ExUnit.AssertionError, ~r/floor exact source identities changed/, fn ->
      assert_inets_trace_floor_sources!(
        %{record | exact_sources: tl(record.exact_sources)},
        ctx.graph,
        evidence,
        archive_only
      )
    end

    assert_raise ExUnit.AssertionError, ~r/floor exact source identities changed/, fn ->
      assert_inets_trace_floor_sources!(
        %{record | exact_sources: record.exact_sources ++ [hd(record.exact_sources)]},
        ctx.graph,
        evidence,
        archive_only
      )
    end

    [first_review | other_reviews] = record.reviews
    [first_citation | other_citations] = first_review.citations

    assert_raise ExUnit.AssertionError, ~r/floor review citation evidence changed/, fn ->
      altered_review = %{
        first_review
        | citations: [{elem(first_citation, 0), "unsupported cited body"} | other_citations]
      }

      assert_inets_trace_floor_sources!(
        %{record | reviews: [altered_review | other_reviews]},
        ctx.graph,
        evidence,
        archive_only
      )
    end

    [first_finding | other_findings] = record.selected_function_evidence
    [first_citation | other_citations] = first_finding.citations

    assert_raise ExUnit.AssertionError, ~r/floor selected source findings changed/, fn ->
      altered_finding = %{
        first_finding
        | citations: [{elem(first_citation, 0), "unsupported cited body"} | other_citations]
      }

      assert_inets_trace_floor_sources!(
        %{record | selected_function_evidence: [altered_finding | other_findings]},
        ctx.graph,
        evidence,
        archive_only
      )
    end

    exact_overlap = {{:mfa, hd(record.matched_mfas)}, :injected_overlap, []}

    assert_raise ExUnit.AssertionError, ~r/EX-010 overlap set changed/, fn ->
      assert_inets_trace_floor_witnesses!(record, ctx.graph, @exclusions ++ [exact_overlap])
    end

    assert_inets_trace_floor_archive_negatives!(dir)
  end

  @tag :core
  @tag :inets_trace_core_controls
  @tag :tmp_dir
  test "EX-010 integrity rejects changed graph, source, citation and semantic evidence",
       %{tmp_dir: dir} = ctx do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)
    record = InetsTraceCoreEvidence.record()

    archive_only = %{
      evidence
      | installed:
          evidence.installed
          |> Map.put("inets", Path.join(evidence.archive_root, "missing-inets"))
          |> Map.put("runtime_tools", Path.join(evidence.archive_root, "missing-runtime-tools"))
    }

    assert_inets_trace_core_evidence!(record, ctx.graph, evidence, archive_only)

    assert_raise ExUnit.AssertionError, ~r/lane mismatch/, fn ->
      assert_inets_trace_core_evidence!(
        %{record | lane: "floor"},
        ctx.graph,
        evidence,
        archive_only
      )
    end

    assert_raise ExUnit.AssertionError, ~r/candidate-only status changed/, fn ->
      assert_inets_trace_core_evidence!(
        %{record | checker_status: :active},
        ctx.graph,
        evidence,
        archive_only
      )
    end

    assert_raise ExUnit.AssertionError, ~r/unsupported semantic status/, fn ->
      assert_inets_trace_core_evidence!(
        %{record | semantic_status: :verified},
        ctx.graph,
        evidence,
        archive_only
      )
    end

    for mutated <- [
          %{record | matched_mfas: tl(record.matched_mfas)},
          %{record | matched_mfas: [hd(record.matched_mfas) | record.matched_mfas]},
          %{record | matched_mfas: Enum.reverse(record.matched_mfas)},
          %{record | selected_function_evidence: tl(record.selected_function_evidence)},
          %{
            record
            | selected_function_evidence: [
                hd(record.selected_function_evidence) | record.selected_function_evidence
              ]
          }
        ] do
      assert_raise ExUnit.AssertionError,
                   ~r/selected MFA identity|live matcher coverage|selected finding evidence changed/,
                   fn ->
                     assert_inets_trace_core_evidence!(mutated, ctx.graph, evidence, archive_only)
                   end
    end

    for mutated <- [
          %{record | exact_sources: tl(record.exact_sources)},
          %{record | exact_sources: [hd(record.exact_sources) | record.exact_sources]},
          %{record | exact_sources: Enum.reverse(record.exact_sources)}
        ] do
      assert_raise ExUnit.AssertionError, ~r/exact source identity set changed/, fn ->
        assert_inets_trace_core_evidence!(mutated, ctx.graph, evidence, archive_only)
      end
    end

    assert_raise ExUnit.AssertionError, ~r/review citation evidence changed/, fn ->
      assert_inets_trace_core_evidence!(
        %{record | reviews: tl(record.reviews)},
        ctx.graph,
        evidence,
        archive_only
      )
    end

    assert_raise ExUnit.AssertionError, ~r/review citation evidence changed/, fn ->
      assert_inets_trace_core_evidence!(
        %{record | reviews: Enum.reverse(record.reviews)},
        ctx.graph,
        evidence,
        archive_only
      )
    end

    for delegate_mutation <- [
          tl(record.delegate_edges),
          [hd(record.delegate_edges) | record.delegate_edges],
          Enum.reverse(record.delegate_edges)
        ] do
      assert_raise ExUnit.AssertionError, ~r/delegate evidence/, fn ->
        assert_inets_trace_core_evidence!(
          %{record | delegate_edges: delegate_mutation},
          ctx.graph,
          evidence,
          archive_only
        )
      end
    end

    assert_raise ExUnit.AssertionError, ~r/incoming edge evidence/, fn ->
      assert_inets_trace_core_evidence!(
        %{record | incoming_edges: [hd(record.delegate_edges)]},
        ctx.graph,
        evidence,
        archive_only
      )
    end

    [review | rest] = record.reviews
    [{citation, _body} | citation_rest] = review.citations
    bad_body_review = %{review | citations: [{citation, "altered source body"} | citation_rest]}

    assert_raise ExUnit.AssertionError, ~r/review citation evidence changed/, fn ->
      assert_inets_trace_core_evidence!(
        %{record | reviews: [bad_body_review | rest]},
        ctx.graph,
        evidence,
        archive_only
      )
    end

    bad_citation_review = %{review | citations: tl(review.citations)}

    assert_raise ExUnit.AssertionError, ~r/review citation evidence changed/, fn ->
      assert_inets_trace_core_evidence!(
        %{record | reviews: [bad_citation_review | rest]},
        ctx.graph,
        evidence,
        archive_only
      )
    end

    bad_span_review = %{review | reviewed_lines: 1..1}

    assert_raise ExUnit.AssertionError, ~r/review citation evidence changed/, fn ->
      assert_inets_trace_core_evidence!(
        %{record | reviews: [bad_span_review | rest]},
        ctx.graph,
        evidence,
        archive_only
      )
    end

    selected = hd(record.selected_function_evidence)

    assert_raise ExUnit.AssertionError, ~r/selected finding evidence changed/, fn ->
      assert_inets_trace_core_evidence!(
        %{
          record
          | selected_function_evidence: [
              %{selected | finding: "unsupported claim"} | tl(record.selected_function_evidence)
            ]
        },
        ctx.graph,
        evidence,
        archive_only
      )
    end

    trace_review =
      Enum.find(record.reviews, &(&1.source_path == "inets/src/inets_app/inets_trace.erl"))

    trace_citation = hd(trace_review.citations) |> elem(0)

    missing_manifest =
      Map.update!(archive_only.manifest, "files", fn rows ->
        Enum.reject(rows, &(&1["source_path"] == "inets/src/inets_app/inets_trace.erl"))
      end)

    missing_error =
      assert_raise SweepEvidence.Error, ~r/missing_source/, fn ->
        SweepEvidence.resolve!(%{archive_only | manifest: missing_manifest}, trace_citation)
      end

    assert missing_error.reason == :missing_source

    wrong_ref_manifest =
      Map.update!(archive_only.manifest, "files", fn rows ->
        Enum.map(rows, fn row ->
          if row["source_path"] == "inets/src/inets_app/inets_trace.erl",
            do: Map.put(row, "url", "https://example.invalid/altered-source.erl"),
            else: row
        end)
      end)

    assert_raise ExUnit.AssertionError, ~r/source identity manifest mismatch/, fn ->
      assert_inets_trace_core_evidence!(
        record,
        ctx.graph,
        %{evidence | manifest: wrong_ref_manifest},
        archive_only
      )
    end

    for wrong_identity <- [
          fn row -> %{row | "lane" => "floor", "path" => "floor/" <> row["source_path"]} end,
          fn row -> Map.update!(row, "bytes", &(&1 + 1)) end
        ] do
      wrong_manifest =
        Map.update!(evidence.manifest, "files", fn rows ->
          Enum.map(rows, fn row ->
            if row["source_path"] == "inets/src/inets_app/inets_trace.erl",
              do: wrong_identity.(row),
              else: row
          end)
        end)

      assert_raise ExUnit.AssertionError, ~r/source identity manifest mismatch/, fn ->
        assert_inets_trace_core_evidence!(
          record,
          ctx.graph,
          %{evidence | manifest: wrong_manifest},
          archive_only
        )
      end
    end

    resolved = SweepEvidence.resolve!(archive_only, trace_citation)
    File.write!(resolved.path, File.read!(resolved.path) <> "% altered source bytes\n")

    assert_raise SweepEvidence.Error, ~r/source_digest/, fn ->
      assert_inets_trace_core_evidence!(record, ctx.graph, evidence, archive_only)
    end

    outside_row = Enum.find(original_identity_ledger!().exclusions, &(&1.id == "EX-011"))
    assert outside_row.owner == "01.1.1.4"
    assert outside_row.semantic_status == :pending

    assert_inets_trace_archive_rejects_wrong_ref!(dir)
  end

  test "EX-159 maps its original caller-file functions to exact-lane atom evidence", ctx do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)
    records = Enum.filter(@creator_audit, &(&1.original_id == "EX-159"))

    assert_creator_audit!(
      records,
      ctx.graph,
      BannedCalls.banned_mfas(),
      evidence
    )

    assert_raise ExUnit.AssertionError, fn ->
      assert_creator_audit!(
        Enum.reject(records, &(&1.original_id == "EX-159" and &1.lane == "core")),
        ctx.graph,
        BannedCalls.banned_mfas(),
        evidence
      )
    end

    lane_record = Enum.find(records, &(&1.lane == evidence.lane.name))
    without_consult = %{lane_record | matched_mfas: [{:file, :path_consult, 2}]}

    assert_raise ExUnit.AssertionError, fn ->
      assert_creator_audit!(
        List.replace_at(
          records,
          Enum.find_index(records, &(&1.lane == lane_record.lane)),
          without_consult
        ),
        ctx.graph,
        BannedCalls.banned_mfas(),
        evidence
      )
    end

    graph_without_consult = %{
      ctx.graph
      | exported: MapSet.delete(ctx.graph.exported, {:file, :consult, 1})
    }

    assert_raise ExUnit.AssertionError, fn ->
      assert_creator_audit!(
        records,
        graph_without_consult,
        BannedCalls.banned_mfas(),
        evidence
      )
    end

    false_safe =
      {{:file, [:consult]}, :pure_data, ["kernel/src/file.erl:2272"]}

    assert_raise ExUnit.AssertionError, fn ->
      assert_creator_audit!(
        records,
        ctx.graph,
        BannedCalls.banned_mfas(),
        evidence,
        @exclusions ++ [false_safe]
      )
    end

    malformed_source =
      update_in(lane_record.citations, fn [{_citation, expected} | rest] ->
        [{"kernel/src/file.erl:9999999", expected} | rest]
      end)

    assert_raise SweepEvidence.Error, ~r/source_line/, fn ->
      assert_creator_audit!(
        List.replace_at(
          records,
          Enum.find_index(records, &(&1.lane == lane_record.lane)),
          malformed_source
        ),
        ctx.graph,
        BannedCalls.banned_mfas(),
        evidence
      )
    end
  end

  test "EX-089 maps Yecc caller fronts and formatter semantics to exact-lane evidence", ctx do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)
    records = Enum.filter(@creator_audit, &(&1.original_id == "EX-089"))
    tier = BannedCalls.banned_mfas()

    assert_yecc_audit!(records, ctx.graph, tier, evidence)

    lane_record = Enum.find(records, &(&1.lane == evidence.lane.name))
    lane_index = Enum.find_index(records, &(&1.lane == lane_record.lane))

    wrong_lane = %{lane_record | lane: "latest"}

    assert_raise ExUnit.AssertionError, fn ->
      assert_yecc_audit!(
        List.replace_at(records, lane_index, wrong_lane),
        ctx.graph,
        tier,
        evidence
      )
    end

    empty_citations = %{lane_record | citations: []}

    assert_raise ExUnit.AssertionError, fn ->
      assert_yecc_audit!(
        List.replace_at(records, lane_index, empty_citations),
        ctx.graph,
        tier,
        evidence
      )
    end

    two_tuple = %{
      lane_record
      | matched_mfas: List.replace_at(lane_record.matched_mfas, 1, {:yecc, :file})
    }

    assert_raise ExUnit.AssertionError, fn ->
      assert_yecc_audit!(
        List.replace_at(records, lane_index, two_tuple),
        ctx.graph,
        tier,
        evidence
      )
    end

    omitted_mfa = %{
      lane_record
      | matched_mfas: List.delete(lane_record.matched_mfas, {:yecc, :format_error, 1})
    }

    assert_raise ExUnit.AssertionError, fn ->
      assert_yecc_audit!(
        List.replace_at(records, lane_index, omitted_mfa),
        ctx.graph,
        tier,
        evidence
      )
    end

    redundant_retention = {{:yecc, [:format_error]}, :by_name}

    assert_raise ExUnit.AssertionError, fn ->
      assert_yecc_audit!(records, ctx.graph, tier, evidence, @exclusions ++ [redundant_retention])
    end
  end

  test "Logger and ExUnit format fronts have exact-lane records and necessary arity dispositions",
       ctx do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)
    records = Enum.filter(@creator_audit, &String.starts_with?(&1.original_id, "NEW-"))
    tier = BannedCalls.banned_mfas()
    names = BannedCalls.banned_names()

    assert_logger_audit!(records, ctx.graph, tier, evidence)

    omitted_spec_mfa = {Logger.Formatter, :new, 1}
    specs_without_front = Enum.reject(@logger_family_specs, &(&1.mfa == omitted_spec_mfa))
    records_without_front = Enum.reject(records, &(&1.matched_mfas == [omitted_spec_mfa]))

    assert covered?(omitted_spec_mfa, tier, names)
    assert length(records) - length(records_without_front) == length(@creator_expected_lanes)

    assert_raise ExUnit.AssertionError, ~r/spec MFA set differs from pinned lane universe/, fn ->
      assert_logger_audit!(
        records_without_front,
        ctx.graph,
        tier,
        evidence,
        @exclusions,
        specs_without_front
      )
    end

    lane_records = Enum.filter(records, &(&1.lane == evidence.lane.name))
    safe_spec = Enum.find(@logger_family_specs, &(&1.disposition == :exact_exclusion))
    safe_record = Enum.find(lane_records, &(&1.matched_mfas == [safe_spec.mfa]))

    assert_raise ExUnit.AssertionError, fn ->
      assert_logger_audit!(
        Enum.reject(records, &(&1.original_id == safe_record.original_id)),
        ctx.graph,
        tier,
        evidence
      )
    end

    lane_index = Enum.find_index(records, &(&1.original_id == safe_record.original_id))
    wrong_lane = %{safe_record | lane: "wrong-lane"}
    omitted_mfa = %{safe_record | matched_mfas: []}
    two_tuple = %{safe_record | matched_mfas: [Tuple.delete_at(safe_spec.mfa, 2)]}
    empty_citations = %{safe_record | citations: []}

    for malformed <- [wrong_lane, omitted_mfa, two_tuple, empty_citations] do
      assert_raise ExUnit.AssertionError, fn ->
        assert_logger_audit!(
          List.replace_at(records, lane_index, malformed),
          ctx.graph,
          tier,
          evidence
        )
      end
    end

    malformed_source = %{
      safe_record
      | citations: [{"logger/lib/logger/formatter.ex:999999", "@default_pattern"}]
    }

    assert_raise SweepEvidence.Error, ~r/source_line/, fn ->
      assert_logger_audit!(
        List.replace_at(records, lane_index, malformed_source),
        ctx.graph,
        tier,
        evidence
      )
    end

    missing_tier = Enum.reject(tier, &(&1 == {Logger.Formatter, :new, 1}))

    assert_raise ExUnit.AssertionError, fn ->
      assert_logger_audit!(records, ctx.graph, missing_tier, evidence)
    end

    redundant_retention =
      {{:mfa, {Logger.Formatter, :new, 1}}, :fixed_default,
       ["logger/lib/logger/formatter.ex:170"]}

    assert_raise ExUnit.AssertionError, fn ->
      assert_logger_audit!(
        records,
        ctx.graph,
        tier,
        evidence,
        @exclusions ++ [redundant_retention]
      )
    end

    for spec <- @logger_family_specs, spec.disposition == :exact_exclusion do
      {module, function, _arity} = spec.mfa
      mfa = spec.mfa
      entry = Enum.find(@exclusions, &match?({{:mfa, ^mfa}, _, _}, &1))

      assert entry != nil
      assert exact_mfa_exclusion_reason(mfa, @exclusions) == spec.reason
      assert exclusion_reason(module, function, @exclusions) == nil
      assert mfa in undisposed(ctx.graph, tier, names, List.delete(@exclusions, entry))
    end
  end

  test "Logger and ExUnit audit rejects newly named reached and explicitly disposed exports",
       ctx do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)
    records = Enum.filter(@creator_audit, &String.starts_with?(&1.original_id, "NEW-"))
    tier = BannedCalls.banned_mfas()
    new_front = {Logger.Formatter, :public_format_front, 1}
    graph_with_new_front = add_exported_sink_caller(ctx.graph, new_front)

    assert_raise ExUnit.AssertionError, ~r/public_format_front/, fn ->
      assert_logger_audit!(records, graph_with_new_front, tier, evidence)
    end

    assert_raise ExUnit.AssertionError, ~r/public_format_front/, fn ->
      assert_logger_audit!(records, graph_with_new_front, tier ++ [new_front], evidence)
    end

    explicit_exclusion =
      {{:mfa, new_front}, :pure_data, ["logger/lib/logger/formatter.ex:170"]}

    assert_raise ExUnit.AssertionError, ~r/public_format_front/, fn ->
      assert_logger_audit!(
        records,
        graph_with_new_front,
        tier,
        evidence,
        @exclusions ++ [explicit_exclusion]
      )
    end

    graph_with_unreached_export = %{
      ctx.graph
      | exported: MapSet.put(ctx.graph.exported, new_front)
    }

    assert_raise ExUnit.AssertionError, ~r/public_format_front/, fn ->
      assert_logger_audit!(records, graph_with_unreached_export, tier ++ [new_front], evidence)
    end

    assert_raise ExUnit.AssertionError, ~r/public_format_front/, fn ->
      assert_logger_audit!(
        records,
        graph_with_unreached_export,
        tier,
        evidence,
        @exclusions ++ [explicit_exclusion]
      )
    end
  end

  @tag :audit_readiness
  @tag :tmp_dir
  test "source citations reject missing, escaped, unreadable and altered evidence", %{
    tmp_dir: dir
  } do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)
    evidence = %{evidence | installed: Map.put(evidence.installed, "kernel", dir)}
    citation = "kernel/src/file.erl:1"
    assert SweepEvidence.resolve!(evidence, citation).origin == :archive

    for {invalid, reason} <- [
          {"kernel/src/../file.erl:1", :citation_path},
          {"/kernel/src/file.erl:1", :citation_format},
          {"kernel/src/file.erl:0", :citation_format},
          {"kernel/src/file.erl:9999999", :source_line},
          {"wrong/src/file.erl:1", :unknown_app},
          {"kernel/src/not-installed.erl:1", :missing_source}
        ] do
      error =
        assert_raise SweepEvidence.Error, fn -> SweepEvidence.resolve!(evidence, invalid) end

      assert error.reason == reason
    end

    missing_manifest =
      Map.update!(evidence.manifest, "files", fn rows ->
        Enum.reject(rows, &(&1["source_path"] == "kernel/src/file.erl"))
      end)

    assert_raise SweepEvidence.Error, ~r/missing_source/, fn ->
      SweepEvidence.resolve!(%{evidence | manifest: missing_manifest}, citation)
    end

    source = Path.join([dir, "src", "file.erl"])
    File.mkdir_p!(Path.dirname(source))
    resolved = SweepEvidence.resolve!(evidence, citation)
    File.cp!(resolved.path, source)
    assert SweepEvidence.resolve!(evidence, citation).origin == :installed
    File.chmod!(source, 0o000)

    assert_raise SweepEvidence.Error, ~r/unreadable_source/, fn ->
      SweepEvidence.resolve!(evidence, citation)
    end

    File.chmod!(source, 0o644)
    File.write!(source, "different app/source bytes\n")

    assert_raise SweepEvidence.Error, ~r/source_digest/, fn ->
      SweepEvidence.resolve!(evidence, citation)
    end

    debugger_root = Path.join(dir, "debugger")

    debugger_evidence = %{
      evidence
      | installed: Map.put(evidence.installed, "debugger", debugger_root)
    }

    debugger_citation = "debugger/src/dbg_wx_interpret.erl:44"
    debugger_archived = SweepEvidence.resolve!(debugger_evidence, debugger_citation)
    assert debugger_archived.origin == :archive

    debugger_source = Path.join(debugger_root, "src/dbg_wx_interpret.erl")
    File.mkdir_p!(Path.dirname(debugger_source))
    File.cp!(debugger_archived.path, debugger_source)
    assert SweepEvidence.resolve!(debugger_evidence, debugger_citation).origin == :installed

    File.write!(debugger_source, <<>>)

    assert_raise SweepEvidence.Error, ~r/source_digest/, fn ->
      SweepEvidence.resolve!(debugger_evidence, debugger_citation)
    end

    File.write!(debugger_source, "different exact-lane source bytes\n")

    assert_raise SweepEvidence.Error, ~r/source_digest/, fn ->
      SweepEvidence.resolve!(debugger_evidence, debugger_citation)
    end

    File.rm!(debugger_source)
    empty_archive = Path.join(dir, "empty-source-archive")
    File.mkdir_p!(empty_archive)
    debugger_missing = %{debugger_evidence | archive_root: empty_archive}

    assert_raise SweepEvidence.Error, ~r/unreadable_source/, fn ->
      SweepEvidence.resolve!(debugger_missing, debugger_citation)
    end

    File.rm!(source)
    File.ln_s!(resolved.path, source)

    assert_raise SweepEvidence.Error, ~r/source_escape/, fn ->
      SweepEvidence.resolve!(evidence, citation)
    end

    File.rm!(source)
    File.rm!(resolved.path)

    assert_raise SweepEvidence.Error, ~r/unreadable_source/, fn ->
      SweepEvidence.resolve!(evidence, citation)
    end
  end

  @tag :tmp_dir
  test "source archives reject traversal, duplicate paths, links and corrupt bytes before extraction",
       %{tmp_dir: dir} do
    original = Path.expand("../fixtures/guards/exact_sources.tar.gz", __DIR__)
    {:ok, files} = :erl_tar.extract(String.to_charlist(original), [:compressed, :memory])

    for {name, entries, reason} <- [
          {"traversal", [{~c"../escape", "bad"} | files], :archive_path},
          {"duplicate", [hd(files) | files], :archive_duplicate},
          {"corrupt",
           List.keyreplace(
             files,
             ~c"core/kernel/src/file.erl",
             0,
             {~c"core/kernel/src/file.erl", "corrupted"}
           ), :source_digest}
        ] do
      path = Path.join(dir, name <> ".tar.gz")
      :ok = :erl_tar.create(String.to_charlist(path), entries, [:compressed])
      sha = :crypto.hash(:sha256, File.read!(path)) |> Base.encode16(case: :lower)
      error = assert_raise SweepEvidence.Error, fn -> SweepEvidence.load_archive!(path, sha) end
      assert error.reason == reason
    end

    for {name, transform, reason} <- [
          {"version", &put_in(&1["refs"]["core"]["otp"], ["29.1.1", "wrong"]), :source_identity},
          {"root",
           fn manifest ->
             Map.update!(manifest, "files", fn rows ->
               Enum.map(rows, fn row ->
                 if row["path"] == "core/kernel/src/file.erl",
                   do: Map.put(row, "lane", "floor"),
                   else: row
               end)
             end)
           end, :source_root},
          {"cn001-source-url",
           fn manifest ->
             Map.update!(manifest, "files", fn rows ->
               Enum.map(rows, fn row ->
                 if row["source_path"] == "elixir/lib/protocol.ex",
                   do:
                     Map.put(
                       row,
                       "url",
                       String.replace(
                         row["url"],
                         "759443e724f55bf58e71c0603644e99058918d52",
                         "dfe6612e546cec6557900e67651f7d21805472ef"
                       )
                     ),
                   else: row
               end)
             end)
           end, :source_identity}
        ] do
      entries =
        Enum.map(files, fn
          {~c"manifest.json", data} ->
            {~c"manifest.json", data |> JSON.decode!() |> transform.() |> JSON.encode!()}

          entry ->
            entry
        end)

      path = Path.join(dir, name <> ".tar.gz")
      :ok = :erl_tar.create(String.to_charlist(path), entries, [:compressed])
      sha = :crypto.hash(:sha256, File.read!(path)) |> Base.encode16(case: :lower)
      error = assert_raise SweepEvidence.Error, fn -> SweepEvidence.load_archive!(path, sha) end
      assert error.reason == reason
    end

    protocol_source =
      Enum.find(files, fn {name, _} -> name == ~c"core/elixir/lib/protocol.ex" end)

    {_, protocol_bytes} = protocol_source

    {~c"manifest.json", raw_manifest} =
      Enum.find(files, fn {name, _} -> name == ~c"manifest.json" end)

    manifest = JSON.decode!(raw_manifest)
    core_record = Enum.find(manifest["files"], &(&1["source_path"] == "elixir/lib/protocol.ex"))
    floor_record = %{core_record | "lane" => "floor", "path" => "floor/elixir/lib/protocol.ex"}
    wrong_lane_manifest = Map.update!(manifest, "files", &(&1 ++ [floor_record]))

    wrong_lane_entries =
      Enum.reject(files, fn {name, _} -> name == ~c"manifest.json" end) ++
        [
          {~c"floor/elixir/lib/protocol.ex", protocol_bytes},
          {~c"manifest.json", JSON.encode!(wrong_lane_manifest)}
        ]

    wrong_lane_archive = Path.join(dir, "cn001-same-bytes-wrong-lane.tar.gz")

    :ok =
      :erl_tar.create(String.to_charlist(wrong_lane_archive), wrong_lane_entries, [:compressed])

    wrong_lane_sha =
      :crypto.hash(:sha256, File.read!(wrong_lane_archive)) |> Base.encode16(case: :lower)

    wrong_lane_error =
      assert_raise SweepEvidence.Error, fn ->
        SweepEvidence.load_archive!(wrong_lane_archive, wrong_lane_sha)
      end

    assert wrong_lane_error.reason == :source_identity

    link = Path.join(dir, "link")
    File.ln_s!(original, link)
    path = Path.join(dir, "symlink.tar.gz")

    :ok =
      :erl_tar.create(String.to_charlist(path), [{~c"link", String.to_charlist(link)}], [
        :compressed
      ])

    sha = :crypto.hash(:sha256, File.read!(path)) |> Base.encode16(case: :lower)

    assert_raise SweepEvidence.Error, ~r/archive_link_or_type/, fn ->
      SweepEvidence.load_archive!(path, sha)
    end

    assert_raise SweepEvidence.Error, ~r/archive_digest/, fn ->
      SweepEvidence.load_archive!(original, "wrong")
    end
  end

  test "every in-scope OTP app, Elixir app and prod-closure dependency has an ebin", ctx do
    graph = ctx.graph

    assert graph.missing_apps == [], "missing ebin: #{inspect(graph.missing_apps)}"
    assert Enum.all?(@floor_roots, &(&1 in graph.roots)), "derived roots: #{inspect(graph.roots)}"
    assert Enum.all?(~w(phoenix phoenix_live_view plug), &(&1 in graph.closure))
  end

  test "every in-scope beam carries debug info", ctx do
    assert ctx.graph.no_debug == [], "beams without debug info: #{inspect(ctx.graph.no_debug)}"
  end

  test "every function named like a wholly banned module is covered or excluded with a cited reason",
       ctx do
    tier = BannedCalls.banned_mfas()
    names = BannedCalls.banned_names()

    whole_modules =
      for {module, :_, :_} <- tier, do: module

    named =
      ctx.graph.exported
      |> Enum.filter(&banned_module_named?(&1, whole_modules))
      |> Enum.reject(fn {_module, function, _arity} ->
        function in [:__info__, :module_info] or
          String.starts_with?(Atom.to_string(function), "MACRO-")
      end)

    uncovered = Enum.reject(named, &covered?(&1, tier, names))
    matched = matched_uncovered(uncovered, @call_name_exclusions)

    cn004_matches =
      Enum.filter(uncovered, &(&1 == {Plug.Builder, :compile, 3}))

    _cn004_carrier_proof = cn004_carriers!(cn004_matches)
    matched = MapSet.union(matched, MapSet.new(cn004_matches))
    undisposed = Enum.reject(uncovered, &MapSet.member?(matched, &1))

    assert {Regex, :compile, 1} in named
    assert {Logger.Formatter, :compile, 1} in named

    logger_without_entry = Enum.reject(tier, &(&1 == {Logger.Formatter, :compile, :_}))

    assert {Logger.Formatter, :compile, 1} in Enum.reject(
             named,
             &covered?(&1, logger_without_entry, names)
           )

    unmatched_exclusions =
      Enum.reject(@call_name_exclusions, fn entry ->
        matched_uncovered(uncovered, [entry]) |> MapSet.size() > 0 or
          lane_specific_call_name?(entry, named) or
          call_name_exclusion_covered_by_exact_tier?(entry, named, tier)
      end)

    assert undisposed == [],
           "undisposed banned-module-named functions: #{inspect(Enum.sort(undisposed))}"

    assert unmatched_exclusions == [],
           "call-name exclusions matching no uncovered function: #{inspect(unmatched_exclusions)}"
  end

  @tag :cn002
  test "CN-002 preserves its identity and traces the complete live lane disposition", ctx do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)
    ledger = original_identity_ledger!()
    record = cn002_record!(ctx.graph, evidence, ledger)

    assert_cn002_record!(record, ctx.graph, evidence, ledger)
    assert record.original_id == "CN-002"

    assert record.current_replacement_refs == [
             current_call_name_ref!({Phoenix.Digester, [:compile]})
           ]

    assert record.retained_exclusion
    assert record.matched_mfas != []
    assert record.removal_witness != []
    assert record.overlap_mfas == []
  end

  @tag :cn002
  test "CN-002 rejects omitted row evidence and cross-lane source substitution", ctx do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)
    ledger = original_identity_ledger!()
    record = cn002_record!(ctx.graph, evidence, ledger)
    other_lane = if evidence.lane.name == "core", do: "floor", else: "core"

    for omitted <- [
          %{record | matched_mfas: tl(record.matched_mfas)},
          %{
            record
            | citations:
                Enum.reject(
                  record.citations,
                  &(elem(&1, 0) == "phoenix/lib/phoenix/digester.ex:20")
                )
          },
          %{record | removal_witness: []},
          %{record | lane: other_lane}
        ] do
      assert_raise ExUnit.AssertionError, fn ->
        assert_cn002_record!(omitted, ctx.graph, evidence, ledger)
      end
    end

    missing_identity = %{
      ledger
      | exclusions: Enum.reject(ledger.exclusions, &(&1.id == "CN-002"))
    }

    assert_raise ExUnit.AssertionError, ~r/original CN-002 identity is missing/, fn ->
      cn002_record!(ctx.graph, evidence, missing_identity)
    end

    wrong_lane_evidence = %{evidence | lane: Map.put(evidence.lane, :name, other_lane)}

    assert_raise ExUnit.AssertionError, ~r/graph and source evidence lanes differ/, fn ->
      cn002_record!(ctx.graph, wrong_lane_evidence, ledger)
    end

    wrong_lane_graph = %{ctx.graph | lane: Map.put(ctx.graph.lane, :name, other_lane)}

    assert_raise ExUnit.AssertionError, ~r/graph and source evidence lanes differ/, fn ->
      cn002_record!(wrong_lane_graph, evidence, ledger)
    end

    for lane <- ["core", "floor"] do
      assert Enum.any?(evidence.manifest["files"], fn row ->
               row["lane"] == lane and
                 row["source_path"] == "phoenix/lib/phoenix/digester.ex" and
                 row["status"] == "present"
             end),
             "#{lane} source availability must be proved by its lane record"
    end

    missing_lane_source_manifest =
      Map.update!(evidence.manifest, "files", fn rows ->
        Enum.reject(rows, fn row ->
          row["lane"] == evidence.lane.name and
            row["source_path"] == "phoenix/lib/phoenix/digester.ex"
        end)
      end)

    missing_lane_source = %{evidence | manifest: missing_lane_source_manifest}

    error =
      assert_raise SweepEvidence.Error, fn ->
        SweepEvidence.resolve!(missing_lane_source, "phoenix/lib/phoenix/digester.ex:20")
      end

    assert error.reason == :missing_source
  end

  @tag :cn001
  test "CN-001 preserves identity and records its source-backed build carrier", ctx do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)
    ledger = original_identity_ledger!()

    record = cn001_record!(ctx.graph, evidence, ledger)

    assert_cn001_record!(record, ctx.graph, evidence, ledger)
    assert record.original_id == "CN-001"

    assert record.current_replacement_refs ==
             ledger.exclusions
             |> Enum.find(&(&1.id == "CN-001"))
             |> Map.fetch!(:current_replacement_refs)

    assert record.semantic_status == :cn001_project_build_replaced
    assert record.verdict == :source_backed_project_build
    assert record.disposition == :replaced
    assert length(record.coverage_carrier_refs) == 1

    assert record.carrier_loss_witness ==
             if(evidence.lane.name == "core",
               do: ["Elixir.Mix.Compilers.Protocol:compile/4"],
               else: []
             )

    if evidence.lane.name == "core" do
      omitted_core_citation = %{
        record
        | citations:
            Enum.reject(
              record.citations,
              &(elem(&1, 0) == "mix/lib/mix/compilers/protocol.ex:107")
            )
      }

      assert_raise ExUnit.AssertionError, fn ->
        assert_cn001_record!(omitted_core_citation, ctx.graph, evidence, ledger)
      end

      for omitted <- [
            %{record | matched_mfas: []},
            %{record | direct_callers: []},
            %{record | mfa_citations: %{}},
            %{record | caller_citations: %{}},
            %{record | coverage_carrier_refs: []},
            %{record | source_authority_gaps: [%{source_path: "missing"}]}
          ] do
        assert_raise ExUnit.AssertionError, fn ->
          assert_cn001_record!(omitted, ctx.graph, evidence, ledger)
        end
      end

      for citation_path <- [
            "mix/lib/mix/compilers/elixir.ex",
            "elixir/lib/protocol.ex"
          ] do
        citation =
          Enum.find(record.citations, &(citation_source_path!(elem(&1, 0)) == citation_path))

        assert citation != nil

        omitted_source = %{record | citations: List.delete(record.citations, citation)}

        assert_raise ExUnit.AssertionError, fn ->
          assert_cn001_record!(omitted_source, ctx.graph, evidence, ledger)
        end

        app = hd(String.split(citation_path, "/"))

        archived = %{
          evidence
          | installed:
              Map.put(evidence.installed, app, Path.join(evidence.archive_root, "missing-#{app}"))
        }

        assert SweepEvidence.resolve!(archived, elem(citation, 0)).origin == :archive

        missing_manifest = %{
          evidence
          | manifest:
              Map.update!(evidence.manifest, "files", fn rows ->
                Enum.reject(rows, &(&1["source_path"] == citation_path and &1["lane"] == "core"))
              end)
        }

        missing_error =
          assert_raise SweepEvidence.Error, fn ->
            SweepEvidence.resolve!(missing_manifest, elem(citation, 0))
          end

        assert missing_error.reason == :missing_source
      end

      caller_citations = List.flatten(Map.values(record.caller_citations))

      delegate_citations =
        record.citations
        |> Enum.filter(fn {citation, _} ->
          citation_source_path!(citation) in ["elixir/lib/protocol.ex", "elixir/lib/code.ex"]
        end)
        |> Enum.map(&elem(&1, 0))

      for citation <- Enum.uniq(caller_citations ++ delegate_citations) do
        omitted = %{
          record
          | citations: Enum.reject(record.citations, &(elem(&1, 0) == citation))
        }

        assert_raise ExUnit.AssertionError, fn ->
          assert_cn001_record!(omitted, ctx.graph, evidence, ledger)
        end
      end

      protocol_citation =
        Enum.find(
          record.citations,
          &(citation_source_path!(elem(&1, 0)) == "elixir/lib/protocol.ex")
        )

      protocol_archived = %{
        evidence
        | installed:
            Map.put(
              evidence.installed,
              "elixir",
              Path.join(evidence.archive_root, "missing-elixir")
            )
      }

      protocol_source = SweepEvidence.resolve!(protocol_archived, elem(protocol_citation, 0))
      assert protocol_source.origin == :archive
      File.write!(protocol_source.path, "altered exact source bytes")

      assert_raise SweepEvidence.Error, ~r/source_digest/, fn ->
        SweepEvidence.resolve!(protocol_archived, elem(protocol_citation, 0))
      end

      missing_carrier = %{
        ledger
        | exclusions:
            Enum.map(ledger.exclusions, fn
              %{id: "CN-001"} = row -> %{row | current_replacement_refs: []}
              row -> row
            end)
      }

      assert_raise ExUnit.AssertionError, fn ->
        cn001_record!(ctx.graph, evidence, missing_carrier)
      end

      unexpected_match = {Mix.Compilers.Protocol, :compile, 99}

      graph_with_new_match = %{
        ctx.graph
        | full_exported: MapSet.put(ctx.graph.full_exported, unexpected_match)
      }

      assert_raise ExUnit.AssertionError, fn ->
        cn001_record!(graph_with_new_match, evidence, ledger)
      end

      assert_raise ExUnit.AssertionError, fn ->
        assert_cn001_record!(%{record | carrier_loss_witness: []}, ctx.graph, evidence, ledger)
      end

      assert_raise ExUnit.AssertionError, fn ->
        cn001_project_build_loss_witness!(
          ctx.graph,
          hd(record.coverage_carrier_refs),
          List.delete(@exclusions, {Mix.Compilers.Protocol, :project_build})
        )
      end
    else
      invented_floor_export = %{
        record
        | module_exports: ["Elixir.Mix.Compilers.Protocol:compile/4"],
          matched_mfas: ["Elixir.Mix.Compilers.Protocol:compile/4"]
      }

      assert_raise ExUnit.AssertionError, fn ->
        assert_cn001_record!(invented_floor_export, ctx.graph, evidence, ledger)
      end
    end

    missing_identity = %{
      ledger
      | exclusions: Enum.reject(ledger.exclusions, &(&1.id == "CN-001"))
    }

    assert_raise ExUnit.AssertionError, ~r/original CN-001 identity is missing/, fn ->
      cn001_record!(ctx.graph, evidence, missing_identity)
    end
  end

  @tag :cn001
  test "CN-001 rejects a substituted project-build carrier reference", ctx do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)
    ledger = original_identity_ledger!()
    record = cn001_record!(ctx.graph, evidence, ledger)

    for wrong_ref <- ["source:EX:0", "source:CN:1", "source:EX:999"] do
      assert_raise ExUnit.AssertionError, fn ->
        cn001_project_build_loss_witness!(ctx.graph, wrong_ref)
      end

      substituted = %{record | coverage_carrier_refs: [wrong_ref]}

      assert_raise ExUnit.AssertionError, fn ->
        assert_cn001_record!(substituted, ctx.graph, evidence, ledger)
      end
    end
  end

  @tag :cn003
  test "CN-003 preserves its identity and traces the complete live lane disposition", ctx do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)
    ledger = original_identity_ledger!()
    record = cn003_record!(ctx.graph, evidence, ledger)

    assert_cn003_record!(record, ctx.graph, evidence, ledger)
    assert record.original_id == "CN-003"

    assert record.current_replacement_refs == [
             current_call_name_ref!({Phoenix.LiveView.ColocatedAssets, [:compile]})
           ]

    assert record.semantic_status == :cn003_retained
    assert record.retained_exclusion
    assert record.matched_mfas != []
    assert record.removal_witness != []
    assert record.overlap_mfas == []
  end

  @tag :cn004
  test "CN-004 preserves its identity and records complete exact-lane source authority", ctx do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)
    ledger = original_identity_ledger!()
    record = cn004_record!(ctx.graph, evidence, ledger)

    assert_cn004_record!(record, ctx.graph, evidence, ledger)
    assert record.original_id == "CN-004"
    assert record.current_replacement_refs == [cn004_carrier_ref!()]
    assert record.semantic_status == :cn004_replaced_by_expansion_carrier
    assert record.verdict in [:exact_compile_boundary_redundant]
    assert record.disposition == :replaced
    assert record.matched_mfas == ["Elixir.Plug.Builder:compile/3"]
    assert record.mode_branches |> Enum.map(& &1.mode) == [:compile, :runtime, :invalid]
    assert record.source_authority_gaps == []
    assert record.removal_witness == []
    assert record.overlap_mfas == ["Elixir.Plug.Builder:compile/3"]
    assert Enum.all?(record.caller_citations, fn {_caller, citations} -> citations != [] end)
  end

  @tag :cn001
  @tag :cn004
  test "CN-001 and CN-004 satisfy integrated original-identity acceptance", ctx do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)
    ledger = original_identity_ledger!()

    records = integrated_cn001_cn004_records!(ctx.graph, evidence, ledger)

    assert Map.keys(records) |> Enum.sort() == ["CN-001", "CN-004"]

    for id <- ["CN-001", "CN-004"] do
      omitted_identity = %{
        ledger
        | exclusions: Enum.reject(ledger.exclusions, &(&1.id == id))
      }

      assert_raise ExUnit.AssertionError, fn ->
        integrated_cn001_cn004_records!(ctx.graph, evidence, omitted_identity)
      end

      for {field, value} <- [
            {:semantic_status, :pending},
            {:current_replacement_refs, []}
          ] do
        incomplete_outcome = %{
          ledger
          | exclusions:
              Enum.map(ledger.exclusions, fn
                %{id: ^id} = row -> Map.put(row, field, value)
                row -> row
              end)
        }

        assert_raise ExUnit.AssertionError, fn ->
          integrated_cn001_cn004_records!(ctx.graph, evidence, incomplete_outcome)
        end
      end
    end

    changed_other_owner = %{
      ledger
      | exclusions:
          Enum.map(ledger.exclusions, fn
            %{id: "CN-002"} = row -> %{row | owner: "01.1.1.13"}
            row -> row
          end)
    }

    assert_raise ExUnit.AssertionError, fn ->
      integrated_cn001_cn004_records!(ctx.graph, evidence, changed_other_owner)
    end

    changed_metadata_owner = %{
      ledger
      | metadata: List.update_at(ledger.metadata, 0, &%{&1 | owner: "01.1.1.13"})
    }

    assert_raise ExUnit.AssertionError, fn ->
      integrated_cn001_cn004_records!(ctx.graph, evidence, changed_metadata_owner)
    end

    removed_cn004_source = %{
      evidence
      | manifest:
          Map.update!(evidence.manifest, "files", fn rows ->
            Enum.reject(
              rows,
              &(&1["lane"] == evidence.lane.name and
                  &1["source_path"] == "phoenix/lib/phoenix/router.ex")
            )
          end)
    }

    assert_raise SweepEvidence.Error, fn ->
      integrated_cn001_cn004_records!(ctx.graph, removed_cn004_source, ledger)
    end
  end

  @tag :cn004
  test "CN-004 rejects omitted match, caller, source, mode, and carrier evidence", ctx do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)
    ledger = original_identity_ledger!()
    record = cn004_record!(ctx.graph, evidence, ledger)
    other_lane = if evidence.lane.name == "core", do: "floor", else: "core"

    caller_citation_omissions =
      Enum.flat_map(record.caller_citations, fn {caller, citations} ->
        Enum.map(citations, fn citation ->
          Map.update!(record.caller_citations, caller, &List.delete(&1, citation))
        end)
      end)

    mode_branch_omissions = Enum.map(record.mode_branches, &List.delete(record.mode_branches, &1))

    delegate_branch_omissions =
      Enum.map(record.delegate_trace, &List.delete(record.delegate_trace, &1))

    citation_omissions =
      Enum.map(record.citations, &List.delete(record.citations, &1))

    for omitted <-
          [
            %{record | matched_mfas: []},
            %{record | mfa_citations: %{}},
            %{record | citations: List.delete_at(record.citations, 0)},
            %{record | mode_branches: Enum.take(record.mode_branches, 1)},
            %{
              record
              | direct_callers:
                  List.delete(record.direct_callers, "Elixir.Phoenix.Router:build_pipes/2")
            },
            %{
              record
              | caller_citations:
                  Map.delete(record.caller_citations, "Elixir.Phoenix.Router:build_pipes/2")
            },
            %{record | caller_input_trace: ""},
            %{record | delegate_trace: []},
            %{record | quoted_source_callsites: []},
            %{record | coverage_carriers: []},
            %{record | coverage_carrier_refs: []},
            %{record | verdict_explanation: ""},
            %{record | mfa_dispositions: %{}},
            %{
              record
              | source_sha256s: Map.delete(record.source_sha256s, "phoenix/lib/phoenix.ex")
            },
            %{record | overlap_mfas: []},
            %{record | lane: other_lane}
          ] ++
            Enum.map(caller_citation_omissions, &%{record | caller_citations: &1}) ++
            Enum.map(mode_branch_omissions, &%{record | mode_branches: &1}) ++
            Enum.map(delegate_branch_omissions, &%{record | delegate_trace: &1}) ++
            Enum.map(citation_omissions, &%{record | citations: &1}) do
      assert_raise ExUnit.AssertionError, fn ->
        assert_cn004_record!(omitted, ctx.graph, evidence, ledger)
      end
    end

    unexpected_match = {Plug.Builder, :compile, 4}

    graph_with_new_match = %{
      ctx.graph
      | full_exported: MapSet.put(ctx.graph.full_exported, unexpected_match)
    }

    assert_raise ExUnit.AssertionError, fn ->
      cn004_record!(graph_with_new_match, evidence, ledger)
    end

    graph_missing_match = %{
      ctx.graph
      | full_exported: MapSet.delete(ctx.graph.full_exported, {Plug.Builder, :compile, 3})
    }

    assert_raise ExUnit.AssertionError, fn ->
      cn004_record!(graph_missing_match, evidence, ledger)
    end

    without_carrier =
      Enum.reject(@exclusions, fn
        {{Plug.Builder, [:compile]}, :expansion, "plug/lib/plug/builder.ex:324"} -> true
        _entry -> false
      end)

    assert_raise ExUnit.AssertionError, ~r/needs one exact active carrier/, fn ->
      cn004_carriers!([{Plug.Builder, :compile, 3}], without_carrier)
    end

    assert_raise ExUnit.AssertionError, ~r/exact Plug.Builder compile source/, fn ->
      cn004_carriers!(
        [{Plug.Builder, :compile, 3}],
        [{{Plug.Builder, [:compile]}, :expansion, "phoenix/lib/phoenix.ex:72"}]
      )
    end

    missing_identity = %{
      ledger
      | exclusions: Enum.reject(ledger.exclusions, &(&1.id == "CN-004"))
    }

    assert_raise ExUnit.AssertionError, ~r/original CN-004 identity is missing/, fn ->
      cn004_record!(ctx.graph, evidence, missing_identity)
    end

    wrong_lane_evidence = %{evidence | lane: Map.put(evidence.lane, :name, other_lane)}

    assert_raise ExUnit.AssertionError, ~r/graph and source evidence lanes differ/, fn ->
      cn004_record!(ctx.graph, wrong_lane_evidence, ledger)
    end

    wrong_lane_graph = %{ctx.graph | lane: Map.put(ctx.graph.lane, :name, other_lane)}

    assert_raise ExUnit.AssertionError, ~r/graph and source evidence lanes differ/, fn ->
      cn004_record!(wrong_lane_graph, evidence, ledger)
    end
  end

  @tag :tmp_dir
  @tag :cn004
  test "CN-004 router/config sources resolve offline with lane-bound archive integrity", %{
    tmp_dir: tmp_dir
  } do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)
    lane = evidence.lane.name

    archive_evidence = %{
      evidence
      | installed: Map.put(evidence.installed, "phoenix", Path.join(tmp_dir, "absent-phoenix"))
    }

    Enum.each(cn004_source_sha_by_lane!(lane), fn {source_path, expected_sha} ->
      line = if source_path == "phoenix/lib/phoenix/router.ex", do: 818, else: 72
      citation = source_path <> ":#{line}"
      archived = SweepEvidence.resolve!(archive_evidence, citation)
      assert archived.origin == :archive
      assert archived.sha256 == expected_sha

      missing_manifest = %{
        archive_evidence.manifest
        | "files" =>
            Enum.reject(archive_evidence.manifest["files"], fn row ->
              row["lane"] == lane and row["source_path"] == source_path
            end)
      }

      assert_raise SweepEvidence.Error, ~r/missing_source/, fn ->
        SweepEvidence.resolve!(%{archive_evidence | manifest: missing_manifest}, citation)
      end

      File.write!(archived.path, "changed archived source")

      assert_raise SweepEvidence.Error, ~r/source_digest/, fn ->
        SweepEvidence.resolve!(archive_evidence, citation)
      end
    end)

    original = Path.expand("../fixtures/guards/exact_sources.tar.gz", __DIR__)
    {:ok, entries} = :erl_tar.extract(String.to_charlist(original), [:compressed, :memory])

    wrong_lane_entries =
      Enum.map(entries, fn
        {~c"manifest.json", data} ->
          manifest = JSON.decode!(data)

          wrong_lane_manifest =
            Map.update!(manifest, "files", fn rows ->
              Enum.map(rows, fn row ->
                if row["lane"] == "floor" and row["source_path"] == "phoenix/lib/phoenix.ex",
                  do: Map.put(row, "url", "https://repo.hex.pm/tarballs/phoenix-1.8.16.tar"),
                  else: row
              end)
            end)

          {~c"manifest.json", JSON.encode!(wrong_lane_manifest)}

        entry ->
          entry
      end)

    wrong_lane_archive = Path.join(tmp_dir, "cn004-wrong-lane.tar.gz")

    :ok =
      :erl_tar.create(String.to_charlist(wrong_lane_archive), wrong_lane_entries, [:compressed])

    wrong_lane_sha =
      :crypto.hash(:sha256, File.read!(wrong_lane_archive)) |> Base.encode16(case: :lower)

    assert_raise SweepEvidence.Error, ~r/source_identity/, fn ->
      SweepEvidence.load_archive!(wrong_lane_archive, wrong_lane_sha)
    end
  end

  @tag :cn006
  test "CN-006 preserves both exact-lane re:compile arities with source and row witnesses", ctx do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)
    ledger = original_identity_ledger!()
    record = cn006_record!(ctx.graph, evidence, ledger)

    assert_cn006_record!(record, ctx.graph, evidence, ledger)
    assert record.original_id == "CN-006"
    assert record.current_replacement_refs == [current_call_name_ref!({:re, [:compile]})]
    assert record.semantic_status == :cn006_retained
    assert record.matched_mfas == Map.fetch!(@cn006_expected_matches_by_lane, evidence.lane.name)
    assert record.verdict == :retained_regex_data_native_boundary
    assert record.disposition == :retained_non_module_compile
    assert record.removal_witness == record.matched_mfas
    assert record.overlap_mfas == []
    assert record.direct_callers != []
  end

  @tag :cn006
  test "CN-006 rejects an omitted arity, source branch, caller set and witness", ctx do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)
    ledger = original_identity_ledger!()
    record = cn006_record!(ctx.graph, evidence, ledger)
    other_lane = if evidence.lane.name == "core", do: "floor", else: "core"

    for omitted <- [
          %{record | matched_mfas: List.delete_at(record.matched_mfas, 1)},
          %{record | citations: List.delete_at(record.citations, 0)},
          %{record | arity_traces: Map.delete(record.arity_traces, "re:compile/2")},
          %{record | direct_callers: []},
          %{record | caller_input_trace: ""},
          %{record | delegate_trace: []},
          %{record | removal_witness: []},
          %{record | overlap_mfas: record.matched_mfas},
          %{record | lane: other_lane}
        ] do
      assert_raise ExUnit.AssertionError, fn ->
        assert_cn006_record!(omitted, ctx.graph, evidence, ledger)
      end
    end

    graph_with_new_match = %{
      ctx.graph
      | full_exported: MapSet.put(ctx.graph.full_exported, {:re, :compile, 3})
    }

    assert_raise ExUnit.AssertionError, fn ->
      cn006_record!(graph_with_new_match, evidence, ledger)
    end

    missing_identity = %{
      ledger
      | exclusions: Enum.reject(ledger.exclusions, &(&1.id == "CN-006"))
    }

    assert_raise ExUnit.AssertionError, ~r/original CN-006 identity is missing/, fn ->
      cn006_record!(ctx.graph, evidence, missing_identity)
    end

    wrong_lane_evidence = %{evidence | lane: Map.put(evidence.lane, :name, other_lane)}

    assert_raise ExUnit.AssertionError, ~r/graph and source evidence lanes differ/, fn ->
      cn006_record!(ctx.graph, wrong_lane_evidence, ledger)
    end

    wrong_lane_graph = %{ctx.graph | lane: Map.put(ctx.graph.lane, :name, other_lane)}

    assert_raise ExUnit.AssertionError, ~r/graph and source evidence lanes differ/, fn ->
      cn006_record!(wrong_lane_graph, evidence, ledger)
    end
  end

  @tag :cn003
  test "CN-003 rejects omitted row evidence, new matches and cross-lane substitutions", ctx do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)
    ledger = original_identity_ledger!()
    record = cn003_record!(ctx.graph, evidence, ledger)
    other_lane = if evidence.lane.name == "core", do: "floor", else: "core"

    for omitted <- [
          %{record | matched_mfas: tl(record.matched_mfas)},
          %{record | citations: List.delete_at(record.citations, 0)},
          %{record | direct_callers: []},
          %{record | removal_witness: []},
          %{record | lane: other_lane}
        ] do
      assert_raise ExUnit.AssertionError, fn ->
        assert_cn003_record!(omitted, ctx.graph, evidence, ledger)
      end
    end

    unexpected_match = {Phoenix.LiveView.ColocatedAssets, :compile, 99}

    graph_with_new_match = %{
      ctx.graph
      | full_exported: MapSet.put(ctx.graph.full_exported, unexpected_match)
    }

    assert_raise ExUnit.AssertionError, fn ->
      cn003_record!(graph_with_new_match, evidence, ledger)
    end

    missing_identity = %{
      ledger
      | exclusions: Enum.reject(ledger.exclusions, &(&1.id == "CN-003"))
    }

    assert_raise ExUnit.AssertionError, ~r/original CN-003 identity is missing/, fn ->
      cn003_record!(ctx.graph, evidence, missing_identity)
    end

    wrong_lane_evidence = %{evidence | lane: Map.put(evidence.lane, :name, other_lane)}

    assert_raise ExUnit.AssertionError, ~r/graph and source evidence lanes differ/, fn ->
      cn003_record!(ctx.graph, wrong_lane_evidence, ledger)
    end

    wrong_lane_graph = %{ctx.graph | lane: Map.put(ctx.graph.lane, :name, other_lane)}

    assert_raise ExUnit.AssertionError, ~r/graph and source evidence lanes differ/, fn ->
      cn003_record!(wrong_lane_graph, evidence, ledger)
    end
  end

  test "exact guard coverage supersedes a preserved call-name exclusion" do
    fronts = [
      {Phoenix.LiveView.ColocatedAssets, :compile, 0}
    ]

    for {module, function, arity} = front <- fronts do
      exclusion =
        Enum.find(@call_name_exclusions, fn
          {{^module, functions}, _reason, _citations} -> function in functions
          _entry -> false
        end)

      assert exclusion
      assert call_name_exclusion_covered_by_exact_tier?(exclusion, [front], [front])

      refute call_name_exclusion_covered_by_exact_tier?(exclusion, [front], [])

      refute call_name_exclusion_covered_by_exact_tier?(exclusion, [front], [
               {module, function, :_}
             ])

      refute call_name_exclusion_covered_by_exact_tier?(
               exclusion,
               [front, {module, function, arity + 1}],
               [front]
             )
    end
  end

  test "every barrier-module and sink-delegate export is covered or excluded with a cited reason",
       ctx do
    tier = BannedCalls.banned_mfas()
    names = BannedCalls.banned_names()
    boundary = boundary_set(ctx.graph, tier, names)
    delegates = delegate_modules(ctx.graph)
    front = front_of_barrier(ctx.graph, tier, names)
    uncovered = Enum.reject(boundary, &covered?(&1, tier, names))
    matched = matched_boundary(uncovered, @boundary_exclusions)
    undisposed = Enum.reject(uncovered, &MapSet.member?(matched, &1))

    assert :erts_internal in delegates,
           "derived sink delegates: #{inspect(Enum.sort(delegates))}"

    assert {:code, :get_path, 0} in front
    assert {:code, :add_patha, 1} in boundary

    assert {:erts_internal, :prepare_loading, 2} in boundary_undisposed(
             boundary,
             Enum.reject(tier, &(&1 == {:erts_internal, :prepare_loading, :_})),
             names
           )

    assert {:code_server, :call, 1} in boundary_undisposed(
             boundary,
             Enum.reject(tier, &(&1 == {:code_server, :_, :_})),
             names
           )

    assert {:code, :add_patha, 1} in boundary_undisposed(
             boundary,
             Enum.reject(tier, &(&1 == {:code, :add_patha, :_})),
             names
           )

    assert undisposed == [],
           "undisposed boundary exports:\n" <>
             Enum.map_join(Enum.sort(undisposed), "\n", &inspect/1) <>
             "\nundisposed sizes by module: #{inspect(Enum.frequencies_by(undisposed, &elem(&1, 0)))}" <>
             "\nderived delegate set: #{inspect(Enum.sort(delegates), limit: :infinity)}"

    module_exclusion = Enum.find(@boundary_exclusions, &is_atom(elem(&1, 0)))
    assert module_exclusion != nil, "expected at least one module-level boundary exclusion"
    {matcher, _reason, _citation} = module_exclusion
    matched_by_module = Enum.filter(uncovered, &boundary_match?(matcher, &1))
    without_module_exclusion = List.delete(@boundary_exclusions, module_exclusion)

    undisposed_without_module =
      Enum.reject(
        uncovered,
        &MapSet.member?(matched_boundary(uncovered, without_module_exclusion), &1)
      )

    assert matched_by_module != []
    assert Enum.all?(matched_by_module, &(&1 in undisposed_without_module))

    unmatched_exclusions =
      Enum.reject(@boundary_exclusions, fn entry ->
        Enum.any?(uncovered, &boundary_match?(elem(entry, 0), &1)) or
          lane_specific_boundary?(entry, boundary)
      end)

    assert unmatched_exclusions == [],
           "boundary exclusions matching no uncovered export: #{inspect(unmatched_exclusions)}"
  end

  test "removing a tier entry leaves its front door undisposed", ctx do
    tier = Enum.reject(BannedCalls.banned_mfas(), &(&1 == {Mix.Tasks.Run, :_, :_}))
    undisposed = undisposed(ctx.graph, tier, BannedCalls.banned_names())

    assert {Mix.Tasks.Run, :run, 1} in undisposed
  end

  test "every function the sweep reaches is covered by the tier or excluded with a reason", ctx do
    tier = BannedCalls.banned_mfas()
    names = BannedCalls.banned_names()
    rows = dispositions(ctx.graph, tier, names)
    undisposed = for {mfa, nil} <- rows, do: mfa
    counts = counts(ctx.graph, rows, undisposed)

    assert undisposed == [],
           "#{counts}\n" <> Enum.map_join(undisposed, "\n", &witness_line(ctx.graph, &1))
  end

  test "every exclusion names a known reason and every citation is an app-relative source line" do
    invalid =
      Enum.reject(
        @exclusions ++ @call_name_exclusions ++ @boundary_exclusions,
        &valid_exclusion?/1
      )

    assert invalid == [], "invalid exclusion records: #{inspect(invalid)}"
  end
end
