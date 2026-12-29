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
end

defmodule Fablebook.TestingRatchetsTest.Cases do
  use ExUnit.Case, register: false
  require Fablebook.Testing

  Fablebook.Testing.generate_tests(Fablebook.TestingRatchetsTest.Book)
end

defmodule Fablebook.TestingRatchetsTest do
  use ExUnit.Case, async: true

  import ExUnit.CaptureIO

  alias Fablebook.Testing
  alias Fablebook.TestingRatchetsTest.{Book, Cases}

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

  defp run(cases, scenario_id) do
    [generated] = Enum.filter(cases.__ex_unit__().tests, &(&1.tags.scenario_id == scenario_id))
    apply(cases, generated.name, [%{}])
  end

  defp word_findings(result), do: Enum.filter(result.findings, &(&1.rule_id == "avoided_word"))
end
