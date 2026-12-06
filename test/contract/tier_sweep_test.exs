defmodule Fablebook.Contract.GeneratorDispatchCoreEvidenceTest do
  use ExUnit.Case, async: false

  alias Fablebook.Test.GeneratorDispatchCallerAEvidence
  alias Fablebook.Test.GeneratorDispatchCallerBEvidence
  alias Fablebook.Test.GeneratorDispatchCoreEvidence
  alias Fablebook.Test.GeneratorDispatchFloorCallerAEvidence
  alias Fablebook.Test.GeneratorDispatchFloorCallerBEvidence
  alias Fablebook.Test.GeneratorDispatchFloorEvidence
  alias Fablebook.Test.SweepEvidence

  @archive Path.expand("../fixtures/guards/exact_sources.tar.gz", __DIR__)
  @sources %{
    "asn1/src/asn1ct_func.erl" =>
      {4465, "da8b3b3e951120b1cdbd0622b72d698bd3103c92341d42ba4c6556388818e753"},
    "stdlib/src/gen_server.erl" =>
      {114_546, "45e1cea8e87a49c8f6cec49ec50e082dde6690c3696f9e67de376947fc8f34a3"},
    "stdlib/src/gen.erl" =>
      {27_099, "b828697b055865df24aad48ec4cd7f23821fa54a7aa2baa0408a444a5d0d04be"},
    "stdlib/src/proc_lib.erl" =>
      {57_067, "a8fc8e94f9ad47ace46cd204fc5eb6fd227c09787f3be906d80d2e4547e6a8c5"},
    "asn1/src/asn1ct_rtt.erl" =>
      {135_654, "dbdbad10a9af2d46dd617315ef63e226f8425de0ad64a3446058200980d67374"}
  }

  @tag :generator_dispatch_011118
  test "core support identities and callback trace resolve from the exact archive" do
    evidence = archive_only_evidence!()
    [record] = GeneratorDispatchCoreEvidence.records()

    assert record.original_id == "EX-107"
    assert record.semantic_status == :pending
    assert length(record.exact_sources) == 5

    for {path, {bytes, sha256}} <- @sources do
      source = SweepEvidence.resolve!(evidence, path <> ":1")
      assert source.origin == :archive
      assert source.sha256 == sha256
      assert File.stat!(source.path).size == bytes
    end

    for {citation, expected} <- record.callback_trace do
      source = SweepEvidence.resolve!(evidence, citation)
      assert source.origin == :archive
      assert source.text =~ expected
    end
  end

  @tag :generator_dispatch_011118
  test "the complete core RTT code/0 body is literal table data and rejects altered shapes" do
    evidence = archive_only_evidence!()
    source = SweepEvidence.resolve!(evidence, "asn1/src/asn1ct_rtt.erl:542")
    bytes = File.read!(source.path)
    body = rtt_body!(bytes)
    grammar = rtt_grammar()

    assert Regex.match?(grammar, body)
    assert length(Regex.scan(Regex.compile!(row_pattern()), body)) == 258

    refute Regex.match?(
             grammar,
             String.replace(body, "<<\"", "<<integer_to_binary(1)>>", global: false)
           )

    refute Regex.match?(
             grammar,
             String.replace(body, "{{ber,ber_encode,1}", "{{erlang,apply(),1}", global: false)
           )

    refute Regex.match?(grammar, body <> " erlang:halt().")
    truncated = String.trim_trailing(body) |> then(&binary_part(&1, 0, byte_size(&1) - 2))
    refute Regex.match?(grammar, truncated)
  end

  @tag :generator_dispatch_011118
  test "core caller batch A sources and generated-call traces resolve from the exact archive" do
    evidence = archive_only_evidence!()
    record = GeneratorDispatchCallerAEvidence.record()

    assert record.original_id == "EX-107"
    assert record.semantic_status == :pending
    assert length(record.exact_sources) == 5
    assert length(record.reviews) == 4

    for {path, bytes, sha256} <- record.exact_sources do
      source = SweepEvidence.resolve!(evidence, path <> ":1")
      assert source.origin == :archive
      assert source.sha256 == sha256
      assert File.stat!(source.path).size == bytes
    end

    for review <- record.reviews do
      assert String.length(review.finding) > 120

      for {citation, expected} <- review.citations do
        source = SweepEvidence.resolve!(evidence, citation)
        assert source.origin == :archive
        assert source.text =~ expected, citation
      end
    end
  end

  @tag :generator_dispatch_011118
  test "core caller batch B completes selected-MFA and full direct-edge evidence" do
    evidence = archive_only_evidence!()
    record = GeneratorDispatchCallerBEvidence.record()
    [core] = GeneratorDispatchCoreEvidence.records()

    assert length(record.exact_sources) == 5
    assert length(record.reviews) == 4
    assert length(core.selected_function_evidence) == 11

    expected_mfas =
      MapSet.new([
        {:asn1ct_func, :call, 3},
        {:asn1ct_func, :call_gen, 3},
        {:asn1ct_func, :call_gen, 4},
        {:asn1ct_func, :generate, 1},
        {:asn1ct_func, :handle_call, 3},
        {:asn1ct_func, :handle_cast, 2},
        {:asn1ct_func, :init, 1},
        {:asn1ct_func, :is_used, 1},
        {:asn1ct_func, :need, 1},
        {:asn1ct_func, :start_link, 0},
        {:asn1ct_func, :terminate, 2}
      ])

    assert MapSet.new(core.selected_function_evidence, & &1.mfa) == expected_mfas

    for {path, bytes, sha256} <- record.exact_sources do
      source = SweepEvidence.resolve!(evidence, path <> ":1")
      assert source.origin == :archive
      assert source.sha256 == sha256
      assert File.stat!(source.path).size == bytes
    end

    for review <- record.reviews do
      assert String.length(review.finding) > 120

      for {citation, expected} <- review.citations do
        source = SweepEvidence.resolve!(evidence, citation)
        assert source.origin == :archive
        assert source.text =~ expected, citation
      end
    end

    for function <- core.selected_function_evidence,
        {citation, expected} <- function.citations do
      source = SweepEvidence.resolve!(evidence, citation)
      assert source.origin == :archive
      assert source.text =~ expected, citation
      assert String.length(function.trace) > 100
    end

    assert Enum.count(
             core.selected_function_evidence,
             &(&1.interim_disposition == :active_dynamic_atom_creation_candidate)
           ) == 1

    assert length(record.incoming_edges) == 28

    external_callers =
      record.incoming_edges
      |> Enum.map(& &1.caller)
      |> Enum.reject(&match?({:asn1ct_func, _, _}, &1))
      |> MapSet.new()

    assert MapSet.size(external_callers) == 25

    for edge <- record.incoming_edges, {citation, expected} <- edge.citations do
      source = SweepEvidence.resolve!(evidence, citation)
      assert source.origin == :archive
      assert source.text =~ expected, citation
    end
  end

  @tag :generator_dispatch_011118
  test "floor support identities, callback path and all selected-function traces resolve from the exact archive" do
    evidence = archive_only_evidence!("floor")
    record = GeneratorDispatchFloorEvidence.record()

    assert record.original_id == "EX-107"
    assert record.semantic_status == :pending
    assert length(record.exact_sources) == 5
    assert length(record.selected_function_evidence) == 11

    for {path, bytes, sha256} <- record.exact_sources do
      source = SweepEvidence.resolve!(evidence, path <> ":1")
      assert source.origin == :archive
      assert source.sha256 == sha256
      assert File.stat!(source.path).size == bytes
    end

    for {citation, expected} <- record.callback_trace do
      source = SweepEvidence.resolve!(evidence, citation)
      assert source.origin == :archive
      assert source.text =~ expected, citation
    end

    for function <- record.selected_function_evidence,
        {citation, expected} <- function.citations do
      source = SweepEvidence.resolve!(evidence, citation)
      assert source.origin == :archive
      assert source.text =~ expected, citation
      assert String.length(function.trace) > 100
    end

    assert Enum.count(
             record.selected_function_evidence,
             &(&1.interim_disposition == :active_dynamic_atom_creation_candidate)
           ) == 1
  end

  @tag :generator_dispatch_011118
  test "the complete floor RTT code/0 body is literal table data and rejects altered shapes" do
    evidence = archive_only_evidence!("floor")
    source = SweepEvidence.resolve!(evidence, "asn1/src/asn1ct_rtt.erl:534")
    body = rtt_body!(File.read!(source.path))
    grammar = rtt_grammar()

    [record] = [
      GeneratorDispatchFloorEvidence.record()
    ]

    assert record.rtt_literal_body == %{
             start_line: 534,
             end_line: 1039,
             bytes: byte_size(body),
             sha256: :crypto.hash(:sha256, body) |> Base.encode16(case: :lower),
             rows: 254,
             grammar: :pass,
             controls: [:computed_payload, :expression_in_mfa, :trailing_code, :truncation]
           }

    assert Regex.match?(grammar, body)
    assert length(Regex.scan(Regex.compile!(row_pattern()), body)) == 254

    computed_payload = String.replace(body, <<"<<\"">>, "<<integer_to_binary(1)>>", global: false)

    expression_in_mfa =
      String.replace(body, "{{ber,ber_decode_erlang,1}", "{{erlang,apply(),1}", global: false)

    assert computed_payload != body
    assert expression_in_mfa != body
    refute Regex.match?(grammar, computed_payload)
    refute Regex.match?(grammar, expression_in_mfa)
    refute Regex.match?(grammar, body <> " erlang:halt().")

    truncated = String.trim_trailing(body) |> then(&binary_part(&1, 0, byte_size(&1) - 2))
    refute Regex.match?(grammar, truncated)
  end

  @tag :generator_dispatch_011118
  test "floor caller batch A identities, generated-call traces and direct edges resolve from the exact archive" do
    evidence = archive_only_evidence!("floor")
    record = GeneratorDispatchFloorCallerAEvidence.record()

    assert record.original_id == "EX-107"
    assert record.semantic_status == :pending
    assert length(record.exact_sources) == 5
    assert length(record.reviews) == 4
    assert length(record.incoming_edges) == 17

    for {path, bytes, sha256} <- record.exact_sources do
      source = SweepEvidence.resolve!(evidence, path <> ":1")
      assert source.origin == :archive
      assert source.sha256 == sha256
      assert File.stat!(source.path).size == bytes
    end

    for review <- record.reviews do
      assert String.length(review.finding) > 120

      for {citation, expected} <- review.citations do
        source = SweepEvidence.resolve!(evidence, citation)
        assert source.origin == :archive
        assert source.text =~ expected, citation
      end
    end

    for edge <- record.incoming_edges, {citation, expected} <- edge.citations do
      source = SweepEvidence.resolve!(evidence, citation)
      assert source.origin == :archive
      assert source.text =~ expected, citation
    end

    [per_review] =
      Enum.filter(record.reviews, &(&1.source_path == "asn1/src/asn1ct_constructed_per.erl"))

    assert String.contains?(per_review.finding, "caller-derived compiler metadata")
    assert String.contains?(per_review.finding, "no user-controlled-input claim")
  end

  @tag :generator_dispatch_011118
  test "floor caller batch B completes all eleven findings and the exact 28-edge caller graph" do
    evidence = archive_only_evidence!("floor")
    record = GeneratorDispatchFloorCallerBEvidence.record()
    support = GeneratorDispatchFloorEvidence.record()
    caller_a = GeneratorDispatchFloorCallerAEvidence.record()

    assert record.original_id == "EX-107"
    assert record.owner == "01.1.1.4"
    assert record.semantic_status == :pending
    assert length(record.exact_sources) == 5
    assert length(record.reviews) == 4
    assert length(record.selected_function_evidence) == 11

    all_sources = [support, caller_a, record] |> Enum.flat_map(& &1.exact_sources)
    assert MapSet.size(MapSet.new(all_sources, &elem(&1, 0))) == 13

    for {path, bytes, sha256} <- record.exact_sources do
      source = SweepEvidence.resolve!(evidence, path <> ":1")
      assert source.origin == :archive
      assert source.sha256 == sha256
      assert File.stat!(source.path).size == bytes
    end

    for review <- record.reviews do
      assert String.length(review.finding) > 120

      for {citation, expected} <- review.citations do
        source = SweepEvidence.resolve!(evidence, citation)
        assert source.origin == :archive
        assert source.text =~ expected, citation
      end
    end

    assert length(record.incoming_edges) == 28
    external_edges = Enum.reject(record.incoming_edges, &match?({:asn1ct_func, _, _}, &1.caller))
    assert length(external_edges) == 27
    assert MapSet.size(MapSet.new(external_edges, & &1.caller)) == 25

    for edge <- record.incoming_edges, {citation, expected} <- edge.citations do
      source = SweepEvidence.resolve!(evidence, citation)
      assert source.origin == :archive
      assert source.text =~ expected, citation
    end
  end

  defp rtt_body!(bytes) do
    [_, body] = Regex.run(~r/\ncode\(\) ->\n([\s\S]*)\z/, bytes)
    body
  end

  defp rtt_grammar do
    row = row_pattern()
    Regex.compile!("\\A\\s*\\[#{row}(?:,\\s*#{row})*\\]\\.\\s*\\z")
  end

  defp row_pattern do
    ~S/\{\{[a-z][A-Za-z0-9_]*,[a-z][A-Za-z0-9_]*,[0-9]+\},\s*<<"(?:[^"\\]|\\.)*">>\}/
  end

  defp archive_only_evidence!(lane \\ "core") do
    archive = SweepEvidence.load_archive!(@archive, SweepEvidence.archive_sha256())
    on_exit(fn -> File.rm_rf!(archive.archive_root) end)

    Map.merge(archive, %{
      lane: %{name: lane},
      installed: Map.new(~w(asn1 stdlib), &{&1, Path.join(archive.archive_root, "missing-#{&1}")})
    })
  end
