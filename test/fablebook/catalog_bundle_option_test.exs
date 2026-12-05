defmodule Fablebook.CatalogBundleOptionTest do
  use ExUnit.Case, async: true

  alias Fablebook.{Catalog, Error}

  defp build(extra) do
    declaration =
      Map.merge(
        %{
          id: "bundle_option",
          title: "Bundle option",
          description: "A Book for the bundle option table.",
          path: "/admin/dev/fablebook",
          story_modules: []
        },
        extra
      )

    # credo:disable-for-next-line Credo.Check.Warning.UnsafeToAtom
    module = :"Elixir.Fablebook.CatalogBundleOptionTest.Book#{System.unique_integer([:positive])}"

    Module.create(
      module,
      quote(do: def(__fablebook_book__, do: unquote(Macro.escape(declaration)))),
      Macro.Env.location(__ENV__)
    )

    Catalog.build(module)
  end

  test "a Book without the option has no module and no hook" do
    assert {:ok, %{book: %{bundle: %{module: nil, redact: nil}}}} = build(%{})
  end

  test "valid shapes are carried unchanged" do
    cases = [
      {[module: Fablebook.Bundle], %{module: Fablebook.Bundle, redact: nil}},
      {[redact: {Fablebook.Bundle, :redact}],
       %{module: nil, redact: {Fablebook.Bundle, :redact}}},
      {[module: Fablebook.Bundle, redact: {Fablebook.Error, :redact}],
       %{module: Fablebook.Bundle, redact: {Fablebook.Error, :redact}}},
      {%{module: Fablebook.Bundle}, %{module: Fablebook.Bundle, redact: nil}},
      {[], %{module: nil, redact: nil}}
    ]

    for {option, expected} <- cases do
      assert {:ok, %{book: %{bundle: ^expected}}} = build(%{bundle: option}),
             "#{inspect(option)} should be accepted"
    end
  end

  test "the module and hook are not looked up when the catalog is built" do
    assert {:ok, %{book: %{bundle: %{module: Fablebook.NoSuchBundle}}}} =
             build(%{
               bundle: [module: Fablebook.NoSuchBundle, redact: {Fablebook.NoSuchHook, :redact}]
             })
  end

  test "any other shape is the closed invalid attrs error (mutant: accept unknown keys)" do
    wrong = [
      [module: nil],
      [module: "Fablebook.Bundle"],
      [module: true],
      [redact: :hook],
      [redact: {Fablebook.Bundle, "redact"}],
      [redact: {Fablebook.Bundle, :redact, 2}],
      [redact: {nil, :redact}],
      [module: Fablebook.Bundle, module: Fablebook.Error],
      [other: 1],
      [:module],
      %{"module" => Fablebook.Bundle},
      :bundle,
      "bundle"
    ]

    for option <- wrong do
      assert {:error, %Error{type: :invalid_attrs}} = build(%{bundle: option}),
             "#{inspect(option)} should be refused"
    end
  end
end
