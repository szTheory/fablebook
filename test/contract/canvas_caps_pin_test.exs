defmodule Fablebook.Contract.CanvasCapsPinTest.Live do
  @moduledoc false
  use Phoenix.LiveComponent

  def render(assigns), do: ~H"<i>live</i>"
end

defmodule Fablebook.Contract.CanvasCapsPinTest do
  @moduledoc """
  CTAIN-02: pins the containment caps, the closed render error types and the
  LiveView shapes that Fablebook.Canvas relies on, so an upgrade that changes
  any of them fails loudly.
  """
  use ExUnit.Case, async: true

  use Phoenix.Component

  alias Fablebook.Contract.CanvasCapsPinTest.Live
  alias Phoenix.HTML.Safe
  alias Phoenix.LiveView.{Component, Comprehension, Rendered}

  test "the render timeout is 2000 ms" do
    assert Fablebook.Canvas.timeout_ms() == 2_000
  end

  test "the render heap cap is 8_000_000 words" do
    assert Fablebook.Canvas.max_heap_words() == 8_000_000
  end

  test "the three typed render errors are members of the closed error list" do
    for type <- [:render_failed, :render_timeout, :render_memory_exceeded] do
      assert type in Fablebook.Error.types()
    end
  end

  test "a LiveComponent struct refuses to flatten with the pinned message prefix" do
    component = %Component{id: "c", component: __MODULE__, assigns: %{}}

    error = assert_raise ArgumentError, fn -> Safe.to_iodata(component) end
    assert String.starts_with?(Exception.message(error), "cannot convert component")
  end

  test "the template structs expose the fields the probe reads" do
    assigns = %{items: [1, 2]}

    rendered = ~H"""
    <ul><li :for={item <- @items}>{item}</li></ul>
    <.live_component module={Live} id="x" />
    """

    assert %Rendered{dynamic: dynamic} = rendered
    assert is_function(dynamic, 1)

    values = dynamic.(false)
    assert Enum.any?(values, &match?(%Component{}, &1))

    assert %Comprehension{entries: entries} = Enum.find(values, &match?(%Comprehension{}, &1))
    assert [{_key, _vars, render} | _] = entries
    assert is_function(render, 2)
  end

  test "control: a doctored cap or prefix would not match the pins" do
    refute Fablebook.Canvas.timeout_ms() == 2_001
    refute String.starts_with?("cannot convert", "cannot convert component")
  end
end
