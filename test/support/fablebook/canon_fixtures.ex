defmodule Fablebook.CanonFixtures.Book do
  @moduledoc false

  def __fablebook_book__ do
    %{
      id: "canon_fixture",
      title: "Canon fixture",
      description: "A compiled Book with a checked-in brand and product canon.",
      path: "/admin/dev/fablebook",
      story_modules: [],
      canon: [brand: "test/fixtures/canon/brand", product: "test/fixtures/canon/product"]
    }
  end
end

defmodule Fablebook.CanonFixtures.CanonlessBook do
  @moduledoc false

  def __fablebook_book__ do
    %{
      id: "canonless_fixture",
      title: "Canonless fixture",
      description: "A compiled Book with no canon declaration.",
      path: "/admin/dev/fablebook",
      story_modules: []
    }
  end
end
