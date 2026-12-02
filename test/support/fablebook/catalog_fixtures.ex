defmodule Fablebook.CatalogFixtures.Subjects.First do
  use Phoenix.Component

  attr :label, :string, default: "First"
  def render(assigns), do: ~H"<span>{@label}</span>"
end

defmodule Fablebook.CatalogFixtures.Subjects.Second do
  use Phoenix.Component

  attr :label, :string, default: "Second"
  def render(assigns), do: ~H"<span>{@label}</span>"
end

defmodule Fablebook.CatalogFixtures.Subjects.CollisionOne do
  use Phoenix.Component

  attr :label, :string, default: "Collision one"
  def render(assigns), do: ~H"<span>{@label}</span>"
end

defmodule Fablebook.CatalogFixtures.Subjects.CollisionTwo do
  use Phoenix.Component

  attr :label, :string, default: "Collision two"
  def render(assigns), do: ~H"<span>{@label}</span>"
end

defmodule Fablebook.CatalogFixtures.Subjects.Performance do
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
  use Fablebook.Story,
    subject: &Fablebook.CatalogFixtures.Subjects.First.render/1,
    tier: :primitive

  @scenario title: "First default", desc: "The first nested Journey's default Scenario."
  def default, do: %{id: "first_default"}
end

defmodule Fablebook.CatalogFixtures.DiscoveredBook.Journeys.Second do
  @moduledoc false
  use Fablebook.Story,
    subject: &Fablebook.CatalogFixtures.Subjects.Second.render/1,
    tier: :primitive

  @scenario title: "Second default", desc: "The second nested Journey's default Scenario."
  def default, do: %{id: "second_default"}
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
  use Fablebook.Story,
    subject: &Fablebook.CatalogFixtures.Subjects.CollisionOne.render/1,
    tier: :primitive

  @scenario title: "FooBar", desc: "First colliding slug source."
  def show, do: %{id: "http_server"}
end

defmodule Fablebook.CatalogFixtures.CollisionBook.Foo_bar do
  @moduledoc false
  use Fablebook.Story,
    subject: &Fablebook.CatalogFixtures.Subjects.CollisionTwo.render/1,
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
