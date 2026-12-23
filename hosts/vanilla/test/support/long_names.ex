defmodule VanillaWeb.LongNamesBook do
  @moduledoc false

  def __fablebook_book__ do
    %{
      id: "long_names",
      title:
        "A Book title that is deliberately long enough to wrap inside a narrow sidebar without widening the page",
      description: "Long names prove the sidebar wraps rather than truncating.",
      path: "/dev/fablebook-long",
      canon: [
        brand: "test/fixtures/long_names_canon/brand",
        product: "test/fixtures/long_names_canon/product"
      ],
      story_modules: [VanillaWeb.LongNamesBook.AJourneyWithAnExtraordinarilyLongNameThatMustWrap],
      components: [
        %{
          id: "an_extremely_long_component_name_that_must_wrap_inside_the_sidebar",
          subject: %{
            module: VanillaWeb.LongNamesBook.Components,
            function: :long_component,
            arity: 1
          },
          tier: :screen,
          section: "Long component section"
        }
      ]
    }
  end
end

defmodule VanillaWeb.LongNamesBook.Components do
  @moduledoc false

  use Phoenix.Component

  attr :label, :string, default: "Long component"
  def long_component(assigns), do: ~H"<span>{@label}</span>"

  attr :label, :string, default: "Long story"
  def long_story(assigns), do: ~H"<p>{@label}</p>"
end

defmodule VanillaWeb.LongNamesBook.AJourneyWithAnExtraordinarilyLongNameThatMustWrap do
  @moduledoc false

  use Fablebook.Story,
    subject: &VanillaWeb.LongNamesBook.Components.long_story/1,
    tier: :screen

  @scenario title:
              "A Scenario title that is deliberately long enough to wrap inside the sidebar and the overview without truncating or widening the page",
            desc: "A long Scenario name.",
            persona: "persona-driver",
            job: "job-driver"
  def default, do: %{attrs: %{label: "Long component"}}

  @scenario title:
              "Start with a title that is deliberately long enough to wrap across the Journey step heading",
            desc: "The title-only header.",
            persona: "persona-driver",
            job: "job-driver"
  def title_only, do: %{attrs: %{label: "Long component"}}

  @scenario title:
              "Add a subtitle that is deliberately long enough to wrap across the Journey step heading",
            desc: "The header with a subtitle.",
            persona: "persona-driver",
            job: "job-driver"
  def with_subtitle, do: %{attrs: %{label: "Long component"}}
end

defmodule VanillaWeb.Book.LongNamesSession do
  @moduledoc false

  @doc false
  def session(conn) do
    %{
      "book" => VanillaWeb.LongNamesBook,
      "asset_base" => "/dev/fablebook-long/assets",
      "csp_nonce_assign_key" => :csp_nonce,
      "csp_nonce" => conn.assigns[:csp_nonce]
    }
  end
end
