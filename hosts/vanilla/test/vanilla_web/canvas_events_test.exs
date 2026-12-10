defmodule VanillaWeb.CanvasEventsTest do
  @moduledoc """
  CTAIN-03 event log and CTAIN-04: the canvas absorbs every event, patch and
  message it has no handler for, records them as bounded strings and never
  leaves its Scenario.
  """
  use VanillaWeb.ConnCase

  import Phoenix.LiveViewTest

  @book_path "/dev/fablebook"

  setup do
    {:ok, catalog} = Fablebook.Catalog.load(VanillaWeb.Storybook, "compile")
    story = Enum.find(catalog.stories, &(&1.module == VanillaWeb.Storybook.Header))
    scenario = Enum.find(story.scenarios, &(&1.title == "Title only"))
    {:ok, canvas_path: "#{@book_path}/canvas/vanilla/#{story.id}/#{scenario.id}"}
  end

  defp iframe_src(html) do
    html
    |> LazyHTML.from_fragment()
    |> LazyHTML.query("iframe#book-canvas")
    |> LazyHTML.attribute("src")
    |> List.first()
  end

  defp region_texts(html, selector) do
    html
    |> LazyHTML.from_fragment()
    |> LazyHTML.query("#{selector} p, #{selector} li")
    |> Enum.map(&LazyHTML.text/1)
  end

  defp canvas_log(html), do: region_texts(html, "#canvas-event-log")
  defp workbench_log(html), do: region_texts(html, "#workbench-event-log")

  test "an unknown event is absorbed, recorded and leaves the Scenario intact", %{
    canvas_path: path
  } do
    {:ok, view, _html} = live(build_conn(), path)

    html = render_hook(view, "no_such_event", %{"a" => "b"})

    assert Process.alive?(view.pid)
    assert view |> element("#canvas-screen") |> render() =~ "Listing posts"
    assert canvas_log(html) == ["Event recorded: no_such_event"]
  end

  test "an event named like a workbench event is absorbed the same way", %{canvas_path: path} do
    {:ok, view, _html} = live(build_conn(), path)

    html = render_hook(view, "scenario_control", %{"junk" => [1, 2, %{"x" => nil}]})

    assert Process.alive?(view.pid)
    assert canvas_log(html) == ["Event recorded: scenario_control"]
    assert view |> element("#canvas-screen") |> render() =~ "Listing posts"
  end

  test "a 10 KB payload is recorded within 4096 bytes", %{canvas_path: path} do
    {:ok, view, _html} = live(build_conn(), path)

    render_hook(view, "big", %{"blob" => String.duplicate("x", 10_240)})

    [entry] = :sys.get_state(view.pid).socket.assigns.canvas_event_log
    assert byte_size(entry.payload) <= 4_096
    assert entry.payload != ""
  end

  test "a patch to another canvas path keeps the Scenario and records the path", %{
    canvas_path: path
  } do
    {:ok, view, _html} = live(build_conn(), path)

    html = render_patch(view, "#{@book_path}/canvas/vanilla/other-story/other-scenario")

    assert Process.alive?(view.pid)
    assert view |> element("#canvas-screen") |> render() =~ "Listing posts"
    assert canvas_log(html) == ["Would navigate to #{@book_path}/canvas/vanilla/other-story/other-scenario"]
  end

  test "a patch to a malformed canvas path is recorded and never shows the unavailable panel", %{
    canvas_path: path
  } do
    {:ok, view, _html} = live(build_conn(), path)

    html = render_patch(view, "#{@book_path}/canvas/vanilla/%3C%3E/%22")

    assert Process.alive?(view.pid)
    assert [text] = canvas_log(html)
    assert text =~ "Would navigate to #{@book_path}/canvas/vanilla/"
    refute html =~ "unavailable-page"
    assert view |> element("#canvas-screen") |> render() =~ "Listing posts"
  end

  test "an unhandled message is absorbed and recorded", %{canvas_path: path} do
    {:ok, view, _html} = live(build_conn(), path)

    send(view.pid, {:surprise, 1})
    html = render(view)

    assert Process.alive?(view.pid)
    assert canvas_log(html) == ["Message ignored"]
  end

  describe "with a verified topic" do
    setup do
      {:ok, workbench, html} = live(build_conn(), @book_path)
      src = iframe_src(html)
      {:ok, canvas, _} = live(build_conn(), src)
      {:ok, sibling, _} = live(build_conn(), src)
      {:ok, workbench: workbench, canvas: canvas, sibling: sibling}
    end

    test "the canvas broadcast reaches the workbench only", %{
      workbench: workbench,
      canvas: canvas,
      sibling: sibling
    } do
      canvas_html = render_hook(canvas, "ping", %{})

      assert canvas_log(canvas_html) == ["Event recorded: ping"]
      assert workbench_log(render(workbench)) == ["Event recorded: ping"]
      assert canvas_log(render(sibling)) == []
      assert canvas_log(render(canvas)) == ["Event recorded: ping"]
    end

    test "a forged mirror message is not stored by the workbench", %{workbench: workbench} do
      send(workbench.pid, {:fablebook_canvas_event, %{kind: "event", name: :atom}})
      send(workbench.pid, {:fablebook_canvas_event, "junk"})

      assert workbench_log(render(workbench)) == []
    end
  end

  test "without a token nothing is broadcast", %{canvas_path: path} do
    {:ok, workbench, _html} = live(build_conn(), @book_path)
    {:ok, canvas, _html} = live(build_conn(), path)

    render_hook(canvas, "ping", %{})

    assert workbench_log(render(workbench)) == []
  end

  test "sixty events leave exactly fifty entries", %{canvas_path: path} do
    {:ok, view, _html} = live(build_conn(), path)

    for n <- 1..60, do: render_hook(view, "e#{n}", %{})

    log = :sys.get_state(view.pid).socket.assigns.canvas_event_log
    assert length(log) == 50
    assert hd(log).name == "e11"
    assert List.last(log).name == "e60"
  end

  test "markup characters are escaped, never injected", %{canvas_path: path} do
    {:ok, view, _html} = live(build_conn(), path)
    name = ~s[<script>alert("x")</script><img src=x>]

    html = render_hook(view, name, %{"k" => name})
    doc = LazyHTML.from_fragment(html)

    assert canvas_log(html) == ["Event recorded: " <> name]
    assert LazyHTML.query(doc, "#canvas-event-log script, #canvas-event-log img") |> Enum.count() == 0
  end

  test "the region is absent for a canvas with no events", %{canvas_path: path} do
    {:ok, _view, html} = live(build_conn(), path)

    doc = LazyHTML.from_fragment(html)
    assert LazyHTML.query(doc, "#canvas-event-log") |> Enum.count() == 0
  end

  test "both regions use the hidden attribute and no class or style", %{} do
    {:ok, workbench, html} = live(build_conn(), @book_path)
    {:ok, canvas, _} = live(build_conn(), iframe_src(html))

    canvas_html = render_hook(canvas, "ping", %{})
    workbench_html = render(workbench)

    for {markup, selector} <- [
          {canvas_html, "#canvas-event-log"},
          {workbench_html, "#workbench-event-log"}
        ] do
      region = markup |> LazyHTML.from_fragment() |> LazyHTML.query(selector)

      assert Enum.count(region) == 1
      assert LazyHTML.attribute(region, "hidden") == [""]
      assert LazyHTML.attribute(region, "style") == []
      refute (LazyHTML.attribute(region, "class") |> Enum.join(" ")) =~ "visually-hidden"
    end
  end
end
