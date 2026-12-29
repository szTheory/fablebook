defmodule Fablebook.RulesTest.Subject do
  @moduledoc false

  use Phoenix.Component

  attr :title, :string, required: true
  attr :tone, :string, values: ["calm", "urgent"], default: "calm"
  attr :note, :string

  slot :choice do
    attr :label, :string, required: true
  end

  def render(assigns) do
    Process.put(:rules_subject_invoked, true)

    ~H"""
    <section aria-label="Rules fixture section">
      <script>const note = "Lorem ipsum hidden";</script>
      <style>.copy::after { content: "Lorem ipsum hidden"; }</style>
      <span hidden>Lorem ipsum hidden</span>
      <div hidden><div>Lorem ipsum hidden</div><p>Lorem ipsum hidden</p></div>
      <p style="display: none">Lorem ipsum hidden</p>
      <template><div><p>Lorem ipsum hidden</p></div></template>
      <p :if={@title == "encoded_decimal"}>lorem&#32;ipsum</p>
      <p :if={@title == "encoded_hex"}>lorem&#x20;ipsum</p>
      <p :if={@title == "encoded_nbsp"}>lorem&nbsp;ipsum</p>
      <p :if={@title == "encoded_emsp"}>lorem&emsp;ipsum</p>
      <p :if={@title == "encoded_tab"}>lorem&Tab;ipsum</p>
      <p :if={@title == "encoded_newline"}>lorem&NewLine;ipsum</p>
      <p :if={@title == "visible_style_comment"} style="/* display: none */">Lorem ipsum</p>
      <p :if={@title == "visible_custom_property"} style="--copy: display:none">Lorem ipsum</p>
      <p :if={@title == "visible_quoted_semicolon"} style="--copy: 'x; display:none;'">Lorem ipsum</p>
      <p :if={@title == "visible_bracket_block"} style="--copy: [x; display:none;]">Lorem ipsum</p>
      <p :if={@title == "visible_brace_block"} style="--copy: {x; display:none;}">Lorem ipsum</p>
      <p :if={@title == "visible_mismatched_block"} style="--copy: [x); display:none;]">Lorem ipsum</p>
      <p :if={@title == "attribute_copy"} aria-label="Illustrative actions">Reassign</p>
      <p :if={@title == "scaffolding_copy"}>Not provided in source</p>
      <div :if={@title == "commented_script"}>
        <!-- the hook <script> lives in app.js -->
        <p>Lorem ipsum</p>
        <script>window.x = 1</script>
      </div>
      <h1 data-tone={@tone}>{@title}</h1>
      <div :for={choice <- @choice}>{render_slot(choice)}</div>
    </section>
    """
  end
end

defmodule Fablebook.RulesTest.Book do
  @moduledoc false

  def __fablebook_book__ do
    %{
      id: "rules_fixture",
      title: "Rules fixture",
      description: "Independent compiled Scenario rule fixture.",
      path: "/admin/dev/fablebook",
      story_modules: [Fablebook.RulesTest.Book.Story]
    }
  end
end

