defmodule Fablebook.Rules do
  @moduledoc false

  alias Fablebook.Bundle.Entities
  alias Fablebook.{ComponentInfo, Error, Render}
  alias Phoenix.HTML.Safe
  alias Phoenix.LiveView.Rendered

  @rule_required_situation "required_situation"
  @rule_declared_component_input "declared_component_input"
  @rule_citation_resolution "citation_resolution"
  @rule_visible_placeholder_copy "visible_placeholder_copy"
  @rule_avoided_word "avoided_word"
  @rule_ids [
    @rule_required_situation,
    @rule_declared_component_input,
    @rule_citation_resolution,
    @rule_visible_placeholder_copy,
    @rule_avoided_word
  ]
  @known_options [:authoritative_records, :avoided_words, :known_findings, :policy, :waivers]
  @max_markup_bytes 262_144
  @unread_or_tag ~r/(<!--.*?-->|<(script|style)\b(?:[^>"']|"[^"]*"|'[^']*')*>.*?<\/\2\s*>)|<[a-z](?:[^>"']|"[^"]*"|'[^']*')*>/isu
  @tag_token ~r/<(?:[^>"']|"[^"]*"|'[^']*')*>/s
  @opening_tag ~r/^<\s*([a-z][a-z0-9:-]*)\b(.*?)(\/?)\s*>$/isu
  @closing_tag ~r/^<\/\s*([a-z][a-z0-9:-]*)\s*>$/iu
  @attribute ~r/(?:^|\s)([^\s=\/>]+)(?:\s*=\s*(?:"([^"]*)"|'([^']*)'|([^\s>]+)))?/s
  @inline_style_attribute "sty" <> "le"
  @css_block_closers %{40 => 41, 91 => 93, 123 => 125}
  @void_elements ~w(area base br col embed hr img input link meta param source track wbr)
  @numeric_reference ~r/&#(?:([0-9]+)|[xX]([0-9a-fA-F]+));?/
  @space_references ~r/&(?:nbsp|NonBreakingSpace|Tab|NewLine|ZeroWidthSpace|ensp|emsp|emsp13|emsp14|numsp|puncsp|thinsp|ThinSpace|hairsp|VeryThinSpace|MediumSpace|ThickSpace|NegativeThinSpace|NegativeMediumSpace|NegativeThickSpace|NegativeVeryThinSpace);?/u
  @unicode_spaces ~r/[\s\p{Z}]+/u
  @named_reference ~r/&(?:([A-Za-z])(acute|grave|circ|tilde|uml|ring|cedil)|[A-Za-z][A-Za-z0-9]*);/
  @accent_marks %{
    "acute" => "\u0301",
    "grave" => "\u0300",
    "circ" => "\u0302",
    "tilde" => "\u0303",
    "uml" => "\u0308",
    "ring" => "\u030A",
    "cedil" => "\u0327"
  }
  @copy_references %{
    "&shy;" => "",
    "&szlig;" => "ß",
    "&oslash;" => "ø",
    "&Oslash;" => "Ø",
    "&aelig;" => "æ",
    "&AElig;" => "Æ",
    "&eth;" => "ð",
    "&ETH;" => "Ð",
    "&thorn;" => "þ",
    "&THORN;" => "Þ"
  }
  @scaffolding_copy [
    ~r/illustrative/i,
    ~r/not provided in source/i,
    ~r/sample data/i,
    ~r/demo data/i,
    ~r/lorem\s+ipsum/i,
    ~r/\bTODO\b/i,
    ~r/\bFIXME\b/i,
    ~r/\bplaceholder\b/i,
    ~r/\bdummy\b/i
  ]
  @copy_attributes ~r/\b(?:aria-label|title|alt|placeholder|value)\s*=\s*(?:"([^"]*)"|'([^']*)')/iu
  @readable_attributes ~r/(?<![\w:-])(?:aria-label|title|alt|placeholder)\s*=\s*(?:"([^"]*)"|'([^']*)')/iu
  @value_attribute ~r/(?<![\w:-])value\s*=\s*(?:"([^"]*)"|'([^']*)')/iu
  @value_showing_input ~r/^<input(?=[\s\/>])(?!(?:[^>"']|"[^"]*"|'[^']*')*?\stype\s*=\s*["']?(?:checkbox|radio|password|color|range|file|image)(?![\w-]))/iu
  @datalists ~r/<datalist(?=[\s>])(?:[^>"']|"[^"]*"|'[^']*')*>.*?<\/datalist\s*>/isu
  @option_tag ~r/^<option(?=[\s\/>])/iu
  @hidden_inputs ~r/<input\b(?=(?:[^>"']|"[^"]*"|'[^']*')*?\stype\s*=\s*["']?hidden\b)(?:[^>"']|"[^"]*"|'[^']*')*>/iu

  @doc "Evaluates the bounded Scenario rules against compiled declarations and explicit local evidence."
  @spec evaluate(map(), map(), map()) :: map()
  def evaluate(entry, globals, options)
      when is_map(entry) and is_map(globals) and is_map(options) and not is_struct(entry) and
             not is_struct(globals) and not is_struct(options) do
    if valid_options?(options) do
      entry
      |> evaluate_situation(globals, options)
      |> record_unreached_content()
      |> apply_policy(entry, options)
    else
      result([finding(@rule_declared_component_input, :gap, :invalid_options)], nil)
    end
  rescue
    _ -> result([finding(@rule_declared_component_input, :gap, :evaluation_failed)], nil)
  catch
    _kind, _reason ->
      result([finding(@rule_declared_component_input, :gap, :evaluation_failed)], nil)
  end

  def evaluate(_entry, _globals, _options),
    do: result([finding(@rule_declared_component_input, :gap, :invalid_input)], nil)

  @doc false
  def avoided_words(nil), do: []

  def avoided_words(%{entries: entries}) do
    entries
    |> Enum.filter(&(&1.kind == "term"))
    |> Enum.flat_map(&term_avoided_words/1)
    |> Enum.group_by(fn {word, _term} -> word_key(word) end)
    |> Enum.map(fn {key, declarations} ->
      {words, terms} = Enum.unzip(declarations)

      %{
        word: key && words |> Enum.map(&String.trim/1) |> Enum.min(),
        terms: terms |> Enum.map(& &1.id) |> Enum.uniq() |> Enum.sort(),
        enforced?: Enum.any?(terms, &(&1.status != "proposal"))
      }
    end)
    |> Enum.sort_by(& &1.word)
  end

  @doc false
  def copy_count(markup, word), do: markup |> copy_segments() |> count_word(word_key(word))

  @doc false
  def word_key(word) when is_binary(word) do
    case word |> normalize_copy() |> String.trim() do
      "" -> nil
      key -> key
    end
  end

  def word_key(_word), do: nil

  @doc "Resolves compiled citation IDs only against caller-supplied local authoritative records."
  @spec resolve_citations(list(), map()) :: map()
  def resolve_citations(citations, authoritative_records)
      when is_list(citations) and is_map(authoritative_records) and
             not is_struct(authoritative_records) do
    if citations == [] do
      %{
        verdict: :pass,
        findings: [finding(@rule_citation_resolution, :not_applicable, :no_citations)]
      }
    else
      findings = Enum.map(citations, &resolve_citation(&1, authoritative_records))
      %{verdict: verdict(findings), findings: findings}
    end
  rescue
    _ -> citation_gap(:invalid_authority)
  catch
    _kind, _reason -> citation_gap(:invalid_authority)
  end

  def resolve_citations(_citations, _authoritative_records),
    do: citation_gap(:missing_authority)

  defp evaluate_situation(entry, globals, options) do
    case Map.get(entry, :description) do
      description when is_binary(description) and byte_size(description) > 0 ->
        if String.trim(description) == "" do
          result([finding(@rule_required_situation, :fail, :blank_situation)], nil)
        else
          prepare_entry(entry, globals, options)
        end

      _ ->
        result([finding(@rule_required_situation, :fail, :missing_situation)], nil)
    end
  end

  defp prepare_entry(entry, globals, options) do
    case Render.prepare(entry, globals) do
      {:ok, prepared} ->
        evaluate_prepared(entry, prepared, options)

      {:error, %Error{} = error} ->
        result([finding(@rule_declared_component_input, :gap, error.type, error)], nil)
    end
  end

  defp evaluate_prepared(entry, %{mode: mode} = prepared, options) do
    input_finding = declared_inputs(entry, prepared, mode)

    case input_finding.status do
      status when status in [:fail, :gap] ->
        result([finding(@rule_required_situation, :pass), input_finding], nil)

      _ ->
        citation_result =
          resolve_citations(
            Map.get(entry, :citations, []),
            Map.get(options, :authoritative_records, %{})
          )

        case citation_result.verdict do
          verdict when verdict in [:fail, :gap] ->
            result(
              [
                finding(@rule_required_situation, :pass),
                input_finding | citation_result.findings
              ],
              nil
            )

          :pass ->
            render_and_check(
              prepared,
              [
                finding(@rule_required_situation, :pass),
                input_finding | citation_result.findings
              ],
              options
            )
        end
    end
  end

  defp declared_inputs(_entry, %{mode: :heex}, _mode),
    do: finding(@rule_declared_component_input, :not_applicable, :compiled_heex)

  defp declared_inputs(entry, %{mode: :attrs_slots, scenario: scenario}, _mode) do
    case ComponentInfo.fetch(entry.subject.module, entry.subject.function) do
      {:ok, %{status: :present, attrs: attrs, slots: slots}} ->
        if operator_subject?(entry) do
          validate_operator_input(scenario, attrs)
        else
          validate_scenario_input(scenario, attrs, slots)
        end

      {:ok, :missing} ->
        finding(@rule_declared_component_input, :gap, :declaration_metadata_missing)

      {:error, _reason} ->
        finding(@rule_declared_component_input, :gap, :declaration_metadata_unavailable)
    end
  end

  defp declared_inputs(_entry, _prepared, _mode),
    do: finding(@rule_declared_component_input, :gap, :missing_render_data)

  defp validate_operator_input(scenario, attrs) do
    case validate_attrs(%{scenario: scenario}, attrs) do
      :ok -> finding(@rule_declared_component_input, :pass)
      {:error, issue} -> finding(@rule_declared_component_input, :fail, issue)
    end
  end

  defp validate_scenario_input(scenario, attrs, slots) do
    with {:ok, input} <- input_envelope(scenario),
         :ok <- validate_attrs(input.attrs, attrs),
         :ok <- validate_slots(input.slots, slots),
         {:ok, _assigns} <- Render.Slots.build(scenario) do
      finding(@rule_declared_component_input, :pass)
    else
      {:error, issue} -> finding(@rule_declared_component_input, :fail, issue)
    end
  end

  defp input_envelope(input) when is_map(input) and not is_struct(input) do
    attrs = Map.get(input, :attrs, %{})
    slots = Map.get(input, :slots, %{})

    if Enum.all?(Map.keys(input), &(&1 in [:attrs, :slots])) and plain_atom_map?(attrs) and
         plain_atom_map?(slots) do
      {:ok, %{attrs: attrs, slots: slots}}
    else
      {:error, :invalid_envelope}
    end
  end

  defp input_envelope(_input), do: {:error, :invalid_envelope}

  defp validate_attrs(values, declarations) do
    declared = Map.new(declarations, &{&1.name, &1})

    case reject_unknown_keys(values, declared, :attribute) do
      :ok -> validate_declared_values(values, declarations)
      {:error, _issue} = error -> error
    end
  end

  defp validate_declared_values(values, declarations) do
    Enum.reduce_while(declarations, :ok, fn declaration, :ok ->
      case Map.fetch(values, declaration.name) do
        {:ok, value} ->
          declared_attribute_result(value, declaration)

        :error ->
          missing_attribute_result(declaration)
      end
    end)
  end

  defp declared_attribute_result(value, declaration) do
    if valid_declared_value?(value, declaration),
      do: {:cont, :ok},
      else: {:halt, {:error, {:invalid_attribute, declaration.name}}}
  end

  defp missing_attribute_result(declaration) do
    if declaration.required and not Keyword.has_key?(declaration.opts, :default),
      do: {:halt, {:error, {:missing_attribute, declaration.name}}},
      else: {:cont, :ok}
  end

  defp valid_declared_value?(nil, %{required: false}), do: true

  defp valid_declared_value?(value, %{type: type, opts: opts}) do
    valid_type_value?(value, type) and valid_enum_value?(value, opts)
  end

  defp valid_type_value?(value, :string), do: is_binary(value)
  defp valid_type_value?(value, :atom), do: is_atom(value) and not is_nil(value)
  defp valid_type_value?(value, :boolean), do: is_boolean(value)
  defp valid_type_value?(value, :integer), do: is_integer(value)
  defp valid_type_value?(value, :float), do: is_float(value)
  defp valid_type_value?(value, :map), do: is_map(value) and not is_struct(value)
  defp valid_type_value?(value, :list), do: is_list(value)
  defp valid_type_value?(_value, :global), do: true
  defp valid_type_value?(_value, :any), do: true
  defp valid_type_value?(value, {:struct, module}), do: is_struct(value, module)

  defp valid_type_value?(value, {:fun, arity}) when is_integer(arity) and arity >= 0,
    do: is_function(value, arity)

  defp valid_type_value?(_value, {:fun, _arity}), do: false
  defp valid_type_value?(_value, _type), do: false

  defp valid_enum_value?(value, opts) do
    case Keyword.fetch(opts, :values) do
      {:ok, values} when is_list(values) -> value in values
      _ -> true
    end
  end

  defp validate_slots(values, declarations) do
    declared = Map.new(declarations, &{&1.name, &1})

    with :ok <- reject_unknown_keys(values, declared, :slot),
         :ok <- validate_required_slots(values, declarations) do
      validate_slot_entries(values, declared)
    end
  end

  defp validate_required_slots(values, declarations) do
    Enum.reduce_while(declarations, :ok, fn declaration, :ok ->
      if declaration.required and not nonempty_slot?(Map.get(values, declaration.name)) do
        {:halt, {:error, {:missing_slot, declaration.name}}}
      else
        {:cont, :ok}
      end
    end)
  end

  defp nonempty_slot?([_ | _]), do: true
  defp nonempty_slot?(value) when is_binary(value), do: value != ""
  defp nonempty_slot?(%Phoenix.LiveView.Rendered{}), do: true
  defp nonempty_slot?(_value), do: false

  defp validate_slot_entries(values, declarations_by_name) do
    Enum.reduce_while(values, :ok, fn {name, entries}, :ok ->
      case validate_slot_entries_for_name(name, entries, declarations_by_name) do
        :ok -> {:cont, :ok}
        {:error, issue} -> {:halt, {:error, issue}}
      end
    end)
  end

  defp validate_slot_entries_for_name(name, entries, declarations_by_name) do
    case Map.fetch(declarations_by_name, name) do
      {:ok, declaration} -> validate_slot_value(entries, declaration)
      :error -> {:error, {:unknown_slot, name}}
    end
  end

  defp validate_slot_value(entries, %{name: :inner_block, attrs: attrs}) do
    validate_slot_entry(entries, attrs)
  end

  defp validate_slot_value(entries, declaration) when is_list(entries) do
    Enum.reduce_while(entries, :ok, fn entry, :ok ->
      case validate_slot_entry(entry, declaration.attrs) do
        :ok -> {:cont, :ok}
        {:error, issue} -> {:halt, {:error, issue}}
      end
    end)
  end

  defp validate_slot_value(_entries, %{name: name}), do: {:error, {:invalid_slot, name}}

  defp validate_slot_entry(entry, attrs) when is_map(entry) and not is_struct(entry) do
    values = Map.drop(entry, [:content, :inner_block])

    with true <- plain_atom_map?(values),
         :ok <- validate_attrs(values, attrs),
         true <- valid_slot_content?(Map.get(entry, :content, Map.get(entry, :inner_block))) do
      :ok
    else
      false -> {:error, :invalid_slot_content}
      {:error, issue} -> {:error, issue}
    end
  end

  defp validate_slot_entry(value, _attrs)
       when is_binary(value) or is_function(value, 0) or is_function(value, 1) or
              is_struct(value, Phoenix.LiveView.Rendered),
       do: :ok

  defp validate_slot_entry(_entry, _attrs), do: {:error, :invalid_slot_entry}

  defp valid_slot_content?(content) when is_binary(content), do: true
  defp valid_slot_content?(%Rendered{}), do: true

  defp valid_slot_content?(content) when is_function(content, 0) or is_function(content, 1),
    do: true

  defp valid_slot_content?(_content), do: false

  defp reject_unknown_keys(values, declared, kind) do
    case Enum.find(Map.keys(values), &(not Map.has_key?(declared, &1))) do
      nil -> :ok
      key -> {:error, {unknown_key_issue(kind), key}}
    end
  end

  defp unknown_key_issue(:attribute), do: :unknown_attribute
  defp unknown_key_issue(:slot), do: :unknown_slot

  defp plain_atom_map?(value) when is_map(value) and not is_struct(value),
    do: Enum.all?(Map.keys(value), &is_atom/1)

  defp plain_atom_map?(_value), do: false

  defp operator_subject?(%{subject: %{module: Render, function: :operator_content}}), do: true
  defp operator_subject?(_entry), do: false

  defp render_and_check(prepared, findings, options) do
    case Render.render_prepared(prepared) do
      {:ok, %Rendered{} = rendered} ->
        markup = rendered |> Safe.to_iodata() |> IO.iodata_to_binary()
        copy_findings = [placeholder_finding(markup) | word_findings(markup, options)]
        result(findings ++ copy_findings, markup)

      {:error, %Error{} = error} ->
        result(
          findings ++ [finding(@rule_visible_placeholder_copy, :gap, error.type, error)],
          nil
        )
    end
  rescue
    _ -> result(findings ++ [finding(@rule_visible_placeholder_copy, :gap, :render_failed)], nil)
  catch
    _kind, _reason ->
      result(findings ++ [finding(@rule_visible_placeholder_copy, :gap, :render_failed)], nil)
  end

  defp placeholder_finding(markup) do
    case placeholder_status(markup) do
      {:present, word} ->
        @rule_visible_placeholder_copy
        |> finding(:fail, :visible_placeholder)
        |> Map.put(:detail, word)

      :absent ->
        finding(@rule_visible_placeholder_copy, :pass)

      :unknown ->
        finding(@rule_visible_placeholder_copy, :gap, :copy_evidence_too_large)
    end
  end

  defp word_findings(markup, options) do
    words = Map.get(options, :avoided_words, [])

    case compared_words(words, Map.get(options, :known_findings, [])) do
      [] ->
        []

      _compared when byte_size(markup) > @max_markup_bytes ->
        [finding(@rule_avoided_word, :gap, :copy_evidence_too_large)]

      compared ->
        segments = copy_segments(markup)

        case Enum.flat_map(compared, &word_finding(&1, segments)) do
          [] -> [finding(@rule_avoided_word, :pass)]
          findings -> findings
        end
    end
  end

  defp compared_words(avoided_words, known_findings) do
    known = Map.new(known_findings, &{word_key(&1.word), &1})
    declared = Enum.map(avoided_words, &{&1, Map.get(known, word_key(&1.word))})

    undeclared =
      known
      |> Map.drop(Enum.map(avoided_words, &word_key(&1.word)))
      |> Enum.sort()
      |> Enum.map(fn {_key, entry} ->
        {%{word: entry.word, terms: [], enforced?: true}, entry}
      end)

    declared ++ undeclared
  end

  defp word_finding({%{word: nil, terms: terms}, _entry}, _segments) do
    message =
      "The avoid list of #{term_label(terms)} has a blank or non-text item, which was not " <>
        "checked. Write each item as a word or phrase"

    [word_finding_with(:gap, :invalid_avoid_word, message)]
  end

  defp word_finding({item, entry}, segments) do
    found = if item.terms == [], do: 0, else: count_word(segments, word_key(item.word))
    known = if entry, do: entry.count, else: 0

    cond do
      found != known -> [mismatched_word_finding(item, found, known)]
      found == 0 -> []
      true -> [known_word_finding(item, found, entry.reason)]
    end
  end

  defp known_word_finding(item, found, reason) do
    message = "#{word_label(item)}: found #{found}, known #{found}. Reason: #{reason}"
    word_finding_with(:warning, :known_finding, message)
  end

  defp mismatched_word_finding(%{enforced?: enforced?} = item, found, known) do
    status = if enforced? or found < known, do: :fail, else: :warning

    issue =
      cond do
        found < known -> :known_finding_stale
        enforced? -> :avoided_word_gained
        true -> :avoided_word_proposed
      end

    word_finding_with(status, issue, mismatch_message(item, found, known))
  end

  defp mismatch_message(%{terms: []} = item, _found, _known),
    do:
      "#{inspect(item.word)} is in known_findings: but no canon term avoids it. " <>
        "Write the canon word or remove the entry"

  defp mismatch_message(item, 0, known),
    do: "#{word_label(item)}: found 0, known #{known}. Remove its known_findings: entry"

  defp mismatch_message(item, found, known) when found < known,
    do:
      "#{word_label(item)}: found #{found}, known #{known}. " <>
        "Lower the count of its known_findings: entry to #{found}"

  defp mismatch_message(%{enforced?: false} = item, found, known),
    do:
      "#{word_label(item)}: found #{found}, known #{known}. " <>
        "Only Proposal terms declare it, so this is advice"

  defp mismatch_message(item, found, known) do
    "#{word_label(item)}: found #{found}, known #{known}. Use the term's wording, or record " <>
      "an exemption in the waivers: option as a Waiver for avoided_word on this Story or Scenario" <>
      if(known > 0, do: ", in place of its known_findings: entry", else: "")
  end

  defp word_finding_with(status, issue, message),
    do: @rule_avoided_word |> finding(status, issue) |> Map.put(:message, message)

  defp word_label(%{word: word, terms: terms}),
    do: "Avoided word #{inspect(word)} (#{term_label(terms)})"

  defp term_label([term]), do: "term #{term}"
  defp term_label(terms), do: "terms #{Enum.join(terms, ", ")}"

  defp term_avoided_words(term) do
    excepted =
      term.data |> Map.get("avoid_exceptions") |> List.wrap() |> Enum.map(&word_key/1)

    term.data
    |> Map.get("avoid")
    |> List.wrap()
    |> Enum.reject(fn word -> word_key(word) != nil and word_key(word) in excepted end)
    |> Enum.map(&{&1, term})
  end

  defp copy_segments(markup) do
    cleaned =
      markup
      |> drop_unread()
      |> then(&Regex.replace(@hidden_inputs, &1, " "))

    tags = tags(cleaned)

    attributes =
      attribute_values(tags, @readable_attributes) ++
        attribute_values(value_showing_tags(cleaned, tags), @value_attribute)

    Enum.map(
      [Regex.replace(@tag_token, cleaned, " ") | attributes],
      &(&1 |> decode_copy() |> normalize_copy())
    )
  end

  defp tags(markup), do: @tag_token |> Regex.scan(markup) |> List.flatten()

  defp value_showing_tags(markup, tags) do
    suggestions =
      for [datalist] <- Regex.scan(@datalists, markup),
          tag <- tags(datalist),
          tag =~ @option_tag,
          do: tag

    Enum.filter(tags, &(&1 =~ @value_showing_input)) ++ suggestions
  end

  defp attribute_values(tags, attribute) do
    for tag <- tags,
        values <- Regex.scan(attribute, tag, capture: :all_but_first),
        do: Enum.find(values, "", &(&1 != ""))
  end

  defp drop_unread(markup) do
    Regex.replace(@unread_or_tag, markup, fn match, unread ->
      if unread == "", do: match, else: " "
    end)
  end

  defp decode_copy(copy),
    do:
      Regex.replace(
        @named_reference,
        decode_character_references(copy),
        &decode_named_reference/3
      )

  defp decode_named_reference(reference, "", "") do
    case Map.get(@copy_references, reference) || Entities.decode(reference) do
      ^reference -> " "
      decoded -> decoded
    end
  end

  defp decode_named_reference(_reference, letter, accent),
    do: letter <> Map.fetch!(@accent_marks, accent)

  defp normalize_copy(copy) do
    copy
    |> :unicode.characters_to_nfc_binary()
    |> String.downcase()
    |> then(&Regex.replace(@unicode_spaces, &1, " "))
  end

  defp count_word(segments, word) do
    suffix = if String.ends_with?(word, ~w(s x z ch sh)), do: "(?:es)?", else: "s?"

    pattern =
      Regex.compile!(
        "(?<![\\p{L}\\p{N}])#{Regex.escape(word)}#{suffix}(?![\\p{L}\\p{N}])",
        "u"
      )

    segments |> Enum.map(&length(Regex.scan(pattern, &1))) |> Enum.sum()
  end

  defp placeholder_status(markup) when byte_size(markup) <= @max_markup_bytes do
    cleaned = drop_unread(markup)

    visible_text =
      cleaned
      |> visible_text()
      |> decode_character_references()
      |> then(&Regex.replace(@unicode_spaces, &1, " "))

    attribute_copy =
      @copy_attributes
      |> Regex.scan(cleaned, capture: :all_but_first)
      |> Enum.map_join(" ", fn captures -> Enum.find(captures, "", &(&1 != "")) end)

    scaffolding_word(visible_text <> " " <> attribute_copy)
  end

  defp placeholder_status(_markup), do: :unknown

  defp scaffolding_word(copy) do
    case Enum.find_value(@scaffolding_copy, &Regex.run(&1, copy)) do
      nil -> :absent
      [word | _] -> {:present, word}
    end
  end

  defp visible_text(markup) do
    markup = drop_unread(markup)

    {offset, visible_parts, stack} =
      Enum.reduce(Regex.scan(@tag_token, markup, return: :index), {0, [], []}, fn [
                                                                                    {start,
                                                                                     length}
                                                                                  ],
                                                                                  {offset, parts,
                                                                                   stack} ->
        text = binary_part(markup, offset, start - offset)
        parts = if hidden_stack?(stack), do: parts, else: [text | parts]
        token = binary_part(markup, start, length)
        {start + length, parts, update_visibility_stack(token, stack)}
      end)

    trailing = binary_part(markup, offset, byte_size(markup) - offset)
    visible_parts = if hidden_stack?(stack), do: visible_parts, else: [trailing | visible_parts]

    visible_parts
    |> Enum.reverse()
    |> IO.iodata_to_binary()
  end

  defp update_visibility_stack(token, stack) do
    case Regex.run(@closing_tag, token) do
      [_, name] -> close_element(stack, String.downcase(name))
      nil -> open_element(token, stack)
    end
  end

  defp open_element(token, stack) do
    case Regex.run(@opening_tag, token) do
      [_, name, attributes, self_closing] ->
        name = String.downcase(name)

        if self_closing == "/" or name in @void_elements do
          stack
        else
          [{name, hidden_element?(name, attributes)} | stack]
        end

      _ ->
        stack
    end
  end

  defp close_element(stack, name) do
    case Enum.split_while(stack, fn {open_name, _hidden?} -> open_name != name end) do
      {_above, []} -> stack
      {_above, [_matching | below]} -> below
    end
  end

  defp hidden_element?(name, attributes) do
    name == "template" or
      Enum.any?(Regex.scan(@attribute, attributes), fn [_whole, attribute | values] ->
        attribute = String.downcase(attribute)
        value = Enum.find(values, &(&1 != ""))

        attribute == "hidden" or
          (attribute == @inline_style_attribute and is_binary(value) and hidden_style?(value))
      end)
  end

  defp hidden_style?(style) do
    style
    |> css_declarations()
    |> Enum.any?(fn declaration ->
      case String.split(declaration, ":", parts: 2) do
        [property, value] ->
          property = String.downcase(String.trim(property))

          value =
            value
            |> String.split("!", parts: 2)
            |> hd()
            |> String.trim()
            |> String.downcase()

          (property == "display" and value == "none") or
            (property == "visibility" and value in ["hidden", "collapse"])

        _ ->
          false
      end
    end)
  end

  defp css_declarations(style), do: split_css_declarations(style, [], [], nil, [], false)

  defp split_css_declarations(<<>>, current, declarations, _quote, _blocks, _escaped) do
    Enum.reverse([IO.iodata_to_binary(Enum.reverse(current)) | declarations])
  end

  defp split_css_declarations(<<char, rest::binary>>, current, declarations, quote, blocks, true) do
    split_css_declarations(rest, [char | current], declarations, quote, blocks, false)
  end

  defp split_css_declarations(<<char, rest::binary>>, current, declarations, quote, blocks, false)
       when not is_nil(quote) and char == ?\\ do
    split_css_declarations(rest, [char | current], declarations, quote, blocks, true)
  end

  defp split_css_declarations(<<char, rest::binary>>, current, declarations, quote, blocks, false)
       when not is_nil(quote) and char == quote do
    split_css_declarations(rest, [char | current], declarations, nil, blocks, false)
  end

  defp split_css_declarations(<<char, rest::binary>>, current, declarations, quote, blocks, false)
       when not is_nil(quote) do
    split_css_declarations(rest, [char | current], declarations, quote, blocks, false)
  end

  defp split_css_declarations(<<"/*", rest::binary>>, current, declarations, nil, blocks, false) do
    split_css_declarations(
      skip_css_comment(rest),
      [32 | current],
      declarations,
      nil,
      blocks,
      false
    )
  end

  defp split_css_declarations(<<char, rest::binary>>, current, declarations, nil, blocks, false)
       when char in [?', ?"] do
    split_css_declarations(rest, [char | current], declarations, char, blocks, false)
  end

  defp split_css_declarations(<<char, rest::binary>>, current, declarations, nil, blocks, false)
       when char == ?\\ do
    split_css_declarations(rest, [char | current], declarations, nil, blocks, true)
  end

  defp split_css_declarations(<<char, rest::binary>>, current, declarations, nil, blocks, false)
       when char in [?(, ?[, ?{] do
    split_css_declarations(rest, [char | current], declarations, nil, [char | blocks], false)
  end

  defp split_css_declarations(<<char, rest::binary>>, current, declarations, nil, blocks, false)
       when char in [?), ?], ?}] do
    split_css_declarations(
      rest,
      [char | current],
      declarations,
      nil,
      pop_css_block(char, blocks),
      false
    )
  end

  defp split_css_declarations(<<?;, rest::binary>>, current, declarations, nil, [], false) do
    declaration = IO.iodata_to_binary(Enum.reverse(current))
    split_css_declarations(rest, [], [declaration | declarations], nil, [], false)
  end

  defp split_css_declarations(<<char, rest::binary>>, current, declarations, nil, blocks, false) do
    split_css_declarations(rest, [char | current], declarations, nil, blocks, false)
  end

  defp pop_css_block(char, [opener | blocks]) do
    if Map.get(@css_block_closers, opener) == char, do: blocks, else: [opener | blocks]
  end

  defp pop_css_block(_char, blocks), do: blocks

  defp skip_css_comment(<<"*/", rest::binary>>), do: rest
  defp skip_css_comment(<<_char, rest::binary>>), do: skip_css_comment(rest)
  defp skip_css_comment(<<>>), do: <<>>

  defp hidden_stack?(stack), do: Enum.any?(stack, fn {_name, hidden?} -> hidden? end)

  defp decode_character_references(text) do
    text = Regex.replace(@numeric_reference, text, &decode_numeric_reference/1)

    Regex.replace(@space_references, text, " ")
  end

  defp decode_numeric_reference(reference) do
    digits = reference |> String.trim_leading("&#") |> String.trim_trailing(";")

    case digits do
      <<prefix, hexadecimal::binary>> when prefix in [?x, ?X] -> decode_codepoint(hexadecimal, 16)
      decimal -> decode_codepoint(decimal, 10)
    end
  end

  defp decode_codepoint(digits, base) do
    codepoint = String.to_integer(digits, base)

    if codepoint in 1..0x10FFFF and codepoint not in 0xD800..0xDFFF do
      <<codepoint::utf8>>
    else
      "�"
    end
  rescue
    ArgumentError -> "�"
  end

  defp resolve_citation(%{kind: kind, id: id}, records)
       when kind in [:persona, :job, :twin] and is_binary(id) and id != "" do
    case Map.fetch(records, kind) do
      {:ok, source} when is_map(source) and not is_struct(source) ->
        if Map.has_key?(source, id) do
          finding(@rule_citation_resolution, :pass, nil, nil, %{kind: kind, id: id})
        else
          error =
            Error.new(
              :broken_citation,
              "A cited record is missing from its authoritative source",
              %{kind: kind}
            )

          finding(@rule_citation_resolution, :fail, :broken_citation, error, %{kind: kind, id: id})
        end

      _ ->
        error =
          Error.new(:evidence_missing, "The authoritative citation source is unavailable", %{
            kind: kind
          })

        finding(@rule_citation_resolution, :gap, :authority_missing, error, %{kind: kind, id: id})
    end
  end

  defp resolve_citation(_citation, _records) do
    error =
      Error.new(:evidence_missing, "A compiled citation is unavailable or invalid", %{
        kind: :citation
      })

    finding(@rule_citation_resolution, :gap, :citation_missing, error)
  end

  defp citation_gap(issue) do
    error =
      Error.new(:evidence_missing, "Authoritative citation records are unavailable", %{
        kind: :citation
      })

    %{verdict: :gap, findings: [finding(@rule_citation_resolution, :gap, issue, error)]}
  end

  defp valid_options?(options) do
    Enum.all?(Map.keys(options), &(&1 in @known_options)) and
      Map.get(options, :policy, :strict) in [:strict, :draft]
  end

  defp apply_policy(result, entry, options) do
    {waivers, policy_errors} = normalize_waivers(Map.get(options, :waivers, []))
    policy = Map.get(options, :policy, :strict)

    findings =
      Enum.map(result.findings, fn
        %{status: :fail, rule_id: rule_id} = current when rule_id in @rule_ids ->
          case Enum.find(waivers, &waiver_matches?(&1, entry, rule_id)) do
            nil when policy == :draft ->
              %{current | status: :warning, severity: :warning}

            nil ->
              current

            waiver ->
              current
              |> Map.put(:status, :waived)
              |> Map.put(:severity, :waived)
              |> Map.put(:waiver, waiver)
          end

        current ->
          current
      end)

    %{
      result
      | findings: findings,
        waiver_count: Enum.count(findings, &(&1.status == :waived)),
        policy_errors: policy_errors,
        verdict: evaluation_verdict(findings, result.markup)
    }
  end

  defp record_unreached_content(%{markup: nil} = result) do
    if Enum.any?(result.findings, &(&1.rule_id == @rule_visible_placeholder_copy)) do
      result
    else
      findings =
        result.findings ++ [finding(@rule_visible_placeholder_copy, :gap, :render_not_reached)]

      %{result | findings: findings, verdict: evaluation_verdict(findings, nil)}
    end
  end

  defp record_unreached_content(result), do: result

  defp normalize_waivers([]), do: {[], []}

  defp normalize_waivers(waivers) when is_list(waivers) and length(waivers) <= 100 do
    normalized = Enum.reduce_while(waivers, {:ok, [], MapSet.new()}, &collect_waiver/2)

    case normalized do
      {:ok, accepted, _seen} -> {Enum.reverse(accepted), []}
      {:error, reasons} -> {[], reasons}
    end
  end

  defp normalize_waivers(_waivers), do: {[], [:invalid_waiver_options]}

  defp collect_waiver(waiver, {:ok, accepted, seen}) do
    case valid_waiver(waiver) do
      {:ok, normalized} ->
        identity = {normalized.rule_id, normalized.scope}

        if MapSet.member?(seen, identity) do
          {:halt, {:error, [:repeated_waiver]}}
        else
          {:cont, {:ok, [normalized | accepted], MapSet.put(seen, identity)}}
        end

      :error ->
        {:halt, {:error, [:invalid_waiver]}}
    end
  end

  defp valid_waiver(%{rule_id: rule_id, scope: scope, reason: reason} = waiver)
       when map_size(waiver) == 3 and rule_id in @rule_ids and is_binary(reason) do
    if String.trim(reason) != "" and valid_scope?(scope),
      do: {:ok, %{rule_id: rule_id, scope: scope, reason: reason}},
      else: :error
  end

  defp valid_waiver(_waiver), do: :error

  defp valid_scope?({:story, story_id}),
    do: is_binary(story_id) and String.trim(story_id) != ""

  defp valid_scope?({:scenario, story_id, scenario_id}),
    do:
      is_binary(story_id) and String.trim(story_id) != "" and is_binary(scenario_id) and
        String.trim(scenario_id) != ""

  defp valid_scope?(_scope), do: false

  defp waiver_matches?(%{rule_id: rule_id, scope: {:story, story_id}}, entry, rule_id),
    do: Map.get(entry, :story_id) == story_id

  defp waiver_matches?(
         %{rule_id: rule_id, scope: {:scenario, story_id, scenario_id}},
         entry,
         rule_id
       ),
       do: Map.get(entry, :story_id) == story_id and Map.get(entry, :id) == scenario_id

  defp waiver_matches?(_waiver, _entry, _rule_id), do: false

  defp finding(rule_id, status, issue \\ nil, error \\ nil, citation \\ nil) do
    %{
      rule_id: rule_id,
      status: status,
      evidence_status: status,
      severity: severity(status),
      issue: issue,
      error: error,
      citation: citation,
      waiver: nil
    }
  end

  defp severity(:fail), do: :error
  defp severity(:warning), do: :warning
  defp severity(:gap), do: :unavailable
  defp severity(_status), do: :none

  defp result(findings, markup),
    do: %{
      verdict: evaluation_verdict(findings, markup),
      findings: findings,
      waiver_count: 0,
      policy_errors: [],
      markup: markup
    }

  defp evaluation_verdict(findings, nil) do
    case verdict(findings) do
      :pass -> :gap
      current -> current
    end
  end

  defp evaluation_verdict(findings, _markup), do: verdict(findings)

  defp verdict(findings) do
    cond do
      Enum.any?(findings, &(&1.status == :fail)) -> :fail
      Enum.any?(findings, &(&1.status == :gap)) -> :gap
      true -> :pass
    end
  end
end
