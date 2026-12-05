defmodule VanillaWeb.Storybook.Header do
  @moduledoc false

  use Fablebook.Story, subject: &VanillaWeb.CoreComponents.header/1, tier: :primitive

  @scenario title: "Title only", desc: "A header with a title."
  def title_only, do: %{slots: %{inner_block: "Listing posts"}}

  @scenario title: "With subtitle", desc: "A header with a title and a subtitle."
  def with_subtitle do
    %{slots: %{inner_block: "Listing posts", subtitle: [%{content: "Everything you wrote"}]}}
  end
end
