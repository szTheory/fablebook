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

defmodule Fablebook.Contract.TierSweepTest do
  use Fablebook.Test.TierSweepCase, async: false

  alias Fablebook.Credo.BannedCalls
  alias Fablebook.Test.DebuggerPendingOwnership
  alias Fablebook.Test.DebuggerSettings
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
  @debugger_active_modules TierSweepSupport.attribute(:debugger_active_modules)
  @debugger_audit TierSweepSupport.attribute(:debugger_audit)
  @debugger_baseline_active_modules TierSweepSupport.attribute(:debugger_baseline_active_modules)
  @debugger_expected_family_mfas TierSweepSupport.attribute(:debugger_expected_family_mfas)
  @debugger_explicit_roots TierSweepSupport.attribute(:debugger_explicit_roots)
  @debugger_remainder_guard_mfas TierSweepSupport.attribute(:debugger_remainder_guard_mfas)
  @debugger_selected_file_mfa TierSweepSupport.attribute(:debugger_selected_file_mfa)
  @elixir_apps TierSweepSupport.attribute(:elixir_apps)
  @escript_debug_exclusion TierSweepSupport.attribute(:escript_debug_exclusion)
  @escript_debug_mfa TierSweepSupport.attribute(:escript_debug_mfa)
  @escript_debug_source_assertions_by_lane TierSweepSupport.attribute(
                                             :escript_debug_source_assertions_by_lane
                                           )
  @exclusions TierSweepSupport.attribute(:exclusions)
  @floor_roots TierSweepSupport.attribute(:floor_roots)
  @leex_expected_mfas TierSweepSupport.attribute(:leex_expected_mfas)
  @leex_source_assertions_by_lane TierSweepSupport.attribute(:leex_source_assertions_by_lane)
  @logger_family_specs TierSweepSupport.attribute(:logger_family_specs)
  @saved_settings_expected_exclusion_matches TierSweepSupport.attribute(
                                               :saved_settings_expected_exclusion_matches
                                             )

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

  test "saved-settings monitor source retains a private replay initializer and pending ownership" do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)

    {export_line, init_line, read_line, decode_line} =
      if evidence.lane.name == "core",
        do: {33, 115, 676, 678},
        else: {29, 111, 672, 674}

    resolve = fn line ->
      SweepEvidence.resolve!(evidence, "debugger/src/dbg_wx_mon.erl:#{line}")
    end

    assert resolve.(export_line).text == "-export([start/2, stop/0])."
    assert resolve.(init_line).text == "init(CallingPid, Mode, SFile) ->"
    assert resolve.(read_line).text =~ "file:read_file(SFile)"
    assert resolve.(decode_line).text =~ "binary_to_term(Binary)"
    assert {:dbg_wx_mon, :start, 2} in BannedCalls.banned_mfas()
    refute {:dbg_wx_mon, :init, 3} in BannedCalls.banned_mfas()
    assert :dbg_wx_mon in DebuggerPendingOwnership.baseline_modules()
    assert DebuggerPendingOwnership.owners()[:dbg_wx_mon] == "01.1.1.3.1.2"
  end

  @tag :tmp_dir
  @tag :saved_settings_source
  test "installed successor rows resolve and source corruption controls reject", %{
    tmp_dir: tmp_dir
  } do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)

    assert SweepEvidence.archive_sha256() ==
             "7d4bd66fe72224cf49f849148b5e737443588ca66c12873938bfa30fa3d0ea58"

    lane = evidence.lane.name

    expected_paths =
      for module <- ~w(dbg_icmd dbg_iserver dbg_wx_settings debugger),
          do: "#{lane}/debugger/src/#{module}.erl"

    rows = Enum.filter(evidence.manifest["files"], &(&1["path"] in expected_paths))
    assert Enum.map(rows, & &1["path"]) |> Enum.sort() == Enum.sort(expected_paths)

    archive_evidence = %{
      evidence
      | installed:
          Map.put(
            evidence.installed,
            "debugger",
            Path.join(evidence.archive_root, "missing-debugger")
          )
    }

    for row <- rows do
      citation = row["source_path"] <> ":1"
      assert SweepEvidence.resolve!(archive_evidence, citation).sha256 == row["sha256"]
    end

    settings_row = Enum.find(rows, &(&1["source_path"] == "debugger/src/dbg_wx_settings.erl"))
    settings_citation = settings_row["source_path"] <> ":1"

    assert_raise SweepEvidence.Error, ~r/source_line/, fn ->
      SweepEvidence.resolve!(archive_evidence, settings_row["source_path"] <> ":999999")
    end

    outside_source = Path.join(tmp_dir, "outside-settings.erl")
    File.write!(outside_source, "outside source")
    installed_root = Path.join(tmp_dir, "untrusted-debugger")
    symlink_path = Path.join(installed_root, "src/dbg_wx_settings.erl")
    File.mkdir_p!(Path.dirname(symlink_path))
    assert :ok = File.ln_s(outside_source, symlink_path)

    escaped_evidence = %{
      evidence
      | installed: Map.put(evidence.installed, "debugger", installed_root)
    }

    assert_raise SweepEvidence.Error, ~r/source_escape/, fn ->
      SweepEvidence.resolve!(escaped_evidence, settings_citation)
    end

    archive_source = Path.join(evidence.archive_root, settings_row["path"])
    File.write!(archive_source, "corrupt source bytes")

    assert_raise SweepEvidence.Error, ~r/source_digest/, fn ->
      SweepEvidence.resolve!(archive_evidence, settings_citation)
    end
  end

  @tag :saved_settings_audit
  test "saved-settings dialog and replay have exact lane source and branch coverage", ctx do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)

    assert Code.ensure_loaded?(DebuggerSettings),
           "the settings audit must provide source-backed records for the complete dialog and replay path"

    record = DebuggerSettings.records(evidence.lane.name)
    changed_universe = saved_settings_changed_family_universe(ctx.graph, record)
    exclusion_matches = DebuggerSettings.exclusion_matches(changed_universe, @exclusions)

    assert exclusion_matches == @saved_settings_expected_exclusion_matches,
           "changed saved-settings exclusions differ from the measured exact set: #{inspect(exclusion_matches)}"

    record = %{record | exclusion_matches: exclusion_matches}

    DebuggerSettings.assert_audit!(
      record,
      ctx.graph,
      BannedCalls.banned_mfas(),
      evidence,
      @exclusions
    )

    assert :ok ==
             DebuggerSettings.assert_exclusion_witnesses!(
               exclusion_matches,
               ctx.graph,
               BannedCalls.banned_mfas(),
               BannedCalls.banned_names(),
               @exclusions
             )

    monitor_front = {:dbg_wx_mon, :start, 2}

    monitor_front_citation =
      record.roots
      |> Enum.find(&(&1.mfa == monitor_front))
      |> Map.fetch!(:citations)
      |> hd()

    source_disposition = ["#{monitor_front_citation.path}:#{monitor_front_citation.line}"]

    exact_overlap =
      {{:mfa, monitor_front}, :redundant_tier_overlap, source_disposition}

    overlap_matches =
      DebuggerSettings.exclusion_matches(changed_universe, @exclusions ++ [exact_overlap])

    [overlap_match] = overlap_matches
    assert overlap_match.matched_mfas == [monitor_front]

    assert_raise ExUnit.AssertionError, ~r/no individual active removal witness/, fn ->
      DebuggerSettings.assert_exclusion_witnesses!(
        overlap_matches,
        ctx.graph,
        BannedCalls.banned_mfas(),
        BannedCalls.banned_names(),
        @exclusions ++ [exact_overlap]
      )
    end

    assert_raise ExUnit.AssertionError, ~r/incomplete matches/, fn ->
      DebuggerSettings.assert_exclusion_witnesses!(
        [%{overlap_match | matched_mfas: []}],
        ctx.graph,
        BannedCalls.banned_mfas(),
        BannedCalls.banned_names(),
        @exclusions ++ [exact_overlap]
      )
    end

    blanket_overlap = {{:dbg_wx_mon, :_}, :blanket_overlap, source_disposition}

    blanket_matches =
      DebuggerSettings.exclusion_matches(changed_universe, [blanket_overlap])

    assert_raise ExUnit.AssertionError, ~r/blanket or non-exact/, fn ->
      DebuggerSettings.assert_exclusion_witnesses!(
        blanket_matches,
        ctx.graph,
        BannedCalls.banned_mfas(),
        BannedCalls.banned_names(),
        [blanket_overlap]
      )
    end

    assert MapSet.new(DebuggerSettings.branch_ids()) ==
             MapSet.new(Map.keys(record.branch_citations))

    assert_invalid_audit = Function.capture(DebuggerSettings, :assert_audit!, 5)

    assert_raise ExUnit.AssertionError, ~r/required audit fields/, fn ->
      assert_invalid_audit.(
        Map.new(),
        ctx.graph,
        BannedCalls.banned_mfas(),
        evidence,
        @exclusions
      )
    end

    branchless = %{record | branch_citations: %{}, source_branches: []}

    assert_raise ExUnit.AssertionError, ~r/complete settings and replay branch map/, fn ->
      DebuggerSettings.assert_audit!(
        branchless,
        ctx.graph,
        BannedCalls.banned_mfas(),
        evidence,
        @exclusions
      )
    end

    for omitted_branch <- [
          :default_path,
          :settings_read_error,
          :conditional_callback_clause
        ] do
      incomplete_branches = %{
        record
        | branch_citations: Map.delete(record.branch_citations, omitted_branch),
          source_branches: Enum.reject(record.source_branches, &(&1.id == omitted_branch))
      }

      assert_raise ExUnit.AssertionError, ~r/complete settings and replay branch map/, fn ->
        DebuggerSettings.assert_audit!(
          incomplete_branches,
          ctx.graph,
          BannedCalls.banned_mfas(),
          evidence,
          @exclusions
        )
      end
    end

    incomplete_functions = %{
      record
      | function_sources: tl(record.function_sources),
        function_audit: tl(record.function_audit)
    }

    omitted_function_error =
      assert_raise ExUnit.AssertionError, ~r/missing_source=/, fn ->
        DebuggerSettings.assert_audit!(
          incomplete_functions,
          ctx.graph,
          BannedCalls.banned_mfas(),
          evidence,
          @exclusions
        )
      end

    assert omitted_function_error.message =~ "lane #{evidence.lane.name}"
    assert omitted_function_error.message =~ "dbg_wx_settings:default_settings_dir/1"
    assert omitted_function_error.message =~ "owner=01.1.1.3.1.1"
    assert omitted_function_error.message =~ "caller-chain="
    assert omitted_function_error.message =~ "remedy="

    wrong_lane = if evidence.lane.name == "core", do: "floor", else: "core"
    wrong_lane_evidence = %{evidence | lane: Map.put(evidence.lane, :name, wrong_lane)}

    assert_raise ExUnit.AssertionError, ~r/graph lane/, fn ->
      DebuggerSettings.assert_audit!(
        record,
        ctx.graph,
        BannedCalls.banned_mfas(),
        wrong_lane_evidence,
        @exclusions
      )
    end

    first_source = hd(record.function_sources)
    [first_citation | rest_citations] = first_source.citation

    wrong_source_record = %{
      record
      | function_sources: [
          %{
            first_source
            | citation: [
                %{first_citation | expected_text: "not the source line"} | rest_citations
              ]
          }
          | tl(record.function_sources)
        ]
    }

    assert_raise ExUnit.AssertionError, ~r/restore matching branch text/, fn ->
      DebuggerSettings.assert_audit!(
        wrong_source_record,
        ctx.graph,
        BannedCalls.banned_mfas(),
        evidence,
        @exclusions
      )
    end

    wrong_hash_record = %{
      record
      | function_sources: [
          %{
            first_source
            | citation: [%{first_citation | sha256: String.duplicate("0", 64)} | rest_citations]
          }
          | tl(record.function_sources)
        ]
    }

    assert_raise ExUnit.AssertionError, ~r/restore exact lane SHA/, fn ->
      DebuggerSettings.assert_audit!(
        wrong_hash_record,
        ctx.graph,
        BannedCalls.banned_mfas(),
        evidence,
        @exclusions
      )
    end

    wrong_line_record = %{
      record
      | function_sources: [
          %{first_source | citation: [%{first_citation | line: 999_999} | rest_citations]}
          | tl(record.function_sources)
        ]
    }

    assert_raise SweepEvidence.Error, ~r/source_line/, fn ->
      DebuggerSettings.assert_audit!(
        wrong_line_record,
        ctx.graph,
        BannedCalls.banned_mfas(),
        evidence,
        @exclusions
      )
    end
  end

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

  @tag :saved_settings_audit
  test "deferred callback routes have distinct source branch identities" do
    assert Code.ensure_loaded?(DebuggerSettings)
    branch_ids = DebuggerSettings.branch_ids() |> MapSet.new()

    required =
      MapSet.new([
        :auto_attach_init_event,
        :auto_attach_break_event,
        :auto_attach_exit_event,
        :auto_attach_event_match_spawn,
        :auto_attach_event_nonmatch_ignore,
        :auto_attach_already_attached_ignore,
        :conditional_callback_clause,
        :condition_user_eval_suppressed,
        :condition_null_true,
        :condition_tuple_callback,
        :condition_callback_exception_false,
        :condition_action_disable,
        :condition_action_delete
      ])

    assert MapSet.subset?(required, branch_ids),
           "deferred callback source disposition is missing #{inspect(MapSet.to_list(MapSet.difference(required, branch_ids)))}"
  end

  @tag :debugger_remainder_ownership
  @tag :saved_settings_ownership
  @tag timeout: 180_000
  test "saved-settings ownership resolves selected and remainder identities from the live lane",
       ctx do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)

    record = DebuggerSettings.records(ctx.graph.lane.name)
    ownership = DebuggerSettings.assert_ownership!(ctx.graph, evidence, record)
    control_names = DebuggerSettings.ownership_controls!(ctx.graph, evidence, record)

    expected_controls = [
      "missing-selected-module-original:rejected",
      "missing-selected-module-observed:rejected",
      "missing-remainder-module-original:rejected",
      "missing-remainder-module-observed:rejected",
      "missing-selected-root-original:rejected",
      "missing-selected-root-observed:rejected",
      "missing-remainder-root-original:rejected",
      "missing-remainder-root-observed:rejected",
      "duplicate-canonical-root:rejected",
      "wrong-selected-owner:rejected",
      "wrong-remainder-owner:rejected",
      "wrong-observed-remainder-owner:rejected",
      "wrong-remainder-root-owner:rejected",
      "changed-canonical-chain:rejected",
      "changed-observed-canonical-chain:rejected",
      "changed-current-reference:rejected",
      "missing-overlap-occurrence:rejected",
      "missing-source-branch:rejected",
      "forged-source-branch-completion:rejected",
      "missing-observed-root-delta:rejected",
      "empty-settings-audit:rejected",
      "changed-settings-source-digest:rejected",
      "escaping-settings-citation:rejected",
      "graph-new-settings-export:rejected",
      "graph-new-debugger-root:rejected",
      "graph-omitted-debugger-beam:rejected",
      "graph-omitted-debugger-export:rejected",
      "graph-omitted-active-baseline:rejected"
    ]

    assert Enum.sort(control_names) == Enum.sort(expected_controls)

    if audit_path = System.get_env("FABLEBOOK_SETTINGS_AUDIT_OUT") do
      File.write!(
        audit_path,
        JSON.encode!(%{
          "lane" => ctx.graph.lane.name,
          "receipt_sha256" => ownership.receipt_sha256,
          "pending_observed_delta_count" => ownership.pending_observed_delta_count,
          "observations" => ownership.observations
        }) <> "\n"
      )
    end

    owners = DebuggerPendingOwnership.owners()

    assert MapSet.new(Map.values(owners)) == MapSet.new(["01.1.1.3.1.2"]),
           "pending debugger modules must resolve to current remainder owner 01.1.1.3.1.2"

    assert :ok = DebuggerPendingOwnership.assert_valid!(owners)
    assert ownership.status == :verified
    assert ownership.selected_module == :dbg_wx_settings
    assert length(ownership.selected_roots) == 3
    assert ownership.remainder_module_count == 20
    assert ownership.remainder_root_count == if(ctx.graph.lane.name == "core", do: 233, else: 224)

    module_app = Map.new(ctx.graph.ingested, &{&1.module_atom, &1.app})

    active_debugger_modules =
      ctx.graph.active_modules
      |> Enum.filter(&(Map.get(module_app, &1) == "debugger"))
      |> MapSet.new()

    assert active_debugger_modules ==
             MapSet.new(@debugger_baseline_active_modules ++ [:dbg_wx_settings]),
           "the audited settings module must be the sole addition to the earlier three-module debugger seed"

    pending_debugger_modules =
      ctx.graph.pending_modules
      |> Enum.filter(&(&1.app == "debugger"))
      |> MapSet.new(& &1.module_atom)

    assert MapSet.subset?(
             MapSet.new([:dbg_wx_mon, :dbg_iserver, :dbg_icmd, :debugger]),
             pending_debugger_modules
           ),
           "broad monitor, server, command, and debugger modules remain pending with 01.1.1.3.1.2"

    selected_root_observations =
      Enum.filter(ownership.observations, fn row ->
        identity = row["identity"]

        identity["module"] == "dbg_wx_mon" and
          identity["function"] in ["start", "load_settings", "load_settings2"]
      end)

    assert length(selected_root_observations) == 6
    assert ownership.pending_observed_delta_count > 0

    new_root_observations =
      Enum.filter(ownership.observations, fn row ->
        row["identity"]["kind"] == "root" and is_nil(row["origin_record_sha256"])
      end)

    assert new_root_observations != []

    assert Enum.all?(
             new_root_observations,
             &(&1["owner"] == "01.1.1.3.1.2" and &1["completion"] == "pending")
           )

    assert Enum.count(
             ownership.observations,
             &(&1["completion"] == "selected_settings_functions_exports_and_source_verified")
           ) == 2
  end

  @tag :saved_settings_receipt
  @tag timeout: 180_000
  test "saved-settings receipt acceptance binds the live graph to current source and ownership",
       ctx do
    evidence = SweepEvidence.source_roots!()
    on_exit(fn -> File.rm_rf!(evidence.archive_root) end)

    records = DebuggerSettings.records(ctx.graph.lane.name)
    receipt_lines = ctx.graph.receipt_lines

    assert function_exported?(DebuggerSettings, :assert_receipt!, 4),
           "expected a public validator for the current lane's installed receipt"

    ownership =
      DebuggerSettings.assert_receipt!(ctx.graph, evidence, records, receipt_lines)

    assert ownership.status == :verified
    assert ownership.lane == ctx.graph.lane.name

    assert ownership.receipt_sha256 ==
             InstalledOtp.verify_receipt_lines!(receipt_lines).sha256

    assert ownership.selected_module == :dbg_wx_settings
    assert ownership.remainder_module_count == 20

    assert_raise InstalledOtp.Error, fn ->
      DebuggerSettings.assert_receipt!(ctx.graph, evidence, records, [])
    end

    other_lane = if ctx.graph.lane.name == "core", do: "floor", else: "core"

    wrong_lane =
      rewrite_settings_meta_receipt(receipt_lines, &Map.put(&1, "lane", other_lane))

    assert_raise InstalledOtp.Error, fn ->
      DebuggerSettings.assert_receipt!(ctx.graph, evidence, records, wrong_lane)
    end

    wrong_lock =
      rewrite_settings_receipt(receipt_lines, fn [meta | rest] ->
        [Map.put(meta, "lock_sha256", String.duplicate("0", 64)) | rest]
      end)

    assert_raise InstalledOtp.Error, fn ->
      DebuggerSettings.assert_receipt!(ctx.graph, evidence, records, wrong_lock)
    end

    wrong_source_records = Map.put(records, :source_sha256, String.duplicate("0", 64))

    assert_raise ExUnit.AssertionError, fn ->
      DebuggerSettings.assert_receipt!(
        ctx.graph,
        evidence,
        wrong_source_records,
        receipt_lines
      )
    end
  end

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
