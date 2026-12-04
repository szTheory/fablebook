defmodule Fablebook.TestingTest.Subject do
  @moduledoc false

  use Phoenix.Component

  attr :label, :string, default: "Default label"
  slot :footer, required: false

  def render(assigns) do
    Process.put(:generated_subject_invoked, true)
    ~H"<span>{@label}</span>"
  end
end

defmodule Fablebook.TestingTest.GeneratedBook do
  @moduledoc false

  def __fablebook_book__ do
    %{
      id: "generated_fixture",
      title: "Generated fixture",
      description: "Two compiled Stories with the same local Scenario ID.",
      path: "/admin/dev/fablebook",
      story_modules: [
        Fablebook.TestingTest.GeneratedBook.Beta,
        Fablebook.TestingTest.GeneratedBook.Alpha
      ]
    }
  end
end

defmodule Fablebook.TestingTest.GeneratedBook.Alpha do
  @moduledoc false

  alias Fablebook.TestingTest.Subject

  use Fablebook.Story,
    subject: &Subject.render/1,
    tier: :primitive

  @scenario title: "Alpha default", desc: "Alpha has a real authored situation."
  def default do
    Process.put(:generated_scenario_invoked, true)
    %{attrs: %{label: "Alpha"}}
  end
end

defmodule Fablebook.TestingTest.GeneratedBook.Beta do
  @moduledoc false

  alias Fablebook.TestingTest.Subject

  use Fablebook.Story,
    subject: &Subject.render/1,
    tier: :primitive

  @scenario title: "Beta default", desc: "Beta has a different authored situation."
  def default do
    Process.put(:generated_scenario_invoked, true)
    %{attrs: %{label: "Beta"}}
  end
end

defmodule Fablebook.TestingTest.BoundaryBook do
  @moduledoc false

  def __fablebook_book__ do
    %{
      id: "boundary_fixture",
      title: "Boundary fixture",
      description: "Compiled negative controls for the Scenario rule boundary.",
      path: "/admin/dev/fablebook",
      story_modules: [Fablebook.TestingTest.BoundaryBook.Boundary]
    }
  end
end

defmodule Fablebook.TestingTest.BoundaryBook.Boundary do
  @moduledoc false

  alias Fablebook.TestingTest.Subject

  use Fablebook.Story,
    subject: &Subject.render/1,
    tier: :primitive

  @scenario title: "Invalid attrs", desc: "This Scenario declares an unknown component attr."
  def invalid_attrs do
    Process.put(:generated_scenario_invoked, true)
    %{attrs: %{unknown: "Not declared"}}
  end

  @scenario title: "Invalid slot", desc: "This Scenario declares an unknown component slot."
  def invalid_slots do
    Process.put(:generated_scenario_invoked, true)
    %{attrs: %{label: "Boundary"}, slots: %{unknown: ["Not declared"]}}
  end

  @scenario title: "Broken citation",
            desc: "This Scenario cites a missing authoritative persona.",
            persona: "missing-persona"
  def broken_citation do
    Process.put(:generated_scenario_invoked, true)
    %{attrs: %{label: "Boundary"}}
  end
end

defmodule Fablebook.TestingTest.GeneratedCases do
  @moduledoc false

  use ExUnit.Case, async: true
  require Fablebook.Testing

  Fablebook.Testing.generate_tests(Fablebook.TestingTest.GeneratedBook)
end