end

defmodule Fablebook.Contract.ExternalTransformEvidenceTest do
  use ExUnit.Case, async: false

  alias Fablebook.Test.ExternalTransformEvidence
  alias Fablebook.Test.SweepEvidence

  @archive Path.expand("../fixtures/guards/exact_sources.tar.gz", __DIR__)

  @tag :external_transform_011117
  test "core exact ASN.1 sources resolve only from the approved archive" do
    evidence = archive_only_evidence!("core")

    assert Map.keys(ExternalTransformEvidence.core_identities()) |> MapSet.new() ==
             MapSet.new([
               "asn1/src/asn1ct_eval_ext.erl",
               "asn1/src/asn1ct_constructed_ber_bin_v2.erl",
               "asn1/src/asn1ct_constructed_per.erl",
               "asn1/src/asn1ct_value.erl",
               "asn1/src/asn1ct_rtt.erl"
             ])

    for {path, {bytes, sha256}} <- ExternalTransformEvidence.core_identities() do
      source = SweepEvidence.resolve!(evidence, path <> ":1")
      assert source.origin == :archive
      assert source.sha256 == sha256
      assert File.stat!(source.path).size == bytes
    end
  end

  @tag :external_transform_011117
  test "floor exact ASN.1 sources resolve independently from the approved archive" do
    evidence = archive_only_evidence!("floor")

    for {path, {bytes, sha256}} <- ExternalTransformEvidence.floor_identities() do
      source = SweepEvidence.resolve!(evidence, path <> ":1")
      assert source.origin == :archive
      assert source.sha256 == sha256
      assert File.stat!(source.path).size == bytes
      assert source.path =~ "/floor/"
    end

    assert map_size(ExternalTransformEvidence.floor_identities()) == 5
  end

  @tag :external_transform_011117
  test "core helper reviews cite complete helpers and distinct generated, dynamic, and template paths" do
    record = ExternalTransformEvidence.lane_record("core")
    evidence = archive_only_evidence!("core")

    assert record.method == :source_only
    assert_interval!(record)

    assert MapSet.new(Enum.map(record.reviews, & &1.mfa)) ==
             MapSet.new(ExternalTransformEvidence.helper_mfas())

    for review <- record.reviews do
      assert review.reviewed_ranges != []
      assert review.disposition == :fixed_shape_data_transform
      assert String.length(review.rationale) > 100

      assert review.bytes ==
               elem(
                 Map.fetch!(ExternalTransformEvidence.core_identities(), review.source_path),
                 0
               )

      for {citation, expected} <- review.citations do
        source = SweepEvidence.resolve!(evidence, citation)
        assert source.origin == :archive
        assert source.sha256 == review.sha256
        assert source.text =~ expected, citation
      end
    end

    assert Enum.any?(record.generated_call_evidence, &String.contains?(elem(&1, 1), "{call,ext,"))

    assert Enum.any?(
             record.dynamic_dispatch_evidence,
             &String.contains?(elem(&1, 1), "asn1ct_eval_ext:T(Val)")
           )

    assert Enum.any?(
             record.runtime_template_evidence,
             &String.contains?(elem(&1, 1), "assert_defined")
           )

    assert record.ordinary_xref == :no_incoming_edges_is_not_semantic_evidence

    for evidence_group <- [
          record.generated_call_evidence,
          record.pre_generated_atom_evidence,
          record.dynamic_dispatch_evidence,
          record.runtime_template_evidence
        ],
        {citation, expected} <- evidence_group do
      source = SweepEvidence.resolve!(evidence, citation)
      assert source.origin == :archive
      assert source.text =~ expected, citation
    end
  end

  @tag :external_transform_011117
  test "floor helper reviews use floor citations and preserve generated, dynamic, and template evidence" do
    record = ExternalTransformEvidence.lane_record("floor")
    evidence = archive_only_evidence!("floor")

    assert record.lane == "floor"
    assert record.method == :source_only
    assert_interval!(record)

    assert MapSet.new(Enum.map(record.reviews, & &1.mfa)) ==
             MapSet.new(ExternalTransformEvidence.helper_mfas())

    for review <- record.reviews do
      assert review.source_path == "asn1/src/asn1ct_eval_ext.erl"

      assert review.sha256 ==
               elem(
                 Map.fetch!(ExternalTransformEvidence.floor_identities(), review.source_path),
                 1
               )

      assert review.bytes ==
               elem(
                 Map.fetch!(ExternalTransformEvidence.floor_identities(), review.source_path),
                 0
               )

      assert review.disposition == :fixed_shape_data_transform
      assert String.length(review.rationale) > 100

      for {citation, expected} <- review.citations do
        source = SweepEvidence.resolve!(evidence, citation)
        assert source.origin == :archive
        assert source.sha256 == review.sha256
        assert source.text =~ expected, citation
      end
    end

    assert record.lane_differences != []

    for evidence_group <- [
          record.generated_call_evidence,
          record.pre_generated_atom_evidence,
          record.dynamic_dispatch_evidence,
          record.runtime_template_evidence
        ],
        {citation, expected} <- evidence_group do
      source = SweepEvidence.resolve!(evidence, citation)
      assert source.origin == :archive
      assert source.text =~ expected, citation
    end
  end

  defp archive_only_evidence!(lane) do
    evidence = SweepEvidence.load_archive!(@archive, SweepEvidence.archive_sha256())
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)

    Map.merge(evidence, %{
      lane: %{name: lane},
      installed: %{"asn1" => Path.join(evidence.archive_root, "missing-asn1")}
    })
  end

  defp assert_interval!(record) do
    assert record.started_at < record.completed_at
    {:ok, started, 0} = DateTime.from_iso8601(record.started_at)
    {:ok, completed, 0} = DateTime.from_iso8601(record.completed_at)
    assert DateTime.diff(completed, started, :second) == record.elapsed_seconds

    for review <- record.reviews do
      assert review.started_at == record.started_at
      assert review.completed_at == record.completed_at
      assert review.elapsed_seconds == record.elapsed_seconds
    end
  end
