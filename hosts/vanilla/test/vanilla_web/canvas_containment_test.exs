defmodule VanillaWeb.CanvasContainmentTest do
  @moduledoc """
  CTAIN-02: whatever one Scenario does wrong stays inside its own canvas.

  Render-time failures show a typed panel. The workbench and a sibling canvas
  keep running in every case. Every failing row has the `ok_control` Scenario as
  its control, and the negative control proves the panel assertion can fail.
  """
  use VanillaWeb.ConnCase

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
end