defmodule Fablebook.TestingTest do
  use ExUnit.Case, async: true

  alias Fablebook.{Catalog, Testing}
  alias Fablebook.TestingTest.GeneratedCases

  @tag :scenario_cases
  test "scenario cases include each full identity and relative source" do
    assert Code.ensure_loaded?(Testing) and function_exported?(Testing, :scenario_cases, 2)

    assert {:ok, cases} =
             Testing.scenario_cases(Fablebook.TestingTest.GeneratedBook,
               source_root: File.cwd!()
             )

    assert Enum.map(cases, &{&1.book_id, &1.story_id, &1.scenario_id}) == [
             {"generated_fixture", "alpha", "default"},
             {"generated_fixture", "beta", "default"}
           ]

    assert Enum.all?(cases, &(&1.source.file == "test/fablebook/testing_test.exs"))
    assert Enum.all?(cases, &(is_integer(&1.source.line) and &1.source.line > 0))
  end

  @tag :generate_tests
  test "generate_tests is available as an ExUnit registration macro" do
    assert Code.ensure_loaded?(Testing) and
             Enum.any?(Testing.__info__(:macros), fn
               {:generate_tests, arity} when arity in [1, 2] -> true
               _ -> false
             end)

    generated =
      GeneratedCases.__ex_unit__().tests
      |> Enum.filter(&Map.has_key?(&1.tags, :scenario_id))

    assert Enum.map(generated, fn test ->
             {test.tags.book_id, test.tags.story_id, test.tags.scenario_id, test.tags.source_file}
           end) == [
             {"generated_fixture", "alpha", "default", "test/fablebook/testing_test.exs"},
             {"generated_fixture", "beta", "default", "test/fablebook/testing_test.exs"}
           ]

    assert Enum.all?(generated, &(is_integer(&1.tags.source_line) and &1.tags.source_line > 0))
  end

  @tag :mount_scenario
  test "mount_scenario is available as a test-call-site macro" do
    assert Enum.any?(Testing.__info__(:macros), fn
             {:mount_scenario, 2} -> true
             _ -> false
           end)
  end

  @tag :scenario_check
  test "scenario checks retain the earliest rule boundary and do not invoke a blank Scenario" do
    assert Code.ensure_loaded?(Testing) and function_exported?(Testing, :check_scenario, 2)
    {:ok, catalog} = Catalog.build(Fablebook.TestingTest.GeneratedBook)
    {:ok, entry} = Catalog.resolve(catalog, "generated_fixture", "alpha", "default")
    Process.put(:generated_scenario_invoked, false)
    Process.delete(:generated_subject_invoked)

    result = Testing.check_scenario(Map.put(entry, :description, "  "), %{})

    assert result.verdict == :fail

    assert Enum.any?(
             result.findings,
             &(&1.rule_id == "required_situation" and &1.status == :fail)
           )

    refute Process.get(:generated_scenario_invoked)
    refute Process.get(:generated_subject_invoked)
  end

  @tag :scenario_boundaries
  test "invalid attrs, slots and citations stop before subject rendering" do
    for {scenario_id, expected_issue} <- [
          {"invalid_attrs", {:unknown_attribute, :unknown}},
          {"invalid_slots", {:unknown_slot, :unknown}}
        ] do
      Process.put(:generated_scenario_invoked, false)
      Process.delete(:generated_subject_invoked)

      result =
        Testing.check_scenario(
          {Fablebook.TestingTest.BoundaryBook, "boundary", scenario_id},
          %{}
        )

      assert result.identity.scenario_id == scenario_id

      assert result.verdict == :fail, inspect({scenario_id, result})

      assert Enum.any?(result.findings, fn finding ->
               finding.rule_id == "declared_component_input" and
                 finding.status == :fail and finding.issue == expected_issue
             end)

      refute Process.get(:generated_subject_invoked)
    end

    Process.put(:generated_scenario_invoked, false)
    Process.delete(:generated_subject_invoked)

    result =
      Testing.check_scenario(
        {Fablebook.TestingTest.BoundaryBook, "boundary", "broken_citation"},
        %{authoritative_records: %{persona: %{}}}
      )

    assert result.verdict == :fail

    assert Enum.any?(result.findings, fn finding ->
             finding.rule_id == "citation_resolution" and finding.status == :fail
           end)

    refute Process.get(:generated_subject_invoked)
  end
end
