ratchet_canon = Path.join(File.cwd!(), "_build/ratchet_canon")
File.rm_rf!(ratchet_canon)
File.mkdir_p!(ratchet_canon)
File.cp_r!("test/fixtures/canon", Path.join(ratchet_canon, "canon"))

shipment = Path.join(ratchet_canon, "canon/brand/glossary/shipment.md")

File.write!(
  shipment,
  shipment
  |> File.read!()
  |> String.replace(~s(reviewed: "2026-12-20"\n), """
  reviewed: "2026-12-20"
  avoid: [order, package, load]
  avoid_exceptions: [load]
  """)
)

defmodule Fablebook.TestingRatchetsTest.Subject do
  @moduledoc false

  use Phoenix.Component

  attr :text, :string, required: true
  def render(assigns), do: ~H"<p>{@text}</p>"
end

defmodule Fablebook.TestingRatchetsTest.Book do
  @moduledoc false

  def __fablebook_book__ do
    %{
      id: "ratchet_fixture",
      title: "Ratchet fixture",
      description: "A canon-backed Book whose glossary declares avoided words.",
      path: "/admin/dev/fablebook",
      story_modules: [Fablebook.TestingRatchetsTest.Book.Notice],
      canon: [
        brand: "_build/ratchet_canon/canon/brand",
        product: "_build/ratchet_canon/canon/product"
      ]
    }
  end
end

defmodule Fablebook.TestingRatchetsTest.Book.Notice do
  @moduledoc false

  alias Fablebook.TestingRatchetsTest.Subject

  use Fablebook.Story, subject: &Subject.render/1, tier: :pattern

  @scenario title: "Clean", desc: "The notice uses the term's wording."
  def clean, do: %{attrs: %{text: "Shipment LGX-0417 is waiting at the dock."}}

  @scenario title: "Dirty", desc: "The notice uses an avoided word."
  def dirty, do: %{attrs: %{text: "Your order is waiting at the dock."}}

  @scenario title: "Twice", desc: "The notice uses an avoided word twice."
  def twice, do: %{attrs: %{text: "Your order joins the other orders."}}

  @scenario title: "Thrice", desc: "The notice uses an avoided word three times."
  def thrice, do: %{attrs: %{text: "Order by order, every order waits."}}
end

defmodule Fablebook.TestingRatchetsTest.Cases do
  use ExUnit.Case, register: false
  require Fablebook.Testing

  Fablebook.Testing.generate_tests(Fablebook.TestingRatchetsTest.Book)
end

defmodule Fablebook.TestingRatchetsTest.KnownCases do
  use ExUnit.Case, register: false
  require Fablebook.Testing

  Fablebook.Testing.generate_tests(Fablebook.TestingRatchetsTest.Book,
    known_findings: [
      %{story: "notice", scenario: "twice", word: "Order", count: 2, reason: "Carrier quote."},
      %{story: "notice", scenario: "thrice", word: "order", count: 2, reason: "Carrier quote."},
      %{story: "notice", scenario: "dirty", word: "order", count: 2, reason: "Carrier quote."},
      %{story: "notice", scenario: "clean", word: "order", count: 1, reason: "Carrier quote."}
    ]
  )
end

