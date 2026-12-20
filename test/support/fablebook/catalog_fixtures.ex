defmodule Fablebook.CatalogFixtures.Subjects.First do
  @moduledoc false

  use Phoenix.Component

  attr :label, :string, default: "First"
  def render(assigns), do: ~H"<span>{@label}</span>"
end

defmodule Fablebook.CatalogFixtures.Subjects.Second do
  @moduledoc false

  use Phoenix.Component

  attr :label, :string, default: "Second"
  def render(assigns), do: ~H"<span>{@label}</span>"
end

defmodule Fablebook.CatalogFixtures.Subjects.CollisionOne do
  @moduledoc false

  use Phoenix.Component

  attr :label, :string, default: "Collision one"
  def render(assigns), do: ~H"<span>{@label}</span>"
end

defmodule Fablebook.CatalogFixtures.Subjects.CollisionTwo do
  @moduledoc false

  use Phoenix.Component

  attr :label, :string, default: "Collision two"
  def render(assigns), do: ~H"<span>{@label}</span>"
end

defmodule Fablebook.CatalogFixtures.Subjects.Performance do
  @moduledoc false

  use Phoenix.Component

  attr :label, :string, default: "Performance"
  def render(assigns), do: ~H"<span>{@label}</span>"
end

defmodule Fablebook.CatalogFixtures.DiscoveredBook do
  @moduledoc false

  def __fablebook_book__ do
    %{
      id: "catalog_fixture",
      title: "Catalog fixture",
      description: "Compiled namespace discovery fixture.",
      path: "/admin/dev/fablebook",
      otp_app: :fablebook,
      namespace: __MODULE__,
      story_modules: :discover
    }
  end
end

defmodule Fablebook.CatalogFixtures.DiscoveredBook.Journeys.First do
  @moduledoc false
  alias Fablebook.CatalogFixtures.Subjects.First

  use Fablebook.Story,
    subject: &First.render/1,
    tier: :primitive

  @scenario title: "First default", desc: "The first nested Journey's default Scenario."
  def default, do: %{id: "first_default"}
end

defmodule Fablebook.CatalogFixtures.DiscoveredBook.Journeys.Second do
  @moduledoc false
  alias Fablebook.CatalogFixtures.Subjects.Second

  use Fablebook.Story,
    subject: &Second.render/1,
    tier: :primitive

  @scenario title: "Second default", desc: "The second nested Journey's default Scenario."
  def default, do: %{id: "second_default"}
end

defmodule Fablebook.CatalogFixtures.ExplicitBook do
  @moduledoc false

  def __fablebook_book__ do
    %{
      id: "explicit_fixture",
      title: "Explicit fixture",
      description: "A fixed Book module list with content-based membership.",
      path: "/admin/dev/fablebook",
      story_modules: [Fablebook.CatalogFixtures.ExplicitBook.Journeys.First]
    }
  end
end

defmodule Fablebook.CatalogFixtures.ExplicitBook.Journeys.First do
  @moduledoc false
  alias Fablebook.CatalogFixtures.Subjects.First

  use Fablebook.Story,
    subject: &First.render/1,
    tier: :primitive

  @scenario title: "Explicit default", desc: "The explicit Book's default Scenario."
  def default, do: %{id: "explicit_default"}
end

defmodule Fablebook.CatalogFixtures.CollisionBook do
  @moduledoc false

  def __fablebook_book__ do
    %{
      id: "collision_fixture",
      title: "Collision fixture",
      description: "Two compiled Story names normalize to the same route ID.",
      path: "/admin/dev/fablebook",
      otp_app: :fablebook,
      namespace: __MODULE__,
      story_modules: :discover
    }
  end
end

defmodule Fablebook.CatalogFixtures.CollisionBook.FooBar do
  @moduledoc false
  alias Fablebook.CatalogFixtures.Subjects.CollisionOne

  use Fablebook.Story,
    subject: &CollisionOne.render/1,
    tier: :primitive

  @scenario title: "FooBar", desc: "First colliding slug source."
  def show, do: %{id: "http_server"}
