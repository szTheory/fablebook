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

  @scenario title: "No visible placeholder", desc: "Hidden and authored values stay distinct."
  def clear_copy, do: data(%{title: "Clean visible copy", tone: "calm"})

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
