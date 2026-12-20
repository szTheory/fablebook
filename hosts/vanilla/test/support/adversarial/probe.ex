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

defmodule VanillaWeb.Storybook.Adversarial.Counter do
  @moduledoc false
  use Phoenix.LiveComponent

  def mount(socket), do: {:ok, assign(socket, :count, 0)}

  def render(assigns) do
    ~H"""
    <div data-counter>
      <span>count {@count}</span>
      <button type="button" phx-click="bump" phx-target={@myself}>Bump</button>
      <button type="button" phx-click="crash" phx-target={@myself}>Crash</button>
    </div>
    """
  end

  def handle_event("bump", _params, socket), do: {:noreply, update(socket, :count, &(&1 + 1))}
  def handle_event("crash", _params, _socket), do: raise("sensitive detail")
end

defmodule VanillaWeb.Storybook.Adversarial do
  @moduledoc false

  use Phoenix.Component

  alias VanillaWeb.Storybook.Adversarial.{Counter, Probe}

  use Fablebook.Story,
    subject: &Probe.probe/1,
    tier: :primitive

  @scenario desc:
              "A host-styled heading, navigation targets and a LiveComponent for browser proofs."
  def browser_proofs(assigns) do
    ~H"""
    <h1 class="text-lg font-semibold">browser proofs</h1>
    <Probe.probe mode="ok" />
    <a id="canvas-link" href="/somewhere">Go somewhere</a>
    <form id="canvas-form" action="/submitted" method="get">
      <button id="canvas-submit" type="submit">Submit</button>
    </form>
    <button id="canvas-probe" type="button" phx-click="canvas_probe">Probe</button>
    <div data-mutation-target class="text-lg font-semibold">mutation target</div>
    <.live_component module={Counter} id="counter" />
    """
  end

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

  @scenario desc: "A LiveComponent beside a well-behaved part (control)."
  def component_ok(assigns) do
    ~H"""
    <.live_component module={Counter} id="counter" />
    <Probe.probe mode="ok" />
    """
  end

  @scenario desc: "A LiveComponent whose handle_event raises when its button is clicked."
  def component_crash(assigns) do
    ~H"""
    <.live_component module={Counter} id="counter" />
    <Probe.probe mode="ok" />
    """
  end

  @scenario desc: "A LiveComponent beside a part that raises while rendering."
  def component_render_raises(assigns) do
    ~H"""
    <.live_component module={Counter} id="counter" />
    <Probe.probe mode="raise" />
    """
  end
end