defmodule Fablebook.TestingRatchetsTest do
  use ExUnit.Case, async: true

  require Fablebook.Testing

  import ExUnit.CaptureIO

  alias Fablebook.Testing
  alias Fablebook.TestingRatchetsTest.{Book, Cases, KnownCases}

  @entry %{story: "notice", scenario: "dirty", word: "order", count: 1, reason: "Carrier quote."}

  describe "a canon word in rendered copy" do
    test "fails the generated Scenario test, naming the word, the term and the count" do
      {error, _output} =
        with_io(fn -> assert_raise ExUnit.AssertionError, fn -> run(Cases, "dirty") end end)

      assert error.message =~ ~s(Avoided word "order" \(term shipment\): found 1, known 0.)
      assert error.message =~ "Waiver for avoided_word"
      refute error.message =~ "waiting at the dock"
    end

    test "leaves a clean Scenario passing with one passing finding" do
      assert capture_io(fn -> run(Cases, "clean") end) == ""

      result = Testing.check_scenario({Book, "notice", "clean"}, %{})

      assert result.verdict == :pass
      assert [%{status: :pass}] = word_findings(result)
    end

    test "cannot be switched off by a caller value" do
      result = Testing.check_scenario({Book, "notice", "dirty"}, %{avoided_words: []})

      assert result.verdict == :fail
    end
  end

  describe "known findings" do
    test "an exact match passes with a warning that prints the reason" do
      output = capture_io(fn -> run(KnownCases, "twice") end)

      assert output =~ "avoided_word [warning]"
      assert output =~ ~s(found 2, known 2. Reason: Carrier quote.)
    end

    test "more hits than known fail" do
      message = failure(KnownCases, "thrice")

      assert message =~ ~s(found 3, known 2.)
      assert message =~ "in place of its known_findings: entry"
      refute message =~ "every order waits"
    end

    test "fewer hits than known fail and name the count to lower it to" do
      assert failure(KnownCases, "dirty") =~
               "found 1, known 2. Lower the count of its known_findings: entry to 1"
    end

    test "no hits fail and say to remove the entry" do
      assert failure(KnownCases, "clean") =~
               "found 0, known 1. Remove its known_findings: entry"
    end

    test "an entry for a word no term avoids is stale" do
      entry = %{word: "dock", count: 1, reason: "Carrier quote."}
      result = Testing.check_scenario({Book, "notice", "clean"}, %{known_findings: [entry]})

      assert result.verdict == :fail

      assert [%{status: :fail, issue: :known_finding_stale, message: message}] =
               word_findings(result)

      assert message =~ ~s("dock" is in known_findings: but no canon term avoids it)
    end

    test "a well-formed list compiles beside Waivers for other rules and Scenarios" do
      waivers = [
        %{rule_id: "avoided_word", scope: {:scenario, "notice", "twice"}, reason: "Quote."},
        %{rule_id: "visible_placeholder_copy", scope: {:story, "notice"}, reason: "Quote."}
      ]

      assert {:__block__, _, [_ | _]} = expand(known_findings: [@entry], waivers: waivers)
    end

    test "a malformed, repeated or unknown entry does not compile" do
      for {problem, known_findings} <- [
            {"must be a list", %{}},
            {"exactly the keys", [Map.delete(@entry, :reason)]},
            {"exactly the keys", [Map.put(@entry, :extra, "x")]},
            {"exactly the keys", ["order"]},
            {"nonblank", [%{@entry | story: " "}]},
            {"nonblank", [%{@entry | scenario: ""}]},
            {"nonblank", [%{@entry | word: " "}]},
            {"nonblank", [%{@entry | reason: ""}]},
            {"positive integer", [%{@entry | count: 0}]},
            {"positive integer", [%{@entry | count: -1}]},
            {"positive integer", [%{@entry | count: "1"}]},
            {"positive integer", [%{@entry | count: 1.0}]},
            {"repeats", [@entry, %{@entry | word: "ORDER", count: 2}]},
            {"no compiled Scenario", [%{@entry | scenario: "gone"}]},
            {"no compiled Scenario", [%{@entry | story: "gone"}]}
          ] do
        assert_raise CompileError, ~r/#{problem}/, fn ->
          expand(known_findings: known_findings)
        end
      end
    end

    test "an entry under an avoided_word Waiver does not compile, whatever the scope" do
      for scope <- [{:story, "notice"}, {:scenario, "notice", "dirty"}] do
        waiver = %{rule_id: "avoided_word", scope: scope, reason: "Quote."}

        assert_raise CompileError, ~r/Waiver would hide/, fn ->
          expand(known_findings: [@entry], waivers: [waiver])
        end
      end
    end

    test "the word list comes from the canon, not from an option" do
      assert_raise CompileError, ~r/avoided_words: is not an option/, fn ->
        expand(avoided_words: [])
      end
    end
  end

  defp expand(options) do
    Macro.expand_once(
      quote do
        Fablebook.Testing.generate_tests(
          Fablebook.TestingRatchetsTest.Book,
          unquote(Macro.escape(options))
        )
      end,
      __ENV__
    )
  end

  defp failure(cases, scenario_id) do
    {error, _output} =
      with_io(fn -> assert_raise ExUnit.AssertionError, fn -> run(cases, scenario_id) end end)

    error.message
  end

  defp run(cases, scenario_id) do
    [generated] = Enum.filter(cases.__ex_unit__().tests, &(&1.tags.scenario_id == scenario_id))
    apply(cases, generated.name, [%{}])
  end

  defp word_findings(result), do: Enum.filter(result.findings, &(&1.rule_id == "avoided_word"))
end