defmodule Fablebook.RulesTest.Book.Story do
  @moduledoc false

  alias Fablebook.RulesTest.Subject

  use Phoenix.Component

  use Fablebook.Story,
    subject: &Subject.render/1,
    tier: :screen

  @scenario title: "Valid declaration",
            desc: "A source-backed Scenario has a real situation.",
            persona: "ops-lead",
            job: "JOB-01",
            twin: "fr-dispatch"
  def valid, do: data(%{title: "Résumé"})

  @scenario title: "Required input omitted", desc: "A required input is missing."
  def missing_title, do: data(%{tone: "calm"})

  @scenario title: "Wrongly typed input", desc: "An input has the wrong type."
  def wrong_title, do: data(%{title: 42})

  @scenario title: "Unknown input", desc: "An undeclared input was supplied."
  def unknown_attr, do: data(%{title: "Known", mystery: "Unknown"})

  @scenario title: "Out of enum input", desc: "An enum value is not declared."
  def invalid_tone, do: data(%{title: "Known", tone: "loud"})

  @scenario title: "Unknown slot", desc: "A slot is not declared."
  def unknown_slot do
    Process.put(:rules_scenario_invoked, true)
    %{attrs: %{title: "Known"}, slots: %{unknown: [%{content: "Choice"}]}}
  end

  @scenario title: "Invalid slot input", desc: "A required slot attribute is missing."
  def invalid_slot do
    Process.put(:rules_scenario_invoked, true)
    %{attrs: %{title: "Known"}, slots: %{choice: [%{content: "Choice"}]}}
  end

  @scenario title: "Visible placeholder", desc: "A visible placeholder must be reported."
  def placeholder, do: data(%{title: "Lorem ipsum", tone: "calm"})

  @scenario title: "Decimal entity placeholder", desc: "Decimal HTML spaces are visible."
  def encoded_decimal, do: data(%{title: "encoded_decimal", tone: "calm"})

  @scenario title: "Hex entity placeholder", desc: "Hexadecimal HTML spaces are visible."
  def encoded_hex, do: data(%{title: "encoded_hex", tone: "calm"})

  @scenario title: "Named nonbreaking space placeholder", desc: "Named HTML spaces are visible."
  def encoded_nbsp, do: data(%{title: "encoded_nbsp", tone: "calm"})

  @scenario title: "Named em space placeholder", desc: "Named HTML spaces are visible."
  def encoded_emsp, do: data(%{title: "encoded_emsp", tone: "calm"})

  @scenario title: "Named tab placeholder", desc: "Named HTML whitespace is visible."
  def encoded_tab, do: data(%{title: "encoded_tab", tone: "calm"})

  @scenario title: "Named newline placeholder", desc: "Named HTML whitespace is visible."
  def encoded_newline, do: data(%{title: "encoded_newline", tone: "calm"})

  @scenario title: "Visible copy with CSS comment", desc: "Comments are not declarations."
  def visible_style_comment, do: data(%{title: "visible_style_comment", tone: "calm"})

  @scenario title: "Visible copy with custom property",
            desc: "Custom values are not declarations."
  def visible_custom_property, do: data(%{title: "visible_custom_property", tone: "calm"})

  @scenario title: "Visible copy with quoted semicolon",
            desc: "Quoted semicolons do not split CSS."
  def visible_quoted_semicolon, do: data(%{title: "visible_quoted_semicolon", tone: "calm"})

  @scenario title: "Visible copy with bracketed semicolon",
            desc: "Bracketed semicolons do not split CSS."
  def visible_bracket_block, do: data(%{title: "visible_bracket_block", tone: "calm"})

  @scenario title: "Visible copy with braced semicolon",
            desc: "Braced semicolons do not split CSS."
  def visible_brace_block, do: data(%{title: "visible_brace_block", tone: "calm"})

  @scenario title: "Visible copy with mismatched block closer",
            desc: "A mismatched closer does not end a CSS block."
  def visible_mismatched_block, do: data(%{title: "visible_mismatched_block", tone: "calm"})

  @scenario title: "Scaffolding copy in a label", desc: "Accessible names carry copy too."
  def attribute_copy, do: data(%{title: "attribute_copy", tone: "calm"})

  @scenario title: "Scaffolding copy in visible text",
            desc: "Internal notes are not product copy."
  def scaffolding_copy, do: data(%{title: "scaffolding_copy", tone: "calm"})

  @scenario title: "Copy after a commented tag", desc: "A comment that names a tag hides nothing."
  def commented_script, do: data(%{title: "commented_script", tone: "calm"})

  @scenario title: "No visible placeholder", desc: "Hidden and authored values stay distinct."
  def clear_copy, do: data(%{title: "Clean visible copy", tone: "calm"})

  @scenario title: "Oversize copy", desc: "Markup past the evidence limit."
  def oversize_copy, do: data(%{title: String.duplicate("a ", 150_000), tone: "calm"})

  @scenario title: "Unavailable copy", desc: "A Scenario crash is an evidence gap."
  def crashing, do: raise("private scenario failure")

  @scenario title: "HEEx declaration", desc: "Compiled HEEx supplies its own assigns."
  def compiled(assigns), do: ~H"<p>{@title}</p>"

  defp data(attrs) do
    Process.put(:rules_scenario_invoked, true)
    %{attrs: attrs, slots: %{choice: [%{label: "Primary", content: "Open details"}]}}
  end
