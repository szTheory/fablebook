defmodule VanillaWeb.LongNamesBook do
  @moduledoc false

  def __fablebook_book__ do
    %{
      id: "long_names",
      title:
        "A Book title that is deliberately long enough to wrap inside a narrow sidebar without widening the page",
      description: "Long names prove the sidebar wraps rather than truncating.",
      path: "/dev/fablebook-long",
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
            desc: "A long Scenario name."
  def default, do: %{attrs: %{label: "Long component"}}
end
