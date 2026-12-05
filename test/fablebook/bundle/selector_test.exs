defmodule Fablebook.Bundle.SelectorTest do
  use ExUnit.Case, async: false
  use ExUnitProperties

  alias Fablebook.Bundle.Selector
  alias Fablebook.BundleFixtures.{HookedBook, RootBook}
  alias Fablebook.Error

  @prefix "Unsupported Scenario selector"

  describe "parse/1" do
    test "the first segment is the Book, the last the Scenario, the middle the Story" do
      assert Selector.parse("book/story/scenario") == {:ok, {"book", "story", "scenario"}}

      assert Selector.parse("book/journeys/first/scenario") ==
               {:ok, {"book", "journeys/first", "scenario"}}

      assert Selector.parse("a/b/c/d/e") == {:ok, {"a", "b/c/d", "e"}}
    end

    test "fewer than three segments or an empty segment is refused (mutant: accept two segments)" do
      for selector <- [
            "",
            "book",
            "book/scenario",
            "/story/scenario",
            "book//scenario",
            "book/story/",
            "a/b//c",
            "//",
            nil,
            :atom,
            3
          ] do
        assert {:error, %Error{type: :invalid_attrs, message: message}} = Selector.parse(selector)
        assert String.starts_with?(message, @prefix)
      end
    end
  end

  describe "resolve/2" do
    test "resolves a Scenario whose Story id contains a slash" do
      assert {:ok, resolved} =
               Selector.resolve([RootBook], {"bundle_fixture", "journeys/badge", "ready"})

      assert resolved.book_module == RootBook
      assert resolved.entry.id == "ready"
      assert resolved.entry.story_id == "journeys/badge"

      assert resolved.ids == %{
               "book" => "bundle_fixture",
               "story" => "journeys/badge",
               "scenario" => "ready"
             }

      assert resolved.book.id == "bundle_fixture"
    end

    test "an unknown Book, Story or Scenario is a typed error with the same prefix" do
      for selector <- [
            {"missing", "journeys/badge", "ready"},
            {"bundle_fixture", "missing", "ready"},
            {"bundle_fixture", "journeys/badge", "missing"},
            {"bundle_fixture", "journeys", "badge/ready"}
          ] do
        assert {:error, %Error{type: :scenario_not_found, message: message}} =
                 Selector.resolve([RootBook, HookedBook], selector)

        assert String.starts_with?(message, @prefix)
      end
    end

    test "modules that are not Books are ignored" do
      assert {:error, %Error{type: :scenario_not_found}} =
               Selector.resolve(
                 [String, Enum, :not_loaded_here],
                 {"bundle_fixture", "journeys/badge", "ready"}
               )
    end

    test "an ambiguous Book id is refused (mutant: take the first match)" do
      assert {:error, %Error{type: :invalid_attrs, message: message}} =
               Selector.resolve(
                 [RootBook, RootBook],
                 {"bundle_fixture", "journeys/badge", "ready"}
               )

      assert message =~ "ambiguous"
    end

    test "the resolved Book carries the validated bundle option" do
      assert {:ok, %{book: %{bundle: bundle}}} =
               Selector.resolve([HookedBook], {"bundle_fixture_hooked", "badge", "marked"})

      assert bundle == %{module: nil, redact: {Fablebook.BundleFixtures.Redaction, :redact}}
    end
  end

  property "no selector string becomes an atom (ADR 0004; mutant: String.to_atom a segment)" do
    segment = map(string(:alphanumeric, min_length: 1, max_length: 12), &("zzselector" <> &1))
    selector = map(list_of(segment, min_length: 1, max_length: 6), &Enum.join(&1, "/"))

    {:ok, _} = Selector.resolve([RootBook], {"bundle_fixture", "journeys/badge", "ready"})
    :ok = warm_up()

    check all(selector <- selector, max_runs: 100) do
      before = :erlang.system_info(:atom_count)

      with {:ok, parsed} <- Selector.parse(selector) do
        assert {:error, _error} = Selector.resolve([RootBook], parsed)
      end

      assert :erlang.system_info(:atom_count) == before

      for part <- String.split(selector, "/") do
        assert_raise ArgumentError, fn -> String.to_existing_atom(part) end
      end
    end
  end

  defp warm_up do
    Selector.parse("a/b/c")
    Selector.resolve([RootBook], {"x", "y", "z"})
    Selector.parse("x")
    :ok
  end
end
