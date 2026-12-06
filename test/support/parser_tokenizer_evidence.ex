defmodule Fablebook.Test.ParserTokenizerEvidence do
  @moduledoc false

  @core_started_at "2026-11-09T02:40:15Z"
  @core_completed_at "2026-11-09T02:41:36Z"
  @floor_started_at "2026-11-09T03:06:46Z"
  @floor_completed_at "2026-11-09T03:07:28Z"
  @core_hashes %{
    "asn1/src/asn1ct_parser2.erl" =>
      "9542877f5446e3a38fff2c892b67f19d52075bd4c05c6b43dc7b46fbf159cfb4",
    "asn1/src/asn1ct_tok.erl" =>
      "4ec523645deaacaf4452cc443ceb27c217b6a6dd6ba63eeaa771c5e4cce58222",
    "asn1/src/asn1ct.erl" => "c6d680ca6798f80e60c71a5f234d82c1d0c3505ef72fdd6ca320393c2b89df54"
  }
  @core_bytes %{
    "asn1/src/asn1ct_parser2.erl" => 73_086,
    "asn1/src/asn1ct_tok.erl" => 11_657
  }
  @floor_hashes %{
    "asn1/src/asn1ct_parser2.erl" =>
      "7fddafa8be67b9388e42e4f1332f93ace5d0607d8090f308b35df4acc9b8fb30",
    "asn1/src/asn1ct_tok.erl" =>
      "4d8bde4d0da13582c1da72d235168521d2ebdbdd98b41635edece96afe5a1bf2"
  }

  def records do
    [
      %{
        lane: "core",
        method: :source_only,
        started_at: @core_started_at,
        completed_at: @core_completed_at,
        elapsed_seconds: 81,
        reviews: [
          review(
            {:asn1ct_parser2, :parse, 2},
            "asn1/src/asn1ct_parser2.erl",
            1..2309,
            [
              {"asn1/src/asn1ct_parser2.erl:38", "try do_parse(Tokens0) of"},
              {"asn1/src/asn1ct_parser2.erl:43", "handle_parse_error(File0, Fun())"},
              {"asn1/src/asn1ct_parser2.erl:45", "handle_parse_error(File0, Tokens)"},
              {"asn1/src/asn1ct_parser2.erl:64", "parse_error(Tokens2)"},
              {"asn1/src/asn1ct_parser2.erl:2283", "list_to_atom([$&|atom_to_list(FieldName)])"},
              {"asn1/src/asn1ct_parser2.erl:2285", "list_to_atom([$&|atom_to_list(FieldName)])"}
            ],
            "The tokenizer derives tokens from file contents and parse/2 retains an error path that converts a field reference into a new atom. Its input is caller-chosen ASN.1 text, so the selected MFA reaches atom creation."
          ),
          review(
            {:asn1ct_parser2, :format_error, 1},
            "asn1/src/asn1ct_parser2.erl",
            1..2309,
            [{"asn1/src/asn1ct_parser2.erl:75", "io_lib:format"}],
            "format_error/1 only formats the supplied syntax error token; it does not convert text into atoms. This MFA is selected as part of the exact EX-107 slice but is a no-sink disposition."
          ),
          review(
            {:asn1ct_tok, :file, 1},
            "asn1/src/asn1ct_tok.erl",
            1..376,
            [
              {"asn1/src/asn1ct_tok.erl:33", "file:open(File0, [read])"},
              {"asn1/src/asn1ct_tok.erl:38", "process(Stream, 1, [])"},
              {"asn1/src/asn1ct_tok.erl:48", "io:get_line(Stream, '')"},
              {"asn1/src/asn1ct_tok.erl:54", "tokenise(Stream, L, Lno0, [])"},
              {"asn1/src/asn1ct_tok.erl:76", "get_name(T, [H])"},
              {"asn1/src/asn1ct_tok.erl:79", "get_name(T, [H])"},
              {"asn1/src/asn1ct_tok.erl:146", "typereference,Lno,X"},
              {"asn1/src/asn1ct_tok.erl:153", "identifier,Lno,X"},
              {"asn1/src/asn1ct_tok.erl:163", "list_to_atom([H])"},
              {"asn1/src/asn1ct_tok.erl:188", "list_to_atom(lists:reverse(Acc))"},
              {"asn1/src/asn1ct_tok.erl:191", "list_to_atom(lists:reverse(Acc))"},
              {"asn1/src/asn1ct_tok.erl:197", "list_to_atom(lists:reverse(Acc))"},
              {"asn1/src/asn1ct_tok.erl:200", "list_to_atom(lists:reverse(Acc))"}
            ],
            "file/1 reads the caller-selected ASN.1 source file, tokenise/4 routes identifier and punctuation characters through list_to_atom/1, and get_name/2 atomizes the lexed name. Caller-controlled file text reaches atom creation."
          ),
          review(
            {:asn1ct_tok, :format_error, 1},
            "asn1/src/asn1ct_tok.erl",
            1..376,
            [{"asn1/src/asn1ct_tok.erl:69", "io_lib:format"}],
            "format_error/1 formats fixed lexical errors or the supplied error term and has no atom conversion path. This MFA remains selected for a source-backed no-sink disposition."
          )
        ],
        caller_edges: [
          edge(
            {:asn1ct, :scan_pass, 1},
            {:asn1ct_tok, :file, 1},
            "asn1/src/asn1ct.erl:384",
            "asn1ct_tok:file(File)"
          ),
          edge(
            {:asn1ct, :set_scan_parse_pass_1, 2},
            {:asn1ct_tok, :file, 1},
            "asn1/src/asn1ct.erl:401",
            "asn1ct_tok:file(F)"
          ),
          edge(
            {:asn1ct, :set_scan_parse_pass_1, 2},
            {:asn1ct_parser2, :parse, 2},
            "asn1/src/asn1ct.erl:405",
            "asn1ct_parser2:parse(File, Tokens)"
          ),
          edge(
            {:asn1ct, :parse_pass, 1},
            {:asn1ct_parser2, :parse, 2},
            "asn1/src/asn1ct.erl:415",
            "asn1ct_parser2:parse(File, Tokens)"
          )
        ],
        wrapper: %{
          caller: {:asn1ct, :set_scan_parse_pass, 1},
          target: {:asn1ct, :set_scan_parse_pass_1, 2},
          citations: [{"asn1/src/asn1ct.erl:393", "set_scan_parse_pass_1(Files, St)"}]
        }
      },
      %{
        lane: "floor",
        method: :source_only,
        started_at: @floor_started_at,
        completed_at: @floor_completed_at,
        elapsed_seconds: 42,
        reviews: [
          floor_review(
            {:asn1ct_parser2, :parse, 2},
            "asn1/src/asn1ct_parser2.erl",
            1..2305,
            [
              {"asn1/src/asn1ct_parser2.erl:34", "try do_parse(Tokens0) of"},
              {"asn1/src/asn1ct_parser2.erl:39", "handle_parse_error(File0, Fun())"},
              {"asn1/src/asn1ct_parser2.erl:41", "handle_parse_error(File0, Tokens)"},
              {"asn1/src/asn1ct_parser2.erl:60", "parse_error(Tokens2)"},
              {"asn1/src/asn1ct_parser2.erl:2279", "list_to_atom([$&|atom_to_list(FieldName)])"},
              {"asn1/src/asn1ct_parser2.erl:2281", "list_to_atom([$&|atom_to_list(FieldName)])"}
            ],
            "The exact floor parser routes tokenizer-derived tokens through do_parse/1 and returns malformed token failures through handle_parse_error/2. Both field-reference branches in get_token/1 convert the token field name to an ampersand-prefixed atom; caller-chosen ASN.1 text reaches that path.",
            72_969
          ),
          floor_review(
            {:asn1ct_parser2, :format_error, 1},
            "asn1/src/asn1ct_parser2.erl",
            1..2305,
            [
              {"asn1/src/asn1ct_parser2.erl:71", "io_lib:format"}
            ],
            "The floor format_error/1 clauses only format the supplied syntax token and introduce no atom conversion.",
            72_969
          ),
          floor_review(
            {:asn1ct_tok, :file, 1},
            "asn1/src/asn1ct_tok.erl",
            1..372,
            [
              {"asn1/src/asn1ct_tok.erl:29", "file:open(File0, [read])"},
              {"asn1/src/asn1ct_tok.erl:34", "process(Stream, 1, [])"},
              {"asn1/src/asn1ct_tok.erl:44", "io:get_line(Stream, '')"},
              {"asn1/src/asn1ct_tok.erl:50", "tokenise(Stream, L, Lno0, [])"},
              {"asn1/src/asn1ct_tok.erl:72", "get_name(T, [H])"},
              {"asn1/src/asn1ct_tok.erl:75", "get_name(T, [H])"},
              {"asn1/src/asn1ct_tok.erl:142", "typereference,Lno,X"},
              {"asn1/src/asn1ct_tok.erl:149", "identifier,Lno,X"},
              {"asn1/src/asn1ct_tok.erl:159", "list_to_atom([H])"},
              {"asn1/src/asn1ct_tok.erl:184", "list_to_atom(lists:reverse(Acc))"},
              {"asn1/src/asn1ct_tok.erl:187", "list_to_atom(lists:reverse(Acc))"},
              {"asn1/src/asn1ct_tok.erl:193", "list_to_atom(lists:reverse(Acc))"},
              {"asn1/src/asn1ct_tok.erl:196", "list_to_atom(lists:reverse(Acc))"}
            ],
            "The floor file/1 reads caller-selected ASN.1 text. Its exact tokenise/4 and get_name/2 branches mirror core and convert caller-derived identifiers and generic punctuation to atoms. This conclusion is separately pinned to floor bytes and was reached by comparing each complete source; no tokenizer operation was invoked.",
            11_540
          ),
          floor_review(
            {:asn1ct_tok, :format_error, 1},
            "asn1/src/asn1ct_tok.erl",
            1..372,
            [
              {"asn1/src/asn1ct_tok.erl:65", "io_lib:format"}
            ],
            "The floor format_error/1 clauses return fixed lexical messages or format an error term; they do not atomize caller text.",
            11_540
          )
        ],
        caller_edges: [
          edge(
            {:asn1ct, :scan_pass, 1},
            {:asn1ct_tok, :file, 1},
            "asn1/src/asn1ct.erl:379",
            "asn1ct_tok:file(File)"
          ),
          edge(
            {:asn1ct, :set_scan_parse_pass_1, 2},
            {:asn1ct_tok, :file, 1},
            "asn1/src/asn1ct.erl:396",
            "asn1ct_tok:file(F)"
          ),
          edge(
            {:asn1ct, :set_scan_parse_pass_1, 2},
            {:asn1ct_parser2, :parse, 2},
            "asn1/src/asn1ct.erl:400",
            "asn1ct_parser2:parse(File, Tokens)"
          ),
          edge(
            {:asn1ct, :parse_pass, 1},
            {:asn1ct_parser2, :parse, 2},
            "asn1/src/asn1ct.erl:410",
            "asn1ct_parser2:parse(File, Tokens)"
          )
        ],
        wrapper: %{
          caller: {:asn1ct, :set_scan_parse_pass, 1},
          target: {:asn1ct, :set_scan_parse_pass_1, 2},
          citations: [{"asn1/src/asn1ct.erl:388", "set_scan_parse_pass_1(Files, St)"}]
        }
      }
    ]
  end

  defp review(mfa, source_path, range, citations, rationale) do
    disposition = disposition_for(mfa)

    %{
      mfa: mfa,
      source_path: source_path,
      sha256: Map.fetch!(@core_hashes, source_path),
      bytes: Map.fetch!(@core_bytes, source_path),
      method: :source_only,
      reviewed_ranges: [range],
      citations: citations,
      started_at: @core_started_at,
      completed_at: @core_completed_at,
      elapsed_seconds: 81,
      disposition: disposition,
      removal_witness: if(disposition == :tier, do: :individual_mfa, else: :specific_exclusion),
      rationale: rationale
    }
  end

  defp floor_review(mfa, source_path, range, citations, rationale, bytes) do
    disposition = disposition_for(mfa)

    %{
      mfa: mfa,
      source_path: source_path,
      sha256: Map.fetch!(@floor_hashes, source_path),
      bytes: bytes,
      method: :source_only,
      reviewed_ranges: [range],
      citations: citations,
      started_at: @floor_started_at,
      completed_at: @floor_completed_at,
      elapsed_seconds: 42,
      disposition: disposition,
      removal_witness: if(disposition == :tier, do: :individual_mfa, else: :specific_exclusion),
      rationale: rationale
    }
  end

  defp disposition_for({_module, function, _arity}) when function in [:parse, :file], do: :tier
  defp disposition_for({_module, :format_error, 1}), do: :pure_data

  defp edge(caller, target, citation, expected),
    do: %{caller: caller, target: target, citations: [{citation, expected}]}
end
