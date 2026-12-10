defmodule VanillaWeb.Storybook.Adversarial.Probe do
  @moduledoc false
  use Phoenix.Component

  attr :mode, :string, required: true

  def probe(%{mode: "ok"} = assigns), do: ~H"<p>probe ok</p>"
  def probe(%{mode: "raise"} = assigns), do: ~H"<p>{Map.fetch!(assigns, :sensitive_detail)}</p>"
  def probe(%{mode: "throw"}), do: throw(:sensitive_detail)
  def probe(%{mode: "exit"}), do: exit(:sensitive_detail)

  def probe(%{mode: "sleep"} = assigns) do
    Process.sleep(5_000)
    ~H"<p>probe late</p>"
  end

  def probe(%{mode: "heap"} = assigns) do
    _ = length(Enum.to_list(1..20_000_000))
    ~H"<p>probe heavy</p>"
  end
end

defmodule VanillaWeb.Storybook.Adversarial do
  @moduledoc false

  use Fablebook.Story,
    subject: &VanillaWeb.Storybook.Adversarial.Probe.probe/1,
    tier: :primitive

  @scenario desc: "A well-behaved control rendered through the same path."
  def ok_control, do: %{attrs: %{mode: "ok"}}

  @scenario desc: "The component raises while the template renders."
  def raises, do: %{attrs: %{mode: "raise"}}

  @scenario desc: "The component throws."
  def throws, do: %{attrs: %{mode: "throw"}}

  @scenario desc: "The component exits."
  def exits, do: %{attrs: %{mode: "exit"}}

  @scenario desc: "The component runs past the render timeout."
  def times_out, do: %{attrs: %{mode: "sleep"}}

  @scenario desc: "The component allocates past the render heap cap."
  def exhausts_heap, do: %{attrs: %{mode: "heap"}}

  @scenario desc: "The Scenario function itself raises."
  def scenario_function_raises, do: raise("sensitive detail")
end