end

# This adversarial name must normalize to the same route ID as FooBar.
# credo:disable-for-next-line Credo.Check.Readability.ModuleNames
defmodule Fablebook.CatalogFixtures.CollisionBook.Foo_bar do
  @moduledoc false
  alias Fablebook.CatalogFixtures.Subjects.CollisionTwo

  use Fablebook.Story,
    subject: &CollisionTwo.render/1,
    tier: :primitive

  @scenario title: "Foo_bar", desc: "Second colliding slug source."
  def show, do: %{id: "http_server_alt"}
end

defmodule Fablebook.CatalogFixtures.EmptyBook do
  @moduledoc false

  def __fablebook_book__ do
    %{
      id: "empty_fixture",
      title: "Empty fixture",
      description: "A compiled Book namespace with no Stories.",
      path: "/admin/dev/fablebook",
      otp_app: :fablebook,
      namespace: __MODULE__,
      story_modules: :discover
    }
  end
end

defmodule Fablebook.CatalogFixtures.ExplicitEmptyBook do
  @moduledoc false

  def __fablebook_book__ do
    %{
      id: "explicit_empty_fixture",
      title: "Explicit empty fixture",
      description: "An explicit empty module list remains a valid Book.",
      path: "/admin/dev/fablebook",
      story_modules: []
    }
  end
end

defmodule Fablebook.CatalogFixtures.InvalidBook do
  @moduledoc false

  def __fablebook_book__, do: %{id: "", title: "Invalid", description: "", path: "/"}
end

defmodule Fablebook.CatalogFixtures.ManyBook do
  @moduledoc false

  def __fablebook_book__ do
    %{
      id: "many_fixture",
      title: "Many fixture",
      description: "Three Journeys with three Scenarios each.",
      path: "/admin/dev/fablebook",
      story_modules: [
        Fablebook.CatalogFixtures.ManyBook.Journeys.First,
        Fablebook.CatalogFixtures.ManyBook.Journeys.Second,
        Fablebook.CatalogFixtures.ManyBook.Journeys.Third
      ]
    }
  end
end

defmodule Fablebook.CatalogFixtures.ManyBook.Journeys.First do
  @moduledoc false
  alias Fablebook.CatalogFixtures.Subjects.First

  use Fablebook.Story, subject: &First.render/1, tier: :primitive

  @scenario title: "First A", desc: "The first Journey's A Scenario."
  def first_a, do: %{id: "first_a"}

  @scenario title: "First B", desc: "The first Journey's B Scenario."
  def first_b, do: %{id: "first_b"}

  @scenario title: "First C", desc: "The first Journey's C Scenario."
  def first_c, do: %{id: "first_c"}
end

defmodule Fablebook.CatalogFixtures.ManyBook.Journeys.Second do
  @moduledoc false
  alias Fablebook.CatalogFixtures.Subjects.Second

  use Fablebook.Story, subject: &Second.render/1, tier: :primitive

  @scenario title: "Second A", desc: "The second Journey's A Scenario."
  def second_a, do: %{id: "second_a"}

  @scenario title: "Second B", desc: "The second Journey's B Scenario."
  def second_b, do: %{id: "second_b"}

  @scenario title: "Second C", desc: "The second Journey's C Scenario."
  def second_c, do: %{id: "second_c"}
end

defmodule Fablebook.CatalogFixtures.ManyBook.Journeys.Third do
  @moduledoc false
  alias Fablebook.CatalogFixtures.Subjects.Performance

  use Fablebook.Story, subject: &Performance.render/1, tier: :primitive

  @scenario title: "Third A", desc: "The third Journey's A Scenario."
  def third_a, do: %{id: "third_a"}

  @scenario title: "Third B", desc: "The third Journey's B Scenario."
  def third_b, do: %{id: "third_b"}

  @scenario title: "Third C", desc: "The third Journey's C Scenario."
  def third_c, do: %{id: "third_c"}
end
