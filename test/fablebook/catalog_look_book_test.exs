defmodule Fablebook.CatalogLookBookTest do
  use ExUnit.Case, async: true

  alias Fablebook.{Catalog, Error}

  @plate {"Empty state", "dispatch_board", "board_empty", Fablebook.Render}

  defp build(extra) do
    declaration =
      Map.merge(
        %{
          id: "look_book_option",
          title: "Look book option",
          description: "A Book for the look book option table.",
          path: "/admin/dev/fablebook",
          story_modules: []
        },
        extra
      )

    # credo:disable-for-next-line Credo.Check.Warning.UnsafeToAtom
    module = :"Elixir.Fablebook.CatalogLookBookTest.Book#{System.unique_integer([:positive])}"

    Module.create(
      module,
      quote(do: def(__fablebook_book__, do: unquote(Macro.escape(declaration)))),
      Macro.Env.location(__ENV__)
    )

    Catalog.build(module)
  end

  test "a Book without the option has an empty look book" do
    assert {:ok, %{book: %{look_book: []}}} = build(%{})
  end

  test "a well-formed list is carried unchanged" do
    plates = [@plate, {"Loading", "dispatch_board", "board_loading", Fablebook.Error}]

    assert {:ok, %{book: %{look_book: ^plates}}} = build(%{look_book: plates})
    assert {:ok, %{book: %{look_book: []}}} = build(%{look_book: []})
  end

  test "the other Design system options are carried, and a wrong shape is refused" do
    assert {:ok, %{book: %{signal_note: nil, type_samples: %{}}}} = build(%{})

    declared = %{signal_note: "Blue marks.", type_samples: %{"typography.body" => "Freight yard"}}
    assert {:ok, %{book: book}} = build(declared)
    assert Map.take(book, [:signal_note, :type_samples]) == declared

    for wrong <- [
          %{signal_note: ""},
          %{signal_note: :blue},
          %{type_samples: []},
          %{type_samples: %{"typography.body" => 1}}
        ] do
      [option] = Map.keys(wrong)

      assert {:error, %Error{type: :invalid_attrs, details: %{option: ^option}}} = build(wrong),
             "#{inspect(wrong)} should be refused"
    end
  end

  test "any other shape is the closed invalid attrs error (mutant: skip the entry check)" do
    wrong = [
      nil,
      %{},
      "look_book",
      @plate,
      [:plate],
      [{"Empty state", "dispatch_board", "board_empty"}],
      [{"", "dispatch_board", "board_empty", Fablebook.Render}],
      [{"Empty state", :dispatch_board, "board_empty", Fablebook.Render}],
      [{"Empty state", "dispatch_board", "", Fablebook.Render}],
      [{"Empty state", "dispatch_board", "board_empty", "Fablebook.Render"}],
      [{"Empty state", "dispatch_board", "board_empty", nil}],
      [{"Empty state", "dispatch_board", "board_empty", true}],
      [@plate, {"Loading", "dispatch_board", "board_loading", nil}]
    ]

    for option <- wrong do
      assert {:error, %Error{type: :invalid_attrs, message: message}} =
               build(%{look_book: option}),
             "#{inspect(option)} should be refused"

      assert message =~ "look_book:"
    end
  end
end
