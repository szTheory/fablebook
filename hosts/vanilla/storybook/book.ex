defmodule VanillaWeb.Storybook do
  @moduledoc false

  def __fablebook_book__ do
    %{
      id: "vanilla",
      title: "Generated components",
      description: "The components that phx.new generates, as Scenarios.",
      path: "/dev/fablebook",
      otp_app: :vanilla,
      namespace: __MODULE__,
      story_modules: :discover
    }
  end
end
