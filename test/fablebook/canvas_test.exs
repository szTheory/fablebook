defmodule Fablebook.CanvasTest.Subject do
  @moduledoc false
  use Phoenix.Component

  attr :value, :string, default: ""

  def show(assigns), do: ~H"<main>{@value}</main>"
end

defmodule Fablebook.CanvasTest.Live do
  @moduledoc false
  use Phoenix.LiveComponent

  def render(assigns), do: ~H"<aside data-live>live content</aside>"
end

defmodule Fablebook.CanvasTest.Parts do
  @moduledoc false
  use Phoenix.Component

  attr :mode, :string, required: true

  def part(%{mode: "marker"} = assigns) do
    send(:canvas_test_sink, {:marker, assigns.mode})
    ~H"<span>marker</span>"
  end

  def part(%{mode: "raise"}), do: raise("sensitive detail")

  def part(%{mode: "sleep"} = assigns) do
    Process.sleep(5_000)
    ~H"<span>late</span>"
  end

  def part(%{mode: "heap"} = assigns) do
    _ = length(Enum.to_list(1..20_000_000))
    ~H"<span>big</span>"
  end
end

defmodule Fablebook.CanvasTest.Book.Fixtures do
  @moduledoc false
  use Phoenix.Component

  alias Fablebook.CanvasTest.{Live, Parts, Subject}

  use Fablebook.Story, subject: &Subject.show/1, tier: :primitive

  @scenario desc: "A well-behaved control."
  def ok_control(assigns), do: ~H"<p>fine</p>"

  @scenario desc: "Raises while the template flattens."
  def lazy_raise(assigns), do: ~H"<p>{Map.fetch!(assigns, :missing)}</p>"

  @scenario desc: "Raises in the Scenario function."
  def prepare_raise, do: raise("sensitive detail")

  @scenario desc: "Sleeps in the Scenario function."
  def prepare_sleep do
    Process.sleep(5_000)
    %{attrs: %{value: "late"}}
  end

  @scenario desc: "Embeds a LiveComponent beside parts."
  def with_component(assigns) do
    ~H"""
    <.live_component module={Live} id="live" />
    <Parts.part mode="marker" />
    <p :for={n <- [1, 2]}>row {n}<Parts.part mode="marker" /></p>
    """
  end

  @scenario desc: "Embeds a LiveComponent beside a raising part."
  def component_raise(assigns) do
    ~H"""
    <.live_component module={Live} id="live" />
    <Parts.part mode="raise" />
    """
  end

  @scenario desc: "Embeds a LiveComponent beside a sleeping part."
  def component_sleep(assigns) do
    ~H"""
    <.live_component module={Live} id="live" />
    <Parts.part mode="sleep" />
    """
  end

  @scenario desc: "Embeds a LiveComponent beside a heavy part."
  def component_heap(assigns) do
    ~H"""
    <.live_component module={Live} id="live" />
    <Parts.part mode="heap" />
    """
  end
end

defmodule Fablebook.CanvasTest.Book do
  @moduledoc false

  def __fablebook_book__ do
    %{
      id: "canvas_test",
      title: "Canvas test",
      description: "A fixed Book for the canvas containment tests.",
      path: "/fablebook",
      pages: [],
      story_modules: [Fablebook.CanvasTest.Book.Fixtures]
    }
  end
end

defmodule Fablebook.CanvasTest do
  use ExUnit.Case, async: false

  alias Fablebook.{Canvas, Catalog, Error}

  @short [timeout: 50]

  defp entry!(scenario_id) do
    {:ok, catalog} = Catalog.build(Fablebook.CanvasTest.Book)
    {:ok, entry} = Catalog.resolve(catalog, "canvas_test", "fixtures", scenario_id)
    entry
  end

  defp prepared!(scenario_id, opts \\ []) do
    assert {:ok, prepared} = Canvas.prepare(entry!(scenario_id), opts)
    prepared
  end

  defp assert_contained({:error, %Error{type: type}}, expected), do: assert(type == expected)
  defp assert_contained(other, expected), do: flunk("expected #{expected}, got #{inspect(other)}")

  describe "contain/2" do
    test "a well-behaved function returns its value" do
      assert {:ok, 3} = Canvas.contain(fn -> 1 + 2 end)
    end

    test "raise, throw and exit become render_failed with fixed copy" do
      for fun <- [fn -> raise "sensitive detail" end, fn -> throw(:x) end, fn -> exit(:x) end] do
        assert {:error, %Error{type: :render_failed, message: message}} = Canvas.contain(fun)
        refute message =~ "sensitive"
      end
    end

    test "a sleeper becomes render_timeout under the override and leaves no child" do
      test = self()

      fun = fn ->
        send(test, {:child, self()})
        Process.sleep(5_000)
      end

      assert_contained(Canvas.contain(fun, @short), :render_timeout)
      assert_received {:child, pid}
      refute Process.alive?(pid)
    end

    test "an allocation past the cap becomes render_memory_exceeded" do
      fun = fn -> length(Enum.to_list(1..20_000_000)) end
      assert_contained(Canvas.contain(fun), :render_memory_exceeded)
    end

    test "the real 2000 ms timeout applies by default" do
      started = System.monotonic_time(:millisecond)
      assert_contained(Canvas.contain(fn -> Process.sleep(10_000) end), :render_timeout)
      elapsed = System.monotonic_time(:millisecond) - started
      assert elapsed >= Canvas.timeout_ms()
      assert elapsed < Canvas.timeout_ms() + 1_500
    end

    test "negative control: the helper fails when handed a success for an error expectation" do
      control = Canvas.contain(fn -> :fine end)

      assert_raise ExUnit.AssertionError, fn -> assert_contained(control, :render_failed) end
    end
  end

  describe "prepare/2" do
    test "a well-behaved Scenario prepares" do
      assert {:ok, %{mode: :heex}} = Canvas.prepare(entry!("ok_control"))
    end

    test "a raising Scenario function is a typed failure without exception text" do
      assert {:error, %Error{type: :render_failed, message: message}} =
               Canvas.prepare(entry!("prepare_raise"))

      refute message =~ "sensitive"
    end

    test "a sleeping Scenario function is render_timeout under the override" do
      assert_contained(Canvas.prepare(entry!("prepare_sleep"), @short), :render_timeout)
    end
  end

  describe "render/2" do
    test "a function component Scenario flattens to markup" do
      assert {:ok, {:markup, "<p>fine</p>"}} = Canvas.render(prepared!("ok_control"))
    end

    test "a lazy raise in the template is render_failed" do
      assert_contained(Canvas.render(prepared!("lazy_raise")), :render_failed)
    end

    test "a LiveComponent Scenario is probed and then goes inline" do
      Process.register(self(), :canvas_test_sink)

      assert {:ok, :inline} = Canvas.render(prepared!("with_component"))
      assert_received {:marker, "marker"}
      assert_received {:marker, "marker"}
      assert_received {:marker, "marker"}
    end

    test "a raising function component beside a LiveComponent is render_failed" do
      assert_contained(Canvas.render(prepared!("component_raise")), :render_failed)
    end

    test "a sleeping function component beside a LiveComponent is render_timeout" do
      assert_contained(Canvas.render(prepared!("component_sleep"), @short), :render_timeout)
    end

    test "a heavy function component beside a LiveComponent is render_memory_exceeded" do
      assert_contained(Canvas.render(prepared!("component_heap")), :render_memory_exceeded)
    end
  end
end
