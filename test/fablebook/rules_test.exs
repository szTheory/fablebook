defmodule Fablebook.RulesTest.Subject do
  @moduledoc false

  use Phoenix.Component

  attr :title, :string, required: true
  attr :tone, :string, values: ["calm", "urgent"], default: "calm"

  slot :choice do
    attr :label, :string, required: true
  end

  def render(assigns) do
    Process.put(:rules_subject_invoked, true)

    ~H"""
    <section aria-label="Lorem ipsum attribute">
      <script>const note = "Lorem ipsum hidden";</script>
      <style>.copy::after { content: "Lorem ipsum hidden"; }</style>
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

  use Phoenix.Component

  use Fablebook.Story,
    subject: &Fablebook.RulesTest.Subject.render/1,
    tier: :screen

  @scenario title: "Valid declaration",
            desc: "A source-backed Scenario has a real situation.",
            persona: "ops-lead",
            job: "JOB-01",
            twin: "fr-dispatch"
  def valid, do: data(%{title: "Résumé", tone: "calm"})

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

  alias Fablebook.{Catalog, Error}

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
    assert [%{rule_id: "required_situation", status: :fail}] = result.findings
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
    do: apply(Fablebook.Rules, :evaluate, [entry, globals, options])

  defp resolve_citations(citations, records),
    do: apply(Fablebook.Rules, :resolve_citations, [citations, records])
end
