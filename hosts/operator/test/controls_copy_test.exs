defmodule OperatorHost.ControlsCopyTest do
  use ExUnit.Case, async: false

  import Phoenix.ConnTest
  import Phoenix.LiveViewTest

  @endpoint OperatorHost.Endpoint
  @controls_path "/admin/dev/fablebook/book/operator/journey/scenario_controls?scenario=primary"
  @empty_path "/admin/dev/fablebook/book/operator/journey/scenario_empty_controls?scenario=primary"

  test "copy feedback appears only after a clipboard result and failure exposes the full source" do
    {:ok, view, html} = live(build_conn(), @controls_path)

    assert has_element?(view, "#scenario-copy-action[data-copy-source]", "Copy as scenario")
    refute has_element?(view, ".scenario-copy-success")
    refute has_element?(view, ".scenario-copy-failure")
    refute html =~ "Copied"

    view
    |> element("#scenario-control-title")
    |> render_change(%{"name" => "title", "value" => "A copied title"})

    assert_patch(view)
    refute has_element?(view, ".scenario-copy-success")
    assert render(view) =~ "A copied title"

    view |> element("#scenario-copy-action") |> render_click()
    assert has_element?(view, "#scenario-copy-action[disabled][aria-busy=true]")
    refute has_element?(view, ".scenario-copy-success")

    copied_html = render_hook(view, "scenario_copy_result", %{"status" => "copied"})
    assert has_element?(view, ".scenario-copy-success[role=status]", "Copied")
    refute has_element?(view, ".scenario-copy-failure")
    assert copied_html =~ "Copied"

    view |> element("#scenario-copy-action") |> render_click()
    failed_html = render_hook(view, "scenario_copy_result", %{"status" => "failed"})

    assert has_element?(
             view,
             ".scenario-copy-failure[aria-labelledby='scenario-copy-source-heading']"
           )

    assert has_element?(view, "#scenario-copy-source-heading", "Scenario source")

    assert has_element?(
             view,
             ".scenario-copy-failure [role=alert]",
             "Could not copy the Scenario text."
           )

    assert has_element?(
             view,
             ".scenario-copy-source[role=region][aria-labelledby='scenario-copy-source-heading'][tabindex='0'] code"
           )

    assert failed_html =~ "TODO: describe this case"
    assert failed_html =~ "A copied title"
  end

  test "invalid typed drafts disable copying and stay out of the accepted source" do
    {:ok, view, _html} = live(build_conn(), @controls_path)

    view
    |> element("#scenario-control-title")
    |> render_change(%{"name" => "title", "value" => "Last accepted"})

    assert_patch(view)

    html =
      view
      |> element("#scenario-control-attempts")
      |> render_change(%{"name" => "attempts", "value" => "7items"})

    assert html =~ "value=\"7items\""
    assert has_element?(view, "#scenario-copy-action[disabled]")

    assert has_element?(
             view,
             "#scenario-copy-hint",
             "Correct the invalid attr before copying the Scenario."
           )

    assert has_element?(view, "#scenario-copy-action[aria-describedby='scenario-copy-hint']")
    refute has_element?(view, ".scenario-copy-success")
    refute has_element?(view, ".scenario-copy-failure")
    refute_push_event(view, "scenario_copy_result", %{})

    source_attribute =
      Regex.run(~r/id="scenario-copy-action"[^>]*data-copy-source="([^"]*)"/s, html)
      |> Enum.at(1)

    assert source_attribute =~ "Last accepted"
    refute source_attribute =~ "7items"
  end

  test "copy action is limited to a selected Scenario and appears for an empty-attrs Scenario" do
    {:ok, overview_view, _html} =
      live(build_conn(), "/admin/dev/fablebook/book/operator?view=overview")

    refute has_element?(overview_view, "#scenario-copy-action")

    {:ok, empty_view, _empty_html} = live(build_conn(), @empty_path)
    assert has_element?(empty_view, "#scenario-copy-action[data-copy-source]", "Copy as scenario")
  end

  test "the host hook writes clipboard text directly from the user click" do
    source = File.read!(Path.expand("../priv/static/assets/app.js", __DIR__))

    assert source =~ "FablebookCopyScenario"
    assert source =~ "window.navigator.clipboard.writeText(source)"
    assert source =~ "this.el.addEventListener(\"click\", this.copyScenario)"
  end

  test "long generated source stays selectable inside its labelled code block" do
    {:ok, view, _html} = live(build_conn(), @controls_path)
    long_value = String.duplicate("wide-example-", 38)

    view
    |> element("#scenario-control-title")
    |> render_change(%{"name" => "title", "value" => long_value})

    assert_patch(view)

    view |> element("#scenario-copy-action") |> render_click()
    html = render_hook(view, "scenario_copy_result", %{"status" => "failed"})

    assert html =~ "aria-label=\"Draft Scenario copy\""
    assert has_element?(view, "#scenario-copy-action[type=button]")

    assert has_element?(
             view,
             ".scenario-copy-failure[aria-labelledby='scenario-copy-source-heading']"
           )

    assert has_element?(
             view,
             ".scenario-copy-source[role=region][aria-labelledby='scenario-copy-source-heading'][tabindex='0'] code"
           )

    assert html =~ String.slice(long_value, -40, 40)

    css = File.read!(Path.expand("../priv/static/assets/app.css", __DIR__))
    assert css =~ ".scenario-copy-action {"
    assert css =~ "min-height: 44px;"
    assert css =~ ".scenario-copy-source {"
    assert css =~ ".scenario-copy-source:focus-visible"
    assert css =~ "outline: 2px solid #17181c;"
    assert css =~ "outline-offset: 4px;"
    assert css =~ "max-width: 100%;"
    assert css =~ "overflow-wrap: anywhere;"
    assert css =~ "user-select: text;"
  end
end
