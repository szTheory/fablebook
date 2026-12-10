defmodule VanillaWeb.CanvasContainmentTest do
  @moduledoc """
  CTAIN-02: whatever one Scenario does wrong stays inside its own canvas.

  Render-time failures show a typed panel. The workbench and a sibling canvas
  keep running in every case. Every failing row has the `ok_control` Scenario as
  its control, and the negative control proves the panel assertion can fail.

  A LiveComponent whose `handle_event` raises ends only its own canvas process.
  Following INT-20261209-06 (which resolves Q45) isolation is proven and no
  typed panel is shown after that crash: ADR 0005 forbids remembering a crash,
  and the `_mounts` connect param is not used as a signal because it also
  increments on benign reconnects. The typed panel covers render-time failures.
  """
  use VanillaWeb.ConnCase

  import ExUnit.CaptureLog
  import Phoenix.LiveViewTest

  @book_path "/dev/fablebook"

  @rows [
    {"raises", "render_failed"},
    {"throws", "render_failed"},
    {"exits", "render_failed"},
    {"times_out", "render_timeout"},
    {"exhausts_heap", "render_memory_exceeded"},
    {"scenario_function_raises", "render_failed"}
  ]

  setup do
    {:ok, catalog} = Fablebook.Catalog.load(VanillaWeb.Storybook, "compile")
    story = Enum.find(catalog.stories, &(&1.module == VanillaWeb.Storybook.Adversarial))
    {:ok, story_id: story.id}
  end

  defp canvas_path(story_id, scenario_id),
    do: "#{@book_path}/canvas/vanilla/#{story_id}/#{scenario_id}"

  defp assert_panel(view, type) do
    assert has_element?(view, ~s(#canvas-screen [data-canvas-error][data-error-type="#{type}"]))
  end

  defp assert_no_exception_text(view) do
    refute render(view) =~ "sensitive"
  end

  defp assert_control(view) do
    assert view |> element("#canvas-screen") |> render() =~ "probe ok"
    refute has_element?(view, "[data-canvas-error]")
  end

  for {scenario, type} <- @rows do
    test "#{scenario} shows #{type} while the workbench and a sibling canvas keep running", %{
      story_id: story_id
    } do
      {:ok, workbench, _html} = live(build_conn(), @book_path)
      {:ok, sibling, _html} = live(build_conn(), canvas_path(story_id, "ok_control"))
      assert_control(sibling)

      {:ok, failing, _html} = live(build_conn(), canvas_path(story_id, unquote(scenario)))

      assert_panel(failing, unquote(type))
      assert_no_exception_text(failing)
      assert Process.alive?(workbench.pid)
      assert Process.alive?(sibling.pid)
      assert Process.alive?(failing.pid)
      assert_control(sibling)
    end
  end

  test "ok_control renders markup with no panel through the same path", %{story_id: story_id} do
    {:ok, view, _html} = live(build_conn(), canvas_path(story_id, "ok_control"))

    assert_control(view)
  end

  test "negative control: the panel assertion fails for the control", %{story_id: story_id} do
    {:ok, control, _html} = live(build_conn(), canvas_path(story_id, "ok_control"))

    assert_raise ExUnit.AssertionError, fn -> assert_panel(control, "render_failed") end
  end

  defp assert_down(pid) do
    refute Process.alive?(pid)
  end

  describe "component-embedding Scenarios" do
    test "a LiveComponent Scenario renders inline after the probe, with no panel", %{
      story_id: story_id
    } do
      {:ok, view, _html} = live(build_conn(), canvas_path(story_id, "component_ok"))

      html = view |> element("#canvas-screen") |> render()
      assert html =~ ~s(data-render-mode="heex")
      assert html =~ "data-counter"
      assert html =~ "probe ok"
      refute has_element?(view, "[data-canvas-error]")
    end

    test "a render-time raise beside a LiveComponent shows render_failed with all pids alive", %{
      story_id: story_id
    } do
      {:ok, workbench, _html} = live(build_conn(), @book_path)
      {:ok, sibling, _html} = live(build_conn(), canvas_path(story_id, "component_ok"))

      {:ok, failing, _html} =
        live(build_conn(), canvas_path(story_id, "component_render_raises"))

      assert_panel(failing, "render_failed")
      assert_no_exception_text(failing)
      refute render(failing) =~ "data-counter"
      assert Process.alive?(workbench.pid)
      assert Process.alive?(sibling.pid)
      assert Process.alive?(failing.pid)

      {:ok, later, _html} = live(build_conn(), canvas_path(story_id, "component_ok"))
      assert render(later) =~ "data-counter"
    end

    test "a LiveComponent handle_event crash ends only that canvas and a fresh mount renders", %{
      story_id: story_id
    } do
      Process.flag(:trap_exit, true)

      {:ok, workbench, _html} = live(build_conn(), @book_path)
      {:ok, sibling, _html} = live(build_conn(), canvas_path(story_id, "component_ok"))
      {:ok, crashing, _html} = live(build_conn(), canvas_path(story_id, "component_crash"))
      ref = Process.monitor(crashing.pid)

      capture_log(fn ->
        catch_exit(crashing |> element("button[phx-click=crash]") |> render_click())
        assert_receive {:DOWN, ^ref, :process, _pid, _reason}, 2_000
      end)

      assert_down(crashing.pid)
      assert Process.alive?(workbench.pid)
      assert Process.alive?(sibling.pid)
      assert render(sibling) =~ "data-counter"

      {:ok, fresh, _html} = live(build_conn(), canvas_path(story_id, "component_crash"))
      assert render(fresh) =~ "data-counter"
      refute has_element?(fresh, "[data-canvas-error]")
    end

    test "control: a non-crashing click leaves its canvas alive and the down helper can fail", %{
      story_id: story_id
    } do
      {:ok, control, _html} = live(build_conn(), canvas_path(story_id, "component_ok"))

      assert control |> element("button[phx-click=bump]") |> render_click() =~ "count 1"
      assert Process.alive?(control.pid)
      assert_raise ExUnit.AssertionError, fn -> assert_down(control.pid) end
    end
  end
end