end

defmodule Fablebook.RulesTest do
  use ExUnit.Case, async: true

  alias Fablebook.{Catalog, Error, Rules}

  @authorities %{
    persona: %{"ops-lead" => %{id: "ops-lead"}},
    job: %{"JOB-01" => %{id: "JOB-01"}},
    twin: %{"fr-dispatch" => %{id: "fr-dispatch"}}
  }

  test "a valid compiled Scenario returns safe visible markup and passes resolved citations" do
    entry = scenario("valid")

    assert Code.ensure_loaded?(Fablebook.Rules) and
             function_exported?(Fablebook.Rules, :evaluate, 3)

    result = evaluate(entry, %{}, %{authoritative_records: @authorities})

    assert result.verdict == :pass
    assert result.waiver_count == 0
    assert Enum.all?(result.findings, &(&1.status in [:pass, :not_applicable]))
    assert result.markup =~ "Résumé"
    assert result.markup =~ "Open details"
    assert result.markup =~ "data-tone=\"calm\""
  end

  test "blank situations fail before the compiled Scenario function executes" do
    Process.put(:rules_scenario_invoked, false)
    entry = scenario("valid") |> Map.put(:description, "  ")

    result = evaluate(entry)

    assert result.verdict == :fail
    assert finding(result, "required_situation").status == :fail
    assert finding(result, "visible_placeholder_copy").status == :gap
    refute Process.get(:rules_scenario_invoked)
  end

  test "declared input and slot failures stop before the subject component executes" do
    for id <- [
          "missing_title",
          "wrong_title",
          "unknown_attr",
          "invalid_tone",
          "unknown_slot",
          "invalid_slot"
        ] do
      Process.put(:rules_scenario_invoked, false)
      Process.delete(:rules_subject_invoked)

      result = evaluate(scenario(id))

      assert result.verdict == :fail

      assert Enum.any?(
               result.findings,
               &(&1.rule_id == "declared_component_input" and &1.status == :fail)
             )

      assert Process.get(:rules_scenario_invoked)
      refute Process.get(:rules_subject_invoked)
    end
  end

  test "citation sources distinguish unavailable authority from a broken citation and stop rendering" do
    citations = [%{kind: :persona, id: "ops-lead"}]

    assert Code.ensure_loaded?(Fablebook.Rules) and
             function_exported?(Fablebook.Rules, :resolve_citations, 2)

    missing_source = resolve_citations(citations, %{})
    assert missing_source.verdict == :gap
    assert [%{status: :gap, error: %Error{type: :evidence_missing}}] = missing_source.findings

    broken = resolve_citations(citations, %{persona: %{}})
    assert broken.verdict == :fail
    assert [%{status: :fail, error: %Error{type: :broken_citation}}] = broken.findings

    Process.delete(:rules_subject_invoked)
    result = evaluate(scenario("valid"), %{}, %{authoritative_records: %{persona: %{}}})
    assert result.verdict == :fail
    refute Process.get(:rules_subject_invoked)
  end

  test "only visible placeholder text fails the copy rule" do
    clean = evaluate(scenario("clear_copy"), %{}, %{authoritative_records: @authorities})
    assert clean.verdict == :pass

    assert Enum.any?(
             clean.findings,
             &(&1.rule_id == "visible_placeholder_copy" and &1.status == :pass)
           )

    placeholder = evaluate(scenario("placeholder"), %{}, %{authoritative_records: @authorities})
    assert placeholder.verdict == :fail

    assert Enum.any?(
             placeholder.findings,
             &(&1.rule_id == "visible_placeholder_copy" and &1.status == :fail)
           )

    for id <- [
          "attribute_copy",
          "scaffolding_copy",
          "commented_script",
          "encoded_decimal",
          "encoded_hex",
          "encoded_nbsp",
          "encoded_emsp",
          "encoded_tab",
          "encoded_newline",
          "visible_style_comment",
          "visible_custom_property",
          "visible_quoted_semicolon",
          "visible_bracket_block",
          "visible_brace_block",
          "visible_mismatched_block"
        ] do
      encoded = evaluate(scenario(id), %{}, %{authoritative_records: @authorities})
      assert encoded.verdict == :fail
      assert finding(encoded, "visible_placeholder_copy").status == :fail
    end
  end

  test "strict findings are errors and Draft turns eligible rule errors into warnings" do
    strict = evaluate(scenario("placeholder"), %{}, %{authoritative_records: @authorities})
    strict_finding = finding(strict, "visible_placeholder_copy")
    assert strict.verdict == :fail
    assert strict_finding.status == :fail
    assert strict_finding.evidence_status == :fail
    assert strict_finding.severity == :error

    draft =
      evaluate(scenario("placeholder"), %{}, %{
        authoritative_records: @authorities,
        policy: :draft
      })

    draft_finding = finding(draft, "visible_placeholder_copy")
    assert draft.verdict == :pass
    assert draft_finding.status == :warning
    assert draft_finding.evidence_status == :fail
    assert draft_finding.severity == :warning
    assert draft.waiver_count == 0
  end

  test "a reasoned rule Waiver applies only to its exact Story or Scenario target" do
    scenario_scope = %{
      rule_id: "visible_placeholder_copy",
      scope: {:scenario, "story", "placeholder"},
      reason: "The fixture retains the source placeholder for this one Scenario."
    }

    waived =
      evaluate(scenario("placeholder"), %{}, %{
        authoritative_records: @authorities,
        waivers: [scenario_scope]
      })

    waived_finding = finding(waived, "visible_placeholder_copy")
    assert waived.verdict == :pass
    assert waived.waiver_count == 1
    assert waived_finding.status == :waived
    assert waived_finding.evidence_status == :fail
    assert waived_finding.severity == :waived
    assert waived_finding.waiver == scenario_scope

    story_scope = %{scenario_scope | scope: {:story, "story"}}

    assert evaluate(scenario("placeholder"), %{}, %{
             authoritative_records: @authorities,
             waivers: [story_scope]
           }).waiver_count == 1

    for waiver <- [
          %{scenario_scope | rule_id: "citation_resolution"},
          %{scenario_scope | scope: {:story, "another-story"}},
          %{scenario_scope | scope: {:scenario, "story", "valid"}}
        ] do
      unchanged =
        evaluate(scenario("placeholder"), %{}, %{
          authoritative_records: @authorities,
          waivers: [waiver]
        })

      unchanged_finding = finding(unchanged, "visible_placeholder_copy")
      assert unchanged.verdict == :fail
      assert unchanged.waiver_count == 0
      assert unchanged_finding.status == :fail
      assert unchanged_finding.severity == :error
    end
  end

  test "blank, global and repeated Waiver options never suppress a strict finding" do
    matching = %{
      rule_id: "visible_placeholder_copy",
      scope: {:scenario, "story", "placeholder"},
      reason: "A deliberate exception."
    }

    invalid_sets = [
      [%{matching | reason: "  "}],
      [%{matching | scope: :global}],
      [matching, matching]
    ]

    for waivers <- invalid_sets do
      result =
        evaluate(scenario("placeholder"), %{}, %{
          authoritative_records: @authorities,
          waivers: waivers
        })

      issue = finding(result, "visible_placeholder_copy")
      assert result.verdict == :fail
      assert issue.status == :fail
      assert issue.severity == :error
      assert result.waiver_count == 0
      assert result.policy_errors != []
    end

    valid_rule_no_error =
      evaluate(scenario("clear_copy"), %{}, %{
        authoritative_records: @authorities,
        waivers: [matching]
      })

    assert valid_rule_no_error.verdict == :pass
    assert valid_rule_no_error.waiver_count == 0
    assert finding(valid_rule_no_error, "visible_placeholder_copy").status == :pass
  end

  test "waiving an early failure does not pass without rendered content evidence" do
    waiver = %{
      rule_id: "declared_component_input",
      scope: {:scenario, "story", "missing_title"},
      reason: "The fixture records this one invalid declaration for diagnostics."
    }

    result = evaluate(scenario("missing_title"), %{}, %{waivers: [waiver]})

    assert result.verdict == :gap
    assert result.markup == nil
    assert result.waiver_count == 1
    assert finding(result, "declared_component_input").status == :waived
    assert finding(result, "declared_component_input").evidence_status == :fail
  end

  test "Draft and Waivers never turn unsupported rendering or missing evidence into a pass" do
    unsupported = scenario("valid") |> put_in([:subject, :kind], :module)

    unsupported_result =
      evaluate(unsupported, %{}, %{
        policy: :draft,
        waivers: [
          %{
            rule_id: "declared_component_input",
            scope: {:scenario, "story", "valid"},
            reason: "This must not waive a detached rendering gap."
          }
        ]
      })

    assert unsupported_result.verdict == :gap
    assert unsupported_result.waiver_count == 0

    missing_authority =
      evaluate(scenario("valid"), %{}, %{
        policy: :draft,
        waivers: [
          %{
            rule_id: "citation_resolution",
            scope: {:scenario, "story", "valid"},
            reason: "This must not waive missing source evidence."
          }
        ]
      })

    assert missing_authority.verdict == :gap
    assert missing_authority.waiver_count == 0
    assert Enum.any?(missing_authority.findings, &(&1.status == :gap))

    crashed =
      evaluate(scenario("crashing"), %{}, %{
        policy: :draft,
        waivers: [
          %{
            rule_id: "declared_component_input",
            scope: {:scenario, "story", "crashing"},
            reason: "This must not waive a Scenario crash."
          }
        ]
      })

    assert crashed.verdict == :gap
    assert crashed.waiver_count == 0
    assert Enum.any?(crashed.findings, &(&1.status == :gap))
  end

  test "HEEx renders without a Scenario data envelope and unavailable subjects remain evidence gaps" do
    heex = evaluate(scenario("compiled"), %{title: "Compiled title"})
    assert heex.verdict == :pass
    assert heex.markup =~ "Compiled title"

    assert Enum.any?(
             heex.findings,
             &(&1.rule_id == "declared_component_input" and &1.status == :not_applicable)
           )

    unsupported = scenario("valid") |> put_in([:subject, :kind], :module)
    unsupported_result = evaluate(unsupported)
    assert unsupported_result.verdict == :gap

    assert Enum.any?(
             unsupported_result.findings,
             &(&1.status == :gap and match?(%Error{type: :unsupported_subject}, &1.error))
           )

    crashed = evaluate(scenario("crashing"))
    assert crashed.verdict == :gap

    assert Enum.any?(
             crashed.findings,
             &(&1.status == :gap and match?(%Error{type: :render_failed}, &1.error))
           )
  end

  describe "avoided word matching" do
    test "counts the word and its regular plural on whole words only" do
      assert Rules.copy_count("<p>Orders and packages</p>", "order") == 1
      assert Rules.copy_count("<p>Orders and packages</p>", "package") == 1
      assert Rules.copy_count("<p>Boxes, boxs</p>", "box") == 1
      assert Rules.copy_count("<p>Hues</p>", "HU") == 0
      assert Rules.copy_count("<p>HUs and one HU</p>", "HU") == 2
      assert Rules.copy_count("<p>Border</p>", "order") == 0
      assert Rules.copy_count("<p>Drop-off</p>", "drop") == 1
    end

    test "counts a phrase split by a newline or an inline tag" do
      assert Rules.copy_count("<p>dispatch\n    order</p>", "dispatch order") == 1
      assert Rules.copy_count("<p>dispatch <strong>order</strong></p>", "dispatch order") == 1
    end

    test "does not glue adjacent elements into one word" do
      markup = "<span>Stop</span><span>run</span>"

      assert Rules.copy_count(markup, "stoprun") == 0
      assert Rules.copy_count(markup, "run") == 1
    end

    test "matches a phrase formed across two elements, which a Waiver is meant to cover" do
      markup = "<h2>Dispatch</h2><p>Order 1</p>"

      assert Rules.copy_count(markup, "dispatch order") == 1
    end

    test "counts readable attributes and no machine values" do
      for name <- ~w(aria-label title placeholder alt value) do
        assert Rules.copy_count(~s(<input #{name}="Order">), "order") == 1, name
        assert Rules.copy_count(~s(<input #{name}='Order'>), "order") == 1, name
      end

      for name <- ~w(data-value phx-value-id data-title xlink:title class) do
        assert Rules.copy_count(~s(<p #{name}="order"></p>), "order") == 0, name
      end

      assert Rules.copy_count(~s(<p>value="order"</p>), "order") == 1
    end

    test "counts value only where the element shows it" do
      for markup <- [
            ~s(<select><option value="order">Shipper</option></select>),
            ~s(<select><option value="order_asc">Newest</option></select>),
            ~s(<button value="order">Assign</button>),
            ~s(<input type="checkbox" value="order">),
            ~s(<input value="order" type='radio'>),
            ~s(<input type=password value="order">),
            ~s(<input type="range" value="order">),
            ~s(<li value="order">First</li>),
            ~s(<input-chip value="order"></input-chip>)
          ] do
        assert Rules.copy_count(markup, "order") == 0, markup
      end

      for markup <- [
            ~s(<input type="text" value="Order">),
            ~s(<input type="submit" value="Order">),
            ~s(<input data-type="radio" value="Order">),
            ~s(<datalist id="kinds"><option value="Order"></option></datalist>),
            ~s(<button title="Order" value="assign">Go</button>),
            ~s(<input type="radio" aria-label="Order" value="assign">)
          ] do
        assert Rules.copy_count(markup, "order") == 1, markup
      end
    end

    test "ignores hidden inputs, script, style and comments but not hidden text" do
      for markup <- [
            ~s(<input type="hidden" name="_csrf_token" value="order">),
            ~s(<input value="order" type=hidden>),
            ~s(<script>const order = 1</script>),
            ~s(<style>.order { }</style>),
            ~s(<!-- order -->)
          ] do
        assert Rules.copy_count(markup, "order") == 0, markup
      end

      assert Rules.copy_count(~s(<input type="text" data-type="hidden" value="order">), "order") ==
               1

      assert Rules.copy_count(~s(<p hidden>order</p>), "order") == 1
    end

    test "reads the copy that follows a comment, script or value naming the other" do
      for markup <- [
            ~s(<!-- the hook <script> lives in app.js --><p>order</p><script>window.x = 1</script>),
            ~s(<!-- <style> --><p>order</p><style>p { }</style>),
            ~s(<script>const opener = "<!--"</script><p>order</p><!-- end -->),
            ~s(<p title="<!--">order</p><!-- end -->)
          ] do
        assert Rules.copy_count(markup, "order") == 1, markup
      end
    end

    test "decodes character references and composes accents before matching" do
      assert Rules.copy_count("<p>dispatch&nbsp;order</p>", "dispatch order") == 1
      assert Rules.copy_count("<p>dispatch&#32;&#x6F;rder</p>", "dispatch order") == 1
      assert Rules.copy_count("<p>&quot;order&quot; &lt;order&gt;</p>", "order") == 2
      assert Rules.copy_count("<p>R&amp;D</p>", "R&D") == 1
      assert Rules.copy_count("<p>&amp;lt;order</p>", "lt") == 1

      decomposed = :unicode.characters_to_nfd_binary("Zurück")

      assert Rules.copy_count("<p>#{decomposed}</p>", "zurück") == 1
    end

    test "matches no word inside a named character reference" do
      for {markup, word} <- [
            {"<button>&times;</button>", "times"},
            {"<p>&copy; 2026</p>", "copy"},
            {"<p>&lsaquo; Back</p>", "lsaquo"},
            {~s(<p title="&hellip;">Wait</p>), "hellip"},
            {"<p>&uml;</p>", "uml"}
          ] do
        assert Rules.copy_count(markup, word) == 0, markup
      end
    end

    test "reads a named letter as the letter, so the word around it is matched" do
      for {markup, word} <- [
            {"<p>Zur&uuml;ck</p>", "zurück"},
            {"<p>&Uuml;bergabe</p>", "übergabe"},
            {"<p>Caf&eacute;</p>", "café"},
            {~s(<input value="Fran&ccedil;ais">), "français"},
            {"<p>Stra&szlig;e</p>", "straße"},
            {"<p>S&oslash;n</p>", "søn"},
            {"<p>Con&shy;signee</p>", "consignee"}
          ] do
        assert Rules.copy_count(markup, word) == 1, markup
      end
    end

    test "treats a canon word as text, never as a pattern" do
      assert Rules.copy_count("<p>a.b</p>", "a.b") == 1
      assert Rules.copy_count("<p>axb</p>", "a.b") == 0
    end
  end

  describe "avoided_word findings" do
    test "names the word, the term and the count, and fails" do
      result = evaluate_words("clear_copy", [term("shipment", ["visible"])])

      assert result.verdict == :fail

      assert %{status: :fail, issue: :avoided_word_gained, message: message} =
               finding(result, "avoided_word")

      assert message =~ ~s(Avoided word "visible" \(term shipment\): found 1, known 0.)
      refute message =~ "Clean"
    end

    test "an exception of one term does not release the word for another term" do
      terms = [
        term("shipment", ["visible"], avoid_exceptions: ["visible"]),
        term("pallet", ["Visible"])
      ]

      assert [%{word: "Visible", terms: ["pallet"]}] = Rules.avoided_words(%{entries: terms})
      assert evaluate_words("clear_copy", terms).verdict == :fail
    end

    test "a word declared by several terms is matched once and names each" do
      terms = [term("shipment", ["visible"]), term("pallet", ["Visible"])]

      assert [%{terms: ["pallet", "shipment"]}] = Rules.avoided_words(%{entries: terms})

      assert %{message: message} = finding(evaluate_words("clear_copy", terms), "avoided_word")
      assert message =~ "terms pallet, shipment"
      assert message =~ "found 1"
    end

    test "a Book without canon or without avoided words gets no finding" do
      assert Rules.avoided_words(nil) == []
      assert Rules.avoided_words(%{entries: [term("shipment", nil)]}) == []

      refute finding(evaluate_words("clear_copy", []), "avoided_word")
    end

    test "a blank or non-string avoid item is a gap that names the term" do
      for item <- ["", "  ", 5, true] do
        result = evaluate_words("clear_copy", [term("shipment", [item])])

        assert result.verdict == :gap, inspect(item)

        assert %{status: :gap, issue: :invalid_avoid_word, message: message} =
                 finding(result, "avoided_word")

        assert message =~ "term shipment"
      end
    end

    test "markup past the evidence limit is a gap" do
      result = evaluate_words("oversize_copy", [term("shipment", ["order"])])

      assert result.verdict == :gap

      assert %{status: :gap, issue: :copy_evidence_too_large} = finding(result, "avoided_word")
    end

    test "a word declared only by Proposal terms warns and does not fail" do
      proposed = term("shipment", ["visible"], status: "proposal")
      result = evaluate_words("clear_copy", [proposed])

      assert result.verdict == :pass

      assert %{status: :warning, severity: :warning, issue: :avoided_word_proposed} =
               finding(result, "avoided_word")

      confirmed = term("pallet", ["visible"])
      assert evaluate_words("clear_copy", [proposed, confirmed]).verdict == :fail
    end

    test "a Story or Scenario Waiver waives the word, and only for its own target" do
      terms = [term("shipment", ["visible"])]

      for scope <- [{:story, "story"}, {:scenario, "story", "clear_copy"}] do
        waiver = %{rule_id: "avoided_word", scope: scope, reason: "Quoted carrier message."}
        result = evaluate_words("clear_copy", terms, %{waivers: [waiver]})

        assert result.verdict == :pass, inspect(scope)
        assert result.waiver_count == 1
        assert %{status: :waived, waiver: ^waiver} = finding(result, "avoided_word")
      end

      other = %{rule_id: "avoided_word", scope: {:scenario, "story", "valid"}, reason: "Other."}

      assert evaluate_words("clear_copy", terms, %{waivers: [other]}).verdict == :fail
    end

    test "known entries are checked even when no term avoids anything" do
      result = evaluate_words("clear_copy", [], %{known_findings: [known("visible", 1)]})

      assert result.verdict == :fail
      assert %{issue: :known_finding_stale} = finding(result, "avoided_word")
    end

    test "Draft turns a stale known finding into a warning" do
      options = %{policy: :draft, known_findings: [known("visible", 2)]}
      result = evaluate_words("clear_copy", [term("shipment", ["visible"])], options)

      assert result.verdict == :pass

      assert %{status: :warning, issue: :known_finding_stale} = finding(result, "avoided_word")
    end

    test "a Proposal-only word holds its known finding to the count" do
      terms = [term("shipment", ["visible", "absent"], status: "proposal")]

      result = evaluate_words("clear_copy", terms, %{known_findings: [known("visible", 1)]})

      assert result.verdict == :pass
      assert %{status: :warning, issue: :known_finding} = finding(result, "avoided_word")

      for stale <- [known("visible", 2), known("absent", 1)] do
        result = evaluate_words("clear_copy", terms, %{known_findings: [stale]})

        assert result.verdict == :fail, inspect(stale)

        assert Enum.any?(
                 result.findings,
                 &match?(%{status: :fail, issue: :known_finding_stale}, &1)
               )
      end
    end

    test "a known entry cannot turn an unrun check into a pass" do
      options = %{known_findings: [known("order", 1)]}
      result = evaluate_words("oversize_copy", [], options)

      assert result.verdict == :gap
      assert %{issue: :copy_evidence_too_large} = finding(result, "avoided_word")
    end
  end

  defp known(word, count), do: %{word: word, count: count, reason: "Known in this fixture."}

  defp term(id, avoid, options \\ []) do
    data = %{"avoid" => avoid, "avoid_exceptions" => options[:avoid_exceptions]}
    %{kind: "term", id: id, status: Keyword.get(options, :status, "assumed"), data: data}
  end

  defp evaluate_words(id, terms, options \\ %{}) do
    words = Rules.avoided_words(%{entries: terms})

    evaluate(
      scenario(id),
      %{},
      Map.merge(%{authoritative_records: @authorities, avoided_words: words}, options)
    )
  end

  defp scenario(id) do
    {:ok, catalog} = Catalog.build(Fablebook.RulesTest.Book)
    Catalog.resolve(catalog, "rules_fixture", "story", id) |> elem(1)
  end

  defp evaluate(entry, globals \\ %{}, options \\ %{}),
    do: Rules.evaluate(entry, globals, options)

  defp finding(result, rule_id),
    do: Enum.find(result.findings, &(&1.rule_id == rule_id))

  defp resolve_citations(citations, records),
    do: Rules.resolve_citations(citations, records)
end