end

defmodule Fablebook.Contract.ParserTokenizerEvidenceTest do
  use ExUnit.Case, async: false

  alias Fablebook.Test.ParserTokenizerEvidence
  alias Fablebook.Test.SweepEvidence

  @archive Path.expand("../fixtures/guards/exact_sources.tar.gz", __DIR__)
  @core_sources %{
    "asn1/src/asn1ct_parser2.erl" => {
      73_086,
      "9542877f5446e3a38fff2c892b67f19d52075bd4c05c6b43dc7b46fbf159cfb4"
    },
    "asn1/src/asn1ct_tok.erl" => {
      11_657,
      "4ec523645deaacaf4452cc443ceb27c217b6a6dd6ba63eeaa771c5e4cce58222"
    }
  }
  @floor_sources %{
    "asn1/src/asn1ct_parser2.erl" => {
      72_969,
      "7fddafa8be67b9388e42e4f1332f93ace5d0607d8090f308b35df4acc9b8fb30"
    },
    "asn1/src/asn1ct_tok.erl" => {
      11_540,
      "4d8bde4d0da13582c1da72d235168521d2ebdbdd98b41635edece96afe5a1bf2"
    }
  }

  @core_reviewed_ranges %{
    "asn1/src/asn1ct_parser2.erl" => 1..2309,
    "asn1/src/asn1ct_tok.erl" => 1..376
  }

  @core_mfas [
    {:asn1ct_parser2, :parse, 2},
    {:asn1ct_parser2, :format_error, 1},
    {:asn1ct_tok, :file, 1},
    {:asn1ct_tok, :format_error, 1}
  ]

  @core_edges [
    {{:asn1ct, :scan_pass, 1}, {:asn1ct_tok, :file, 1}},
    {{:asn1ct, :set_scan_parse_pass_1, 2}, {:asn1ct_tok, :file, 1}},
    {{:asn1ct, :set_scan_parse_pass_1, 2}, {:asn1ct_parser2, :parse, 2}},
    {{:asn1ct, :parse_pass, 1}, {:asn1ct_parser2, :parse, 2}}
  ]

  @tag :parser_tokenizer_011116
  test "core parser and tokenizer identities resolve through the existing archive" do
    evidence = archive_only_evidence!("core")

    for {path, {bytes, sha256}} <- @core_sources do
      source = SweepEvidence.resolve!(evidence, path <> ":1")
      assert source.origin == :archive
      assert source.sha256 == sha256
      assert File.stat!(source.path).size == bytes
    end

    assert Enum.any?(ParserTokenizerEvidence.records(), &(&1.lane == "core")),
           "the core parser/tokenizer source-only review record is missing"
  end

  @tag :parser_tokenizer_011116
  test "floor parser and tokenizer identities resolve through the existing archive" do
    evidence = archive_only_evidence!("floor")

    for {path, {bytes, sha256}} <- @floor_sources do
      source = SweepEvidence.resolve!(evidence, path <> ":1")
      assert source.origin == :archive
      assert source.sha256 == sha256
      assert File.stat!(source.path).size == bytes
    end

    assert Enum.any?(ParserTokenizerEvidence.records(), &(&1.lane == "floor")),
           "the floor parser/tokenizer source-only review record is missing"
  end

  @tag :parser_tokenizer_011116
  test "core review records cover the selected functions with complete source-only traces" do
    record = lane_record!("core")
    evidence = archive_only_evidence!("core")
    assert_valid_lane_record!(record, evidence)

    assert MapSet.new(Enum.map(record.reviews, & &1.mfa)) == MapSet.new(@core_mfas)

    assert MapSet.new(Enum.map(record.caller_edges, &{&1.caller, &1.target})) ==
             MapSet.new(@core_edges)
  end

  @tag :parser_tokenizer_011116
  test "core caller wrapper context stays separate from the four direct graph edges" do
    record = lane_record!("core")
    evidence = archive_only_evidence!("core")

    assert MapSet.new(Enum.map(record.caller_edges, &{&1.caller, &1.target})) ==
             MapSet.new(@core_edges)

    assert record.wrapper.caller == {:asn1ct, :set_scan_parse_pass, 1}
    assert record.wrapper.target == {:asn1ct, :set_scan_parse_pass_1, 2}
    assert record.wrapper.citations != []

    for {citation, expected} <- record.wrapper.citations do
      assert SweepEvidence.resolve!(evidence, citation).text =~ expected
    end
  end

  @tag :parser_tokenizer_011116
  test "core review integrity rejects omitted records, edges, citations and invalid intervals" do
    record = lane_record!("core")
    evidence = archive_only_evidence!("core")
    assert_valid_lane_record!(record, evidence)

    assert_raise ExUnit.AssertionError, fn ->
      assert_valid_lane_record!(%{record | reviews: tl(record.reviews)}, evidence)
    end

    assert_raise ExUnit.AssertionError, fn ->
      assert_valid_lane_record!(%{record | caller_edges: tl(record.caller_edges)}, evidence)
    end

    [review | rest] = record.reviews

    assert_raise ExUnit.AssertionError, fn ->
      assert_valid_lane_record!(%{record | reviews: [%{review | citations: []} | rest]}, evidence)
    end

    assert_raise ExUnit.AssertionError, fn ->
      assert_valid_lane_record!(
        %{record | reviews: [%{review | elapsed_seconds: 0} | rest]},
        evidence
      )
    end

    assert_raise ExUnit.AssertionError, fn ->
      assert_valid_lane_record!(
        %{record | reviews: [%{review | sha256: String.duplicate("0", 64)} | rest]},
        evidence
      )
    end

    assert_raise KeyError, fn ->
      assert_valid_lane_record!(
        %{record | reviews: [%{review | source_path: "asn1/src/unbound.erl"} | rest]},
        evidence
      )
    end
  end

  @tag :parser_tokenizer_011116
  test "floor review records cover the selected functions with exact source-only traces" do
    record = lane_record!("floor")
    evidence = archive_only_evidence!("floor")
    assert_valid_lane_record!(record, evidence)

    assert MapSet.new(Enum.map(record.reviews, & &1.mfa)) == MapSet.new(@core_mfas)

    assert MapSet.new(Enum.map(record.caller_edges, &{&1.caller, &1.target})) ==
             MapSet.new(@core_edges)
  end

  @tag :parser_tokenizer_011116
  test "floor caller wrapper citations remain outside the direct edge inventory" do
    record = lane_record!("floor")
    evidence = archive_only_evidence!("floor")

    assert MapSet.new(Enum.map(record.caller_edges, &{&1.caller, &1.target})) ==
             MapSet.new(@core_edges)

    assert record.wrapper.caller == {:asn1ct, :set_scan_parse_pass, 1}
    assert record.wrapper.target == {:asn1ct, :set_scan_parse_pass_1, 2}
    assert record.wrapper.citations != []

    for {citation, expected} <- record.wrapper.citations do
      assert SweepEvidence.resolve!(evidence, citation).text =~ expected
    end
  end

  @tag :parser_tokenizer_011116
  test "core and floor review records provide four explicit bounded dispositions" do
    expected = %{
      {:asn1ct_parser2, :parse, 2} => {:tier, :individual_mfa},
      {:asn1ct_parser2, :format_error, 1} => {:pure_data, :specific_exclusion},
      {:asn1ct_tok, :file, 1} => {:tier, :individual_mfa},
      {:asn1ct_tok, :format_error, 1} => {:pure_data, :specific_exclusion}
    }

    for lane <- ["core", "floor"] do
      record = lane_record!(lane)

      actual =
        Map.new(record.reviews, fn review ->
          {review.mfa, {Map.fetch!(review, :disposition), Map.fetch!(review, :removal_witness)}}
        end)

      assert actual == expected,
             "#{lane} review records must carry one source-backed disposition and witness for each selected MFA"
    end
  end

  defp archive_only_evidence!(lane) do
    evidence = SweepEvidence.load_archive!(@archive, SweepEvidence.archive_sha256())
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)

    Map.merge(evidence, %{
      lane: %{name: lane},
      installed: %{"asn1" => Path.join(evidence.archive_root, "missing-asn1")}
    })
  end

  defp lane_record!(lane) do
    Enum.find(ParserTokenizerEvidence.records(), &(&1.lane == lane)) ||
      flunk("#{lane} parser/tokenizer review record is missing")
  end

  defp assert_valid_lane_record!(record, evidence) do
    assert record.method == :source_only
    assert record.lane in ["core", "floor"]
    assert record.started_at < record.completed_at
    assert record.elapsed_seconds > 0
    {:ok, record_started, 0} = DateTime.from_iso8601(record.started_at)
    {:ok, record_completed, 0} = DateTime.from_iso8601(record.completed_at)
    assert DateTime.diff(record_completed, record_started, :second) == record.elapsed_seconds
    assert MapSet.new(Enum.map(record.reviews, & &1.mfa)) == MapSet.new(@core_mfas)

    assert MapSet.new(Enum.map(record.caller_edges, &{&1.caller, &1.target})) ==
             MapSet.new(@core_edges)

    Enum.each(record.reviews, &assert_valid_review_record!(record, &1, evidence))

    for edge <- record.caller_edges do
      assert edge.citations != []

      for {citation, expected} <- edge.citations do
        source = SweepEvidence.resolve!(evidence, citation)
        assert source.origin == :archive
        assert source.text =~ expected
      end
    end
  end

  defp assert_valid_review_record!(record, review, evidence) do
    assert review.method == :source_only

    expected_range =
      case {record.lane, review.source_path} do
        {"floor", "asn1/src/asn1ct_parser2.erl"} -> 1..2305
        {"floor", "asn1/src/asn1ct_tok.erl"} -> 1..372
        {"core", path} -> Map.fetch!(@core_reviewed_ranges, path)
      end

    assert review.reviewed_ranges == [expected_range]
    assert review.citations != []
    sources = if record.lane == "core", do: @core_sources, else: @floor_sources
    assert review.sha256 == Map.fetch!(sources, review.source_path) |> elem(1)
    assert review.started_at < review.completed_at
    assert review.elapsed_seconds > 0
    {:ok, review_started, 0} = DateTime.from_iso8601(review.started_at)
    {:ok, review_completed, 0} = DateTime.from_iso8601(review.completed_at)
    assert DateTime.diff(review_completed, review_started, :second) == review.elapsed_seconds
    assert review.rationale != ""
    expected_disposition = if elem(review.mfa, 1) == :format_error, do: :pure_data, else: :tier
    assert review.disposition == expected_disposition

    expected_witness =
      if expected_disposition == :tier, do: :individual_mfa, else: :specific_exclusion

    assert review.removal_witness == expected_witness

    for {citation, expected} <- review.citations do
      source = SweepEvidence.resolve!(evidence, citation)
      assert source.origin == :archive
      assert source.sha256 == review.sha256
      assert source.text =~ expected
      assert File.stat!(source.path).size == review.bytes
    end
  end
