defmodule Fablebook.Test.ExternalTransformEvidence do
  @moduledoc false

  @core_started_at "2026-11-10T04:54:12Z"
  @core_completed_at "2026-11-10T04:59:24Z"
  @core_identities %{
    "asn1/src/asn1ct_eval_ext.erl" =>
      {2092, "c2fddfd1f6091b225ae4f6eadda70b789927e9476a916ec960e6a64a2e6504ae"},
    "asn1/src/asn1ct_constructed_ber_bin_v2.erl" =>
      {49_717, "ecb21fb22cf3c5607fff6d49aba5b81a7aed3cc33114fb19c11fea5440699e54"},
    "asn1/src/asn1ct_constructed_per.erl" =>
      {68_996, "581c66a8c24f1994679ced99693e37ae4e7bbdd4c15d75b8e22244a81ed76d60"},
    "asn1/src/asn1ct_value.erl" =>
      {12_384, "48db2e0d04491968b79ed91b7641c968c541f8917225f00e277627d38ea67b0f"},
    "asn1/src/asn1ct_rtt.erl" =>
      {135_654, "dbdbad10a9af2d46dd617315ef63e226f8425de0ad64a3446058200980d67374"}
  }
  @floor_identities %{
    "asn1/src/asn1ct_eval_ext.erl" =>
      {2092, "c2fddfd1f6091b225ae4f6eadda70b789927e9476a916ec960e6a64a2e6504ae"},
    "asn1/src/asn1ct_constructed_ber_bin_v2.erl" =>
      {49_528, "a173873d7d7a3082cd77ec8caac860b64f421bda2a91a9166845710e69bc97f5"},
    "asn1/src/asn1ct_constructed_per.erl" =>
      {68_908, "0e732766bf11e1e5bc73e79f8529b91eb065efba34fe0d6e29b323e778dbba5c"},
    "asn1/src/asn1ct_value.erl" =>
      {12_270, "771476506bfa10fae9db6a2476bf5487df9ee69030b8b6791473f3bf273608c3"},
    "asn1/src/asn1ct_rtt.erl" =>
      {134_820, "828cdca9f7ac0d4e6d867d712b0e991c94fa46665e17e360196aa39c89305d9d"}
  }
  @helpers [
    {:asn1ct_eval_ext, :transform_to_EXTERNAL1994, 1},
    {:asn1ct_eval_ext, :transform_to_EXTERNAL1994_maps, 1}
  ]

  def lane_record("core") do
    %{
      lane: "core",
      original_id: "EX-107",
      original_entry_raw: "{{:prefix, \":asn1ct_\"}, :compiler_pass}",
      owner: "01.1.1.4",
      semantic_status: :pending,
      selected_mfas: @helpers,
      caller_input_trace:
        "BER and PER dec_external/2 generate calls using fixed record fields or fixed map keys. At runtime the decoded EXTERNAL data is passed to one of two fixed helpers; from_type/3 selects a helper name only from M:maps(). The helpers return tuple/map values without atom constructors. The PER generator's list_to_atom(record_name(Gen, Typename)) constructs a schema-derived record tag before emitting the call and does not consume the decoded payload.",
      method: :source_only,
      started_at: @core_started_at,
      completed_at: @core_completed_at,
      elapsed_seconds: 312,
      reviews: [
        review(
          {:asn1ct_eval_ext, :transform_to_EXTERNAL1994, 1},
          "asn1/src/asn1ct_eval_ext.erl",
          10..29,
          [
            {"asn1/src/asn1ct_eval_ext.erl:10", "transform_to_EXTERNAL1994("},
            {"asn1/src/asn1ct_eval_ext.erl:24", "case Encoding of"},
            {"asn1/src/asn1ct_eval_ext.erl:25", "when is_list(Val); is_binary(Val)"},
            {"asn1/src/asn1ct_eval_ext.erl:28", "V"}
          ],
          "The complete helper only reshapes the already decoded EXTERNAL record and returns the original value outside its octet-aligned list/binary clause. Its fields are values copied into a tuple; it calls no atom constructor and has no path from caller-selected payload to atom creation."
        ),
        review(
          {:asn1ct_eval_ext, :transform_to_EXTERNAL1994_maps, 1},
          "asn1/src/asn1ct_eval_ext.erl",
          31..62,
          [
            {"asn1/src/asn1ct_eval_ext.erl:31", "transform_to_EXTERNAL1994_maps(V0)"},
            {"asn1/src/asn1ct_eval_ext.erl:46", "case V0 of"},
            {"asn1/src/asn1ct_eval_ext.erl:49", "identification => Identification"},
            {"asn1/src/asn1ct_eval_ext.erl:57", "#"},
            {"asn1/src/asn1ct_eval_ext.erl:60", "V =/= asn1_NOVALUE"}
          ],
          "The complete map helper copies fixed keys and caller-provided values into a result map, filtering the fixed asn1_NOVALUE sentinel. The dynamic selection chooses this fixed helper name from M:maps(); the supplied decoded fields are never converted into atoms."
        )
      ],
      generated_call_evidence: [
        {"asn1/src/asn1ct_constructed_ber_bin_v2.erl:314",
         "dec_external(#gen{pack=record}, RecordName)"},
        {"asn1/src/asn1ct_constructed_ber_bin_v2.erl:318", "{call,ext,transform_to_EXTERNAL1994"},
        {"asn1/src/asn1ct_constructed_ber_bin_v2.erl:320",
         "dec_external(#gen{pack=map}, _RecordName)"},
        {"asn1/src/asn1ct_constructed_ber_bin_v2.erl:328",
         "{call,ext,transform_to_EXTERNAL1994_maps"},
        {"asn1/src/asn1ct_constructed_per.erl:449",
         "dec_external(#gen{pack=record}=Gen, Typename)"},
        {"asn1/src/asn1ct_constructed_per.erl:455", "{call,ext,transform_to_EXTERNAL1994"},
        {"asn1/src/asn1ct_constructed_per.erl:458", "dec_external(#gen{pack=map}, _Typename)"},
        {"asn1/src/asn1ct_constructed_per.erl:466", "{call,ext,transform_to_EXTERNAL1994_maps"}
      ],
      pre_generated_atom_evidence: [
        {"asn1/src/asn1ct_constructed_per.erl:450",
         "RecordName = list_to_atom(record_name(Gen, Typename)),"}
      ],
      dynamic_dispatch_evidence: [
        {"asn1/src/asn1ct_value.erl:70", "Typename == ['EXTERNAL']"},
        {"asn1/src/asn1ct_value.erl:72", "T = case M:maps() of"},
        {"asn1/src/asn1ct_value.erl:76", "asn1ct_eval_ext:T(Val)"}
      ],
      runtime_template_evidence: [
        {"asn1/src/asn1ct_rtt.erl:76",
         "assert_defined({ext,transform_to_EXTERNAL1994,1}) -> ok;"},
        {"asn1/src/asn1ct_rtt.erl:77",
         "assert_defined({ext,transform_to_EXTERNAL1994_maps,1}) -> ok;"},
        {"asn1/src/asn1ct_rtt.erl:811", "{{ext,transform_to_EXTERNAL1994,1},"},
        {"asn1/src/asn1ct_rtt.erl:812", "transform_to_EXTERNAL1994({'EXTERNAL'"},
        {"asn1/src/asn1ct_rtt.erl:813", "{{ext,transform_to_EXTERNAL1994_maps,1},"},
        {"asn1/src/asn1ct_rtt.erl:814", "transform_to_EXTERNAL1994_maps(V0) ->"}
      ],
      ordinary_xref: :no_incoming_edges_is_not_semantic_evidence
    }
  end

  def lane_record("floor") do
    %{
      lane: "floor",
      original_id: "EX-107",
      original_entry_raw: "{{:prefix, \":asn1ct_\"}, :compiler_pass}",
      owner: "01.1.1.4",
      semantic_status: :pending,
      selected_mfas: @helpers,
      caller_input_trace:
        "Floor BER and PER dec_external/2 generate calls using fixed record fields or fixed map keys. At runtime decoded EXTERNAL data is passed to a fixed helper; from_type/3 selects the helper only from M:maps(). Neither complete helper has an atom constructor. Floor PER's list_to_atom(record_name(Gen, Typename)) builds a schema-derived record tag before emitting the call and is independent of the decoded payload.",
      method: :source_only,
      started_at: "2026-11-10T05:00:43Z",
      completed_at: "2026-11-10T05:04:29Z",
      elapsed_seconds: 226,
      reviews: [
        floor_review(
          {:asn1ct_eval_ext, :transform_to_EXTERNAL1994, 1},
          "asn1/src/asn1ct_eval_ext.erl",
          10..29,
          [
            {"asn1/src/asn1ct_eval_ext.erl:10", "transform_to_EXTERNAL1994("},
            {"asn1/src/asn1ct_eval_ext.erl:24", "case Encoding of"},
            {"asn1/src/asn1ct_eval_ext.erl:25", "when is_list(Val); is_binary(Val)"},
            {"asn1/src/asn1ct_eval_ext.erl:28", "V"}
          ],
          "The complete floor helper independently confirms a fixed tuple reshape of decoded EXTERNAL values. Only an octet-aligned list or binary takes the transformed branch; all other inputs return V. Neither branch constructs an atom or feeds a caller value to an atom constructor."
        ),
        floor_review(
          {:asn1ct_eval_ext, :transform_to_EXTERNAL1994_maps, 1},
          "asn1/src/asn1ct_eval_ext.erl",
          31..62,
          [
            {"asn1/src/asn1ct_eval_ext.erl:31", "transform_to_EXTERNAL1994_maps(V0)"},
            {"asn1/src/asn1ct_eval_ext.erl:46", "case V0 of"},
            {"asn1/src/asn1ct_eval_ext.erl:49", "identification => Identification"},
            {"asn1/src/asn1ct_eval_ext.erl:57", "#"},
            {"asn1/src/asn1ct_eval_ext.erl:60", "V =/= asn1_NOVALUE"}
          ],
          "The complete floor map helper copies decoded values under fixed keys and removes only the fixed asn1_NOVALUE value. The runtime dynamic call receives the helper selected by M:maps(), so payload values cannot select a helper name or reach atom creation."
        )
      ],
      generated_call_evidence: [
        {"asn1/src/asn1ct_constructed_ber_bin_v2.erl:309",
         "dec_external(#gen{pack=record}, RecordName)"},
        {"asn1/src/asn1ct_constructed_ber_bin_v2.erl:313", "{call,ext,transform_to_EXTERNAL1994"},
        {"asn1/src/asn1ct_constructed_ber_bin_v2.erl:315",
         "dec_external(#gen{pack=map}, _RecordName)"},
        {"asn1/src/asn1ct_constructed_ber_bin_v2.erl:323",
         "{call,ext,transform_to_EXTERNAL1994_maps"},
        {"asn1/src/asn1ct_constructed_per.erl:445",
         "dec_external(#gen{pack=record}=Gen, Typename)"},
        {"asn1/src/asn1ct_constructed_per.erl:451", "{call,ext,transform_to_EXTERNAL1994"},
        {"asn1/src/asn1ct_constructed_per.erl:454", "dec_external(#gen{pack=map}, _Typename)"},
        {"asn1/src/asn1ct_constructed_per.erl:462", "{call,ext,transform_to_EXTERNAL1994_maps"}
      ],
      pre_generated_atom_evidence: [
        {"asn1/src/asn1ct_constructed_per.erl:446",
         "RecordName = list_to_atom(record_name(Gen, Typename)),"}
      ],
      dynamic_dispatch_evidence: [
        {"asn1/src/asn1ct_value.erl:66", "Typename == ['EXTERNAL']"},
        {"asn1/src/asn1ct_value.erl:68", "T = case M:maps() of"},
        {"asn1/src/asn1ct_value.erl:72", "asn1ct_eval_ext:T(Val)"}
      ],
      runtime_template_evidence: [
        {"asn1/src/asn1ct_rtt.erl:76",
         "assert_defined({ext,transform_to_EXTERNAL1994,1}) -> ok;"},
        {"asn1/src/asn1ct_rtt.erl:77",
         "assert_defined({ext,transform_to_EXTERNAL1994_maps,1}) -> ok;"},
        {"asn1/src/asn1ct_rtt.erl:799", "{{ext,transform_to_EXTERNAL1994,1},"},
        {"asn1/src/asn1ct_rtt.erl:800", "transform_to_EXTERNAL1994({'EXTERNAL'"},
        {"asn1/src/asn1ct_rtt.erl:801", "{{ext,transform_to_EXTERNAL1994_maps,1},"},
        {"asn1/src/asn1ct_rtt.erl:802", "transform_to_EXTERNAL1994_maps(V0) ->"}
      ],
      ordinary_xref: :no_incoming_edges_is_not_semantic_evidence,
      lane_differences:
        Enum.to_list([
          "BER and PER record/map emission have shifted lines; floor builds map initialization with lists:zip while core uses its lane-specific parallel-list comprehension.",
          "PER record generation calls list_to_atom(record_name(Gen, Typename)) before emitting the helper call. This is schema-derived record construction in the generator, not a payload-to-atom operation inside either selected helper."
        ])
    }
  end

  def helper_mfas, do: @helpers
  def core_identities, do: @core_identities
  def floor_identities, do: @floor_identities

  defp review(mfa, path, range, citations, rationale) do
    {bytes, sha256} = Map.fetch!(@core_identities, path)

    %{
      mfa: mfa,
      source_path: path,
      sha256: sha256,
      bytes: bytes,
      method: :source_only,
      reviewed_ranges: [range],
      citations: citations,
      started_at: @core_started_at,
      completed_at: @core_completed_at,
      elapsed_seconds: 312,
      disposition: :fixed_shape_data_transform,
      removal_witness: :individual_exact_exclusion,
      rationale: rationale
    }
  end

  defp floor_review(mfa, path, range, citations, rationale) do
    {bytes, sha256} = Map.fetch!(@floor_identities, path)

    %{
      mfa: mfa,
      source_path: path,
      sha256: sha256,
      bytes: bytes,
      method: :source_only,
      reviewed_ranges: [range],
      citations: citations,
      started_at: "2026-11-10T05:00:43Z",
      completed_at: "2026-11-10T05:04:29Z",
      elapsed_seconds: 226,
      disposition: :fixed_shape_data_transform,
      removal_witness: :individual_exact_exclusion,
      rationale: rationale
    }
  end
end
