defmodule Fablebook.CanonFixtures do
  @moduledoc false

  def book(id, canon) do
    %{
      id: id,
      title: "Canon fixture",
      description: "A compiled Book with a declared canon.",
      path: "/admin/dev/fablebook",
      story_modules: [],
      canon: canon
    }
  end
end

defmodule Fablebook.CanonFixtures.JourneySubject do
  @moduledoc false

  use Phoenix.Component

  attr :label, :string, default: "Fixture step"
  def render(assigns), do: ~H"<span>{@label}</span>"
end

defmodule Fablebook.CanonFixtures.Book do
  @moduledoc false

  def __fablebook_book__ do
    Fablebook.CanonFixtures.book("canon_fixture",
      brand: "test/fixtures/tmp_canon_journey/brand",
      product: "test/fixtures/tmp_canon_journey/product"
    )
    |> Map.put(:story_modules, [Fablebook.CanonFixtures.Book.JourneyFixture])
  end
end

defmodule Fablebook.CanonFixtures.Book.JourneyFixture do
  @moduledoc false

  alias Fablebook.CanonFixtures.JourneySubject

  use Fablebook.Story,
    subject: &JourneySubject.render/1,
    tier: :primitive

  @scenario title: "Fixture step",
            desc: "The fixture journey's one resolvable Scenario.",
            persona: "persona-dispatcher",
            job: "job-dispatcher"
  def fixture_step, do: %{attrs: %{label: "Fixture step"}}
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

defmodule Fablebook.CanonFixtures.MalformedBook do
  @moduledoc false

  def __fablebook_book__ do
    Fablebook.CanonFixtures.book("malformed_fixture",
      brand: "test/fixtures/tmp_canon_malformed/brand",
      product: "test/fixtures/tmp_canon_malformed/product"
    )
  end
end

defmodule Fablebook.CanonFixtures.MembershipBook do
  @moduledoc false

  def __fablebook_book__ do
    Fablebook.CanonFixtures.book("membership_fixture",
      brand: "test/fixtures/tmp_canon_membership/canon/brand",
      product: "test/fixtures/tmp_canon_membership/canon/product"
    )
  end
end

defmodule Fablebook.CanonFixtures.ListCanonBook do
  @moduledoc false

  def __fablebook_book__ do
    Fablebook.CanonFixtures.book("list_fixture",
      brand: "test/fixtures/tmp_canon_list/brand",
      product: "test/fixtures/tmp_canon_list/product"
    )
  end
end

defmodule Fablebook.CanonFixtures.AbsoluteCanonBook do
  @moduledoc false

  def __fablebook_book__ do
    Fablebook.CanonFixtures.book("absolute_fixture", brand: "/etc", product: "x")
  end
end

defmodule Fablebook.CanonFixtures.ParentCanonBook do
  @moduledoc false

  def __fablebook_book__ do
    Fablebook.CanonFixtures.book("parent_fixture", brand: "../x", product: "x")
  end
end

defmodule Fablebook.CanonFixtures.CurrentCanonBook do
  @moduledoc false

  def __fablebook_book__ do
    Fablebook.CanonFixtures.book("current_fixture", brand: "a/./b", product: "x")
  end
end

defmodule Fablebook.CanonFixtures.NulCanonBook do
  @moduledoc false

  def __fablebook_book__ do
    Fablebook.CanonFixtures.book("nul_fixture", brand: "a" <> <<0>> <> "b", product: "x")
  end
end

defmodule Fablebook.CanonFixtures.TildeCanonBook do
  @moduledoc false

  def __fablebook_book__ do
    Fablebook.CanonFixtures.book("tilde_fixture", brand: "~/x", product: "~/y")
  end
end

defmodule Fablebook.CanonFixtures.NonBinaryCanonBook do
  @moduledoc false

  def __fablebook_book__ do
    Fablebook.CanonFixtures.book("non_binary_fixture", brand: 1, product: "x")
  end
end