end

defmodule Fablebook.Test.InstalledOtpReceiptTest do
  use ExUnit.Case, async: false
  alias Fablebook.Test.{BeamWalker, DebuggerPendingOwnership, InstalledOtp, SweepEvidence}

  @moduletag :inventory_support
  @marker "FABLEBOOK_OTP_INVENTORY_V2 "
  @probe_app_atoms %{"probe" => :probe, "probe_one" => :probe_one, "probe_two" => :probe_two}

  test "pending debugger ownership controls pin modules and owner assignments" do
    owners = DebuggerPendingOwnership.owners()

    assert :ok = DebuggerPendingOwnership.assert_valid!(owners)

    assert_raise ExUnit.AssertionError,
                 ~r/dbg_ieval expected=01\.1\.1\.3\.1\.2 actual=<missing>/,
                 fn ->
                   DebuggerPendingOwnership.assert_valid!(Map.delete(owners, :dbg_ieval))
                 end

    assert_raise ExUnit.AssertionError,
                 ~r/dbg_ieval expected=01\.1\.1\.3\.1\.2 actual=01\.1\.1\.3\.1\.1/,
                 fn ->
                   DebuggerPendingOwnership.assert_valid!(
                     Map.put(owners, :dbg_ieval, "01.1.1.3.1.1")
                   )
                 end
  end

  test "concurrent source evidence extraction uses isolated roots" do
    tasks = for _ <- 1..2, do: Task.async(fn -> SweepEvidence.source_roots!() end)
    evidences = Task.await_many(tasks, 30_000)
    roots = Enum.map(evidences, & &1.archive_root)
    on_exit(fn -> Enum.each(roots, &File.rm_rf!/1) end)

    assert MapSet.size(MapSet.new(roots)) == 2

    for {root, index} <- Enum.with_index(roots) do
      marker = "concurrent-probe-#{index}"
      path = Path.join(root, marker)
      File.write!(path, Integer.to_string(index))
      assert File.read!(path) == Integer.to_string(index)

      for other_root <- List.delete(roots, root) do
        refute File.exists?(Path.join(other_root, marker))
      end
    end
  end

  test "extracts a receipt from CI lines with job and timestamp prefixes" do
    lines = receipt_lines("core")
    dir = Path.join(System.tmp_dir!(), "fablebook-receipt-#{System.unique_integer([:positive])}")
    File.mkdir_p!(dir)
    on_exit(fn -> File.rm_rf!(dir) end)

    log_path = Path.join(dir, "core.log")
    receipt_path = Path.join(dir, "core.jsonl")
    prefix = "core\tUNKNOWN STEP\t2026-10-30T18:56:49.0917397Z "
    File.write!(log_path, Enum.map_join(lines, "\n", &(prefix <> &1)) <> "\n")

    assert InstalledOtp.extract_receipt!(log_path, receipt_path) == receipt_path
    assert File.read!(receipt_path) == Enum.join(lines, "\n") <> "\n"
    assert InstalledOtp.verify_receipt_lines!(lines).lane == "core"
  end

  @tag :audit_readiness
  test "Xref query parity rejects successful empty and truncated results" do
    expected = [{:probe, :run, 0}, {:probe, :stop, 1}]

    assert InstalledOtp.assert_xref_query!(fn -> {:ok, expected} end, :exports, "core", expected) ==
             expected

    assert_raise InstalledOtp.Error, ~r/xref_query_parity/, fn ->
      InstalledOtp.assert_xref_query!(fn -> {:ok, []} end, :exports, "core", expected)
    end

    assert_raise InstalledOtp.Error, ~r/xref_query_parity/, fn ->
      InstalledOtp.assert_xref_query!(
        fn -> {:ok, Enum.take(expected, 1)} end,
        :exports,
        "core",
        expected
      )
    end
  end

  test "Xref edge query parity normalizes callee arity without losing caller MFA" do
    caller = {:probe, :caller, 2}
    expected = [{caller, {:sink, :run}}]
    returned = [{caller, {:sink, :run, 0}}, {caller, {:sink, :run, 1}}]

    normalize = fn
      {from, {module, function, _arity}} -> {from, {module, function}}
      row -> row
    end

    assert InstalledOtp.assert_xref_query!(
             fn -> {:ok, returned} end,
             :edges,
             "core",
             expected,
             normalize
           ) == returned

    assert_raise InstalledOtp.Error, ~r/xref_query_parity/, fn ->
      InstalledOtp.assert_xref_query!(
        fn -> {:ok, [hd(returned), hd(returned)]} end,
        :edges,
        "core",
        expected,
        normalize
      )
    end
  end

  test "independent beam AST inventory follows local, remote, operator, and dynamic calls" do
    anno = 1

    forms = [
      {:attribute, anno, :module, :probe},
      {:function, anno, :local, 0, [{:clause, anno, [], [], [{:atom, anno, :ok}]}]},
      {:function, anno, :caller, 0,
       [
         {:clause, anno, [], [],
          [
            {:call, anno, {:atom, anno, :local}, []},
            {:call, anno, {:remote, anno, {:atom, anno, :sink}, {:atom, anno, :run}},
             [{:atom, anno, :x}]},
            {:op, anno, :+, {:integer, anno, 1}, {:integer, anno, 2}},
            {:call, anno, {:remote, anno, {:atom, anno, :erlang}, {:atom, anno, :is_list}},
             [{nil, anno}]},
            {:call, anno, {:remote, anno, {:var, anno, :module}, {:atom, anno, :run}},
             [{:atom, anno, :x}]},
            {:call, anno, {:var, anno, :function}, [{:atom, anno, :x}]}
          ]}
       ]}
    ]

    caller = {:probe, :caller, 0}

    assert BeamWalker.xref_edges(:probe, forms) ==
             Enum.sort([
               {caller, {:probe, :local, 0}},
               {caller, {:sink, :run, 1}},
               {caller, {:erlang, :+, 2}},
               {caller, {:"$M_EXPR", :run, 1}},
               {caller, {:"$M_EXPR", :"$F_EXPR", 1}}
             ])
  end

  test "receipts reject missing measurement records even when identity rows are intact" do
    lines =
      receipt_lines("core")
      |> Enum.reject(fn line ->
        case JSON.decode(String.replace_prefix(line, @marker, "")) do
          {:ok, %{"kind" => "metrics"}} -> true
          _ -> false
        end
      end)

    body = Enum.drop(lines, -1)
    {:ok, footer} = JSON.decode(String.replace_prefix(List.last(lines), @marker, ""))
    digest = :crypto.hash(:sha256, Enum.join(body, "\n") <> "\n") |> Base.encode16(case: :lower)
    footer_line = @marker <> JSON.encode!(Map.put(footer, "sha256", digest))

    assert_raise InstalledOtp.Error, ~r/receipt_metrics/, fn ->
      InstalledOtp.verify_receipt_lines!(body ++ [footer_line])
    end
  end

  @tag timeout: 180_000
  test "receipts reject wrong lanes, duplicate or missing identities, and inconsistent totals" do
    lines = receipt_lines("core")

    wrong_lane =
      rewrite_receipt(lines, fn rows ->
        Enum.map(rows, fn
          %{"kind" => "meta"} = row -> Map.put(row, "lane", "nearby")
          row -> row
        end)
      end)

    assert_raise InstalledOtp.Error, ~r/receipt_lane/, fn ->
      InstalledOtp.verify_receipt_lines!(wrong_lane)
    end

    duplicate_beam =
      rewrite_receipt(lines, fn rows ->
        beam = Enum.find(rows, &(&1["kind"] == "beam"))
        rows ++ [beam]
      end)

    assert_raise InstalledOtp.Error, ~r/receipt_beam_records/, fn ->
      InstalledOtp.verify_receipt_lines!(duplicate_beam)
    end

    missing_beam =
      rewrite_receipt(lines, fn rows -> Enum.reject(rows, &(&1["kind"] == "beam")) end)

    assert_raise InstalledOtp.Error, ~r/receipt_empty_inventory/, fn ->
      InstalledOtp.verify_receipt_lines!(missing_beam)
    end

    wrong_total =
      rewrite_receipt(lines, fn rows ->
        Enum.map(rows, fn
          %{"kind" => "metrics"} = row ->
            Map.put(row, "function_bytes", row["function_bytes"] + 1)

          row ->
            row
        end)
      end)

    assert_raise InstalledOtp.Error, ~r/receipt_metrics/, fn ->
      InstalledOtp.verify_receipt_lines!(wrong_total)
    end

    wrong_membership_link =
      rewrite_receipt(lines, fn rows ->
        Enum.map(rows, fn
          %{"kind" => "active_module"} = row -> Map.put(row, "module", "missing_probe")
          row -> row
        end)
      end)

    assert_raise InstalledOtp.Error, ~r/receipt_links/, fn ->
      InstalledOtp.verify_receipt_lines!(wrong_membership_link)
    end

    wrong_caller_chain =
      rewrite_receipt(lines, fn rows ->
        Enum.map(rows, fn
          %{"kind" => "pending_mfa"} = row -> Map.put(row, "caller_chain", ["probe.run"])
          row -> row
        end)
      end)

    assert_raise InstalledOtp.Error, ~r/receipt_membership_records/, fn ->
      InstalledOtp.verify_receipt_lines!(wrong_caller_chain)
    end

    wrong_source_link =
      rewrite_receipt(lines, fn rows ->
        rows =
          Enum.map(rows, fn
            %{"kind" => "app", "app" => "probe"} = row ->
              %{
                row
                | "source_dir_status" => "present",
                  "source_file_count" => 1,
                  "source_bytes" => 1
              }

            %{"kind" => "beam", "app" => "probe"} = row ->
              %{
                row
                | "source" => "src/probe.erl",
                  "source_status" => "present",
                  "source_bytes" => 1
              }

            %{"kind" => "source_app", "app" => "probe"} = row ->
              %{
                row
                | "source_dir_status" => "present",
                  "source_file_count" => 1,
                  "source_bytes" => 1,
                  "mapped_beams" => 1,
                  "unavailable_source_beams" => 0
              }

            %{"kind" => "metrics"} = row ->
              %{
                row
                | "source_file_count" => 1,
                  "source_bytes" => 1,
                  "mapped_beams" => 1,
                  "unavailable_source_beams" => 0
              }

            row ->
              row
          end)

        rows ++
          [%{"kind" => "source_file", "app" => "probe", "path" => "src/other.erl", "bytes" => 1}]
      end)

    assert_raise InstalledOtp.Error, ~r/receipt_links/, fn ->
      InstalledOtp.verify_receipt_lines!(wrong_source_link)
    end

    assert_raise InstalledOtp.Error, ~r/receipt_json/, fn ->
      InstalledOtp.verify_receipt_lines!([@marker <> "{"])
    end
  end

  test "source inventory maps every readable installed source file to a BEAM and counts bytes" do
    dir = temp_dir!()
    root = Path.join(dir, "lib")
    app_root = Path.join(root, "probe-1.0.0")
    ebin = Path.join(app_root, "ebin")
    src = Path.join(app_root, "src")
    File.mkdir_p!(ebin)
    File.mkdir_p!(src)
    source = Path.join(src, "probe.erl")

    source_text =
      "-module(probe).\n-export([run/0, behaviour_info/1]).\n" <>
        "behaviour_info(callbacks) -> [].\nrun() -> ok.\n"

    File.write!(source, source_text)
    File.write!(Path.join(ebin, "probe.app"), app_resource(:probe, "1.0.0", [:probe]))

    :ok =
      File.cd!(app_root, fn ->
        {:ok, :probe} =
          :compile.file(~c"src/probe.erl", [:debug_info, {:outdir, String.to_charlist(ebin)}])

        :ok
      end)

    discovered = InstalledOtp.discover!(root, lane: "core")
    assert InstalledOtp.assert_discovery_complete!(root, discovered, lane: "core") == :ok
    inspected = InstalledOtp.inspect!(discovered, lane: "core")
    exports = InstalledOtp.export_inventory!([ebin], lane: "core")

    assert {:probe, :run, 0} in exports
    refute {:probe, :module_info, 0} in exports
    refute {:probe, :module_info, 1} in exports
    assert {:probe, :behaviour_info, 1} in exports

    used_predefined_exports =
      InstalledOtp.export_inventory!([ebin],
        lane: "core",
        edges: [{{:consumer, :run, 0}, {:probe, :module_info, 0}}]
      )

    assert {:probe, :module_info, 0} in used_predefined_exports
    refute {:probe, :module_info, 1} in used_predefined_exports

    [source_app] =
      InstalledOtp.source_inventory!(discovered, inspected,
        lane: "core",
        required_modules: [:probe]
      )

    assert source_app.source_dir_status == "present"
    assert source_app.source_file_count == 1
    assert source_app.source_bytes == byte_size(source_text)
    assert source_app.mapped_beams == 1

    assert source_app.beams == [
             %{
               module: "probe",
               source: "src/probe.erl",
               status: "present",
               bytes: byte_size(source_text)
             }
           ]
  end

  test "source inventory and receipts include contained generated sources outside src" do
    root = temp_dir!() |> Path.join("lib")
    %{ebin: ebin} = create_probe_app!(root, "probe", "1.0.0", :probe, true)
    generated_source = "-module(probe).\n"
    File.write!(Path.join(ebin, "generated_probe.erl"), generated_source)

    discovered = InstalledOtp.discover!(root, lane: "core")
    inspected = InstalledOtp.inspect!(discovered, lane: "core")
    inspected = [%{hd(inspected) | source: "src/../ebin/generated_probe.erl"}]

    [source_app] = InstalledOtp.source_inventory!(discovered, inspected, lane: "core")

    assert source_app.source_dir_status == "missing"
    assert source_app.source_file_count == 1
    assert source_app.source_bytes == byte_size(generated_source)
    assert source_app.mapped_beams == 1

    assert source_app.beams == [
             %{
               module: "probe",
               source: "ebin/generated_probe.erl",
               status: "present",
               bytes: byte_size(generated_source)
             }
           ]

    receipt_lines =
      InstalledOtp.receipt_lines(%{
        lane: %{name: "core", elixir: "1.20.4", otp: "29.1.2"},
        lock_sha256: SweepEvidence.lock_digests!()["core"],
        discovered: discovered,
        inspected: inspected,
        ingested: [%{app: "probe", module: "probe", module_atom: :probe}],
        sources: [source_app]
      })

    receipt = InstalledOtp.verify_receipt_lines!(receipt_lines)
    beam = Enum.find(receipt.beams, &(&1["module"] == "probe"))

    assert beam["source"] == "ebin/generated_probe.erl"
    assert beam["source_status"] == "present"

    assert Enum.any?(receipt_lines, fn line ->
             {:ok, row} = JSON.decode(String.replace_prefix(line, @marker, ""))
             row["kind"] == "source_file" and row["path"] == "ebin/generated_probe.erl"
           end)
  end

  @tag :audit_readiness
  test "source inventory fails on unreadable files and required active source gaps" do
    root = temp_dir!() |> Path.join("lib")
    app_root = Path.join(root, "probe-1.0.0")
    ebin = Path.join(app_root, "ebin")
    File.mkdir_p!(ebin)
    File.write!(Path.join(ebin, "probe.app"), app_resource(:probe, "1.0.0", [:probe]))
    write_probe_beam!(ebin, :probe, debug_info: true)
    discovered = InstalledOtp.discover!(root, lane: "core")
    inspected = InstalledOtp.inspect!(discovered, lane: "core")

    assert_raise InstalledOtp.Error, ~r/required_source_missing/, fn ->
      InstalledOtp.source_inventory!(discovered, inspected,
        lane: "core",
        required_modules: [:probe]
      )
    end

    source_root = Path.join(app_root, "src")
    File.mkdir_p!(source_root)
    File.write!(Path.join(source_root, "probe.erl"), "source")
    inspected = [%{hd(inspected) | source: "src/probe.erl"}]

    assert_raise InstalledOtp.Error, ~r/source_file_unreadable/, fn ->
      InstalledOtp.source_inventory!(discovered, inspected,
        lane: "core",
        required_modules: [:probe],
        source_reader: fn _path -> {:error, :eacces} end
      )
    end

    escaped = [%{hd(inspected) | source: "../../outside.erl"}]

    assert_raise InstalledOtp.Error, ~r/source_escape/, fn ->
      InstalledOtp.source_inventory!(discovered, escaped, lane: "core")
    end

    outside = Path.join(Path.dirname(app_root), "outside.erl")
    File.write!(outside, "outside")
    source_path = Path.join(source_root, "probe.erl")
    File.rm!(source_path)
    File.ln_s!(outside, source_path)

    assert_raise InstalledOtp.Error, ~r/source_escape/, fn ->
      InstalledOtp.source_inventory!(discovered, inspected, lane: "core")
    end
  end

  @tag :audit_readiness
  test "parity rejects omission of a discovered app or BEAM during inspection and Xref intake" do
    root = temp_dir!() |> Path.join("lib")
    app_one = create_probe_app!(root, "probe_one", "1.0.0", :probe_one, true)
    app_two = create_probe_app!(root, "probe_two", "1.0.0", :probe_two, true)
    discovered = InstalledOtp.discover!(root, lane: "core")
    inspected = InstalledOtp.inspect!(discovered, lane: "core")

    assert_raise InstalledOtp.Error, ~r/discovery_parity/, fn ->
      InstalledOtp.assert_discovery_complete!(
        root,
        Enum.reject(discovered, &(&1.app == app_two.app)),
        lane: "core"
      )
    end

    app_one_discovered = Enum.find(discovered, &(&1.app == app_one.app))

    omitted_app_beams = [
      %{app_one_discovered | beams: []} | Enum.reject(discovered, &(&1.app == app_one.app))
    ]

    assert_raise InstalledOtp.Error, ~r/discovery_parity/, fn ->
      InstalledOtp.assert_discovery_complete!(root, omitted_app_beams, lane: "core")
    end

    incomplete_inspection = Enum.reject(inspected, &(&1.app == app_two.app))
    complete_ingestion = Enum.map(inspected, &%{app: &1.app, module: &1.module})

    assert_raise InstalledOtp.Error, ~r/identity_parity/, fn ->
      InstalledOtp.assert_parity!(discovered, incomplete_inspection, complete_ingestion, "core")
    end

    app_one_inspected = Enum.filter(inspected, &(&1.app == app_one.app))
    incomplete_ingestion = Enum.map(app_one_inspected, &%{app: &1.app, module: &1.module})

    assert_raise InstalledOtp.Error, ~r/identity_parity/, fn ->
      InstalledOtp.assert_parity!(discovered, inspected, incomplete_ingestion, "core")
    end

    discovered_one = Enum.find(discovered, &(&1.app == app_one.app))
    [first_beam | _] = discovered_one.beams

    omitted_beam_inspection =
      Enum.reject(inspected, &(&1.app == app_one.app and &1.module == first_beam.module))

    assert_raise InstalledOtp.Error, ~r/identity_parity/, fn ->
      InstalledOtp.assert_parity!(discovered, omitted_beam_inspection, complete_ingestion, "core")
    end
  end

  @tag :audit_readiness
  test "discovery and ingestion reject duplicate, unreadable, corrupt, missing-debug, and incomplete identities" do
    root = temp_dir!() |> Path.join("lib")
    create_probe_app!(root, "probe_one", "1.0.0", :same_probe, true)
    create_probe_app!(root, "probe_two", "1.0.0", :same_probe, true)

    assert_raise InstalledOtp.Error, ~r/duplicate_module/, fn ->
      InstalledOtp.discover!(root, lane: "core")
    end

    clean_root = temp_dir!() |> Path.join("lib")
    app = create_probe_app!(clean_root, "probe", "1.0.0", :probe, true)
    [discovered] = InstalledOtp.discover!(clean_root, lane: "core")
    beam = hd(discovered.beams)

    assert_raise InstalledOtp.Error, ~r/beam_identity/, fn ->
      InstalledOtp.discover!(clean_root,
        lane: "core",
        beam_chunks: fn _path, _chunks -> {:error, :beam_lib, :eacces} end
      )
    end

    File.write!(beam.path, "not a beam")

    assert_raise InstalledOtp.Error, ~r/beam_identity/, fn ->
      InstalledOtp.discover!(clean_root, lane: "core")
    end

    write_probe_beam!(app.ebin, :probe, debug_info: false)
    discovered = InstalledOtp.discover!(clean_root, lane: "core")

    assert_raise InstalledOtp.Error, ~r/inspection_failed/, fn ->
      InstalledOtp.inspect!(discovered, lane: "core")
    end

    write_probe_beam!(app.ebin, :probe, debug_info: true)
    discovered = InstalledOtp.discover!(clean_root, lane: "core")
    inspected = InstalledOtp.inspect!(discovered, lane: "core")
    app = hd(discovered)

    assert_raise InstalledOtp.Error, ~r/xref_ingest/, fn ->
      InstalledOtp.add_directory!(:ignored, app,
        lane: "core",
        add_directory: fn _xref, _path -> {:error, :injected_failure} end
      )
    end

    incomplete =
      InstalledOtp.add_directory!(:ignored, app,
        lane: "core",
        add_directory: fn _xref, _path -> {:ok, []} end
      )

    assert_raise InstalledOtp.Error, ~r/identity_parity/, fn ->
      InstalledOtp.assert_parity!(discovered, inspected, incomplete, "core")
    end
  end

  defp receipt_lines(lane) do
    {elixir, otp} =
      case lane do
        "core" -> {"1.20.4", "29.1.2"}
        "floor" -> {"1.18.5", "27.3.4.9"}
      end

    rows = [
      %{
        "kind" => "meta",
        "schema" => "fablebook.otp-inventory.v2",
        "lane" => lane,
        "elixir" => elixir,
        "otp" => otp,
        "lock_sha256" => SweepEvidence.lock_digests!()[lane]
      },
      %{
        "kind" => "app",
        "app" => "probe",
        "version" => "1.0.0",
        "path" => "probe-1.0.0",
        "source_dir_status" => "missing",
        "source_file_count" => 0,
        "source_bytes" => 0
      },
      %{
        "kind" => "beam",
        "app" => "probe",
        "version" => "1.0.0",
        "module" => "probe",
        "path" => "probe-1.0.0/ebin/probe.beam",
        "inspection" => "ok",
        "xref" => "ok",
        "function_count" => 1,
        "function_bytes" => 1,
        "beam_bytes" => 1,
        "source" => nil,
        "source_status" => "unavailable",
        "source_bytes" => nil
      },
      %{
        "kind" => "app",
        "app" => "pending_probe",
        "version" => "1.0.0",
        "path" => "pending_probe-1.0.0",
        "source_dir_status" => "missing",
        "source_file_count" => 0,
        "source_bytes" => 0
      },
      %{
        "kind" => "beam",
        "app" => "pending_probe",
        "version" => "1.0.0",
        "module" => "pending_probe",
        "path" => "pending_probe-1.0.0/ebin/pending_probe.beam",
        "inspection" => "ok",
        "xref" => "ok",
        "function_count" => 1,
        "function_bytes" => 1,
        "beam_bytes" => 1,
        "source" => "src/pending_probe.erl",
        "source_status" => "missing",
        "source_bytes" => nil
      },
      %{
        "kind" => "source_app",
        "app" => "probe",
        "version" => "1.0.0",
        "source_dir_status" => "missing",
        "source_file_count" => 0,
        "source_bytes" => 0,
        "mapped_beams" => 0,
        "missing_source_beams" => 0,
        "unavailable_source_beams" => 1
      },
      %{
        "kind" => "source_app",
        "app" => "pending_probe",
        "version" => "1.0.0",
        "source_dir_status" => "missing",
        "source_file_count" => 0,
        "source_bytes" => 0,
        "mapped_beams" => 0,
        "missing_source_beams" => 1,
        "unavailable_source_beams" => 0
      },
      %{"kind" => "active_app", "app" => "probe"},
      %{"kind" => "active_module", "app" => "probe", "module" => "probe"},
      %{
        "kind" => "active_export",
        "app" => "probe",
        "module" => "probe",
        "function" => "run",
        "arity" => 0
      },
      %{
        "kind" => "active_edge",
        "app" => "probe",
        "module" => "probe",
        "function" => "run",
        "arity" => 0,
        "callee_app" => "pending_probe",
        "callee_module" => "pending_probe",
        "callee_function" => "run"
      },
      %{
        "kind" => "export",
        "app" => "probe",
        "module" => "probe",
        "function" => "run",
        "arity" => 0
      },
      %{
        "kind" => "reached",
        "app" => "probe",
        "module" => "probe",
        "function" => "run",
        "arity" => 0
      },
      %{
        "kind" => "boundary",
        "app" => "probe",
        "module" => "probe",
        "function" => "run",
        "arity" => 0,
        "explicit_boundary_exclusion" => true
      },
      %{"kind" => "pending_app", "app" => "pending_probe", "owner" => "01.1.1.3"},
      %{
        "kind" => "pending_module",
        "app" => "pending_probe",
        "module" => "pending_probe",
        "function_count" => 1,
        "function_bytes" => 1,
        "source_status" => "missing",
        "source" => "src/pending_probe.erl",
        "source_bytes" => nil,
        "owner" => "01.1.1.3"
      },
      %{
        "kind" => "pending_mfa",
        "app" => "pending_probe",
        "module" => "pending_probe",
        "function" => "run",
        "arity" => 0,
        "caller_chain" => ["probe.run/0"],
        "owner" => "01.1.1.3"
      },
      %{
        "kind" => "metrics",
        "app_count" => 2,
        "beam_count" => 2,
        "function_count" => 2,
        "function_bytes" => 2,
        "beam_bytes" => 2,
        "source_file_count" => 0,
        "source_bytes" => 0,
        "mapped_beams" => 0,
        "missing_source_beams" => 1,
        "unavailable_source_beams" => 1,
        "exported_matches" => 1,
        "reached_matches" => 1,
        "boundary_matches" => 1,
        "active_app_count" => 1,
        "active_module_count" => 1,
        "active_export_count" => 1,
        "active_edge_count" => 1,
        "pending_app_count" => 1,
        "pending_module_count" => 1,
        "pending_mfa_count" => 1,
        "discovery_ms" => 0,
        "inspection_ms" => 0,
        "source_scan_ms" => 0,
        "xref_ms" => 0,
        "graph_ms" => 0,
        "pending_owner" => "01.1.1.3"
      }
    ]

    body = Enum.map(rows, &(@marker <> JSON.encode!(&1)))
    digest = :crypto.hash(:sha256, Enum.join(body, "\n") <> "\n") |> Base.encode16(case: :lower)

    footer =
      @marker <>
        JSON.encode!(%{
          "kind" => "footer",
          "apps" => 2,
          "beams" => 2,
          "source_files" => 0,
          "active_records" => 4,
          "export_records" => 1,
          "reached_records" => 1,
          "boundary_records" => 1,
          "pending_records" => 3,
          "sha256" => digest
        })

    body ++ [footer]
  end

  defp rewrite_receipt(lines, transform) do
    body =
      lines
      |> Enum.drop(-1)
      |> Enum.map(fn line ->
        {:ok, row} = JSON.decode(String.replace_prefix(line, @marker, ""))
        row
      end)
      |> transform.()

    encoded = Enum.map(body, &(@marker <> JSON.encode!(&1)))
    counts = Enum.frequencies_by(body, & &1["kind"])

    footer = %{
      "kind" => "footer",
      "apps" => counts["app"] || 0,
      "beams" => counts["beam"] || 0,
      "source_files" => counts["source_file"] || 0,
      "active_records" =>
        Enum.sum(
          Enum.map(~w(active_app active_module active_export active_edge), &(counts[&1] || 0))
        ),
      "export_records" => counts["export"] || 0,
      "reached_records" => counts["reached"] || 0,
      "boundary_records" => counts["boundary"] || 0,
      "pending_records" =>
        Enum.sum(Enum.map(~w(pending_app pending_module pending_mfa), &(counts[&1] || 0))),
      "sha256" =>
        :crypto.hash(:sha256, Enum.join(encoded, "\n") <> "\n") |> Base.encode16(case: :lower)
    }

    encoded ++ [@marker <> JSON.encode!(footer)]
  end

  defp temp_dir! do
    dir =
      Path.join(System.tmp_dir!(), "fablebook-inventory-#{System.unique_integer([:positive])}")

    File.mkdir_p!(dir)
    on_exit(fn -> File.rm_rf!(dir) end)
    dir
  end

  defp create_probe_app!(root, app, version, module, debug_info?) do
    app_root = Path.join(root, "#{app}-#{version}")
    ebin = Path.join(app_root, "ebin")
    File.mkdir_p!(ebin)

    File.write!(
      Path.join(ebin, "#{app}.app"),
      app_resource(Map.fetch!(@probe_app_atoms, app), version, [module])
    )

    write_probe_beam!(ebin, module, debug_info: debug_info?)
    %{app: app, root: app_root, ebin: ebin}
  end

  defp write_probe_beam!(ebin, module, opts) do
    forms = [
      {:attribute, 1, :module, module},
      {:attribute, 1, :export, [probe: 0]},
      {:function, 1, :probe, 0, [{:clause, 1, [], [], [{:atom, 1, :ok}]}]}
    ]

    compile_opts = if Keyword.get(opts, :debug_info), do: [:debug_info], else: []
    {:ok, ^module, beam} = :compile.forms(forms, compile_opts)
    File.write!(Path.join(ebin, "#{Atom.to_string(module)}.beam"), beam)
  end

  defp app_resource(app, version, modules) do
    resource = {:application, app, [{:vsn, String.to_charlist(version)}, {:modules, modules}]}
    :io_lib.format("~tp.~n", [resource])
  end
end
