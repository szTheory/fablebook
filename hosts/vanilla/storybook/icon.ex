defmodule VanillaWeb.Storybook.Icon do
  @moduledoc false

  use Fablebook.Story, subject: &VanillaWeb.CoreComponents.icon/1, tier: :primitive

  @scenario title: "Check icon", desc: "The check icon at the default size."
  def check, do: %{attrs: %{name: "hero-check"}}
end
