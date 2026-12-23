defmodule OperatorHost.ControlsCopyTest do
  use ExUnit.Case, async: false

  import Phoenix.ConnTest
  import Phoenix.LiveViewTest

  @patch_guard_ms 30_000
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

    assert_patch(view, @patch_guard_ms)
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

    assert_patch(view, @patch_guard_ms)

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
    source = File.read!(Path.expand("../../../priv/static/fablebook.js", __DIR__))

    assert source =~ "FablebookCopyScenario"
    assert source =~ "window.navigator.clipboard.writeText(source)"
    assert source =~ "this.el.addEventListener(\"click\", this.copyScenario)"
  end

  test "copy code has no listed file, persistence, or external request calls" do
    project_root = Path.expand("../../..", __DIR__)

    for {name, relative_path} <- [
          {"DraftScenario", "lib/fablebook/controls/draft_scenario.ex"},
          {"BookLive", "lib/fablebook/book_live.ex"}
        ] do
      calls =
        project_root
        |> Path.join(relative_path)
        |> File.read!()
        |> remote_calls()
        |> Enum.filter(&forbidden_side_effect_call?/1)

      assert calls == [], "#{name} referenced a forbidden side-effect module: #{inspect(calls)}"
    end

    hook = File.read!(Path.expand("../../../priv/static/fablebook.js", __DIR__))
    [_, copy_hook] = String.split(hook, "const FablebookCopyScenario = {", parts: 2)
    [copy_hook, _] = String.split(copy_hook, "\n  };", parts: 2)

    refute copy_hook =~
             ~r/\b(?:localStorage|sessionStorage|indexedDB|caches|cookieStore|sendBeacon|XMLHttpRequest|fetch|WebSocket|EventSource|WebTransport|RTCPeerConnection)\b/

    refute copy_hook =~
             ~r/(?:document|window\.document)\.cookie|navigator\.(?:storage|serviceWorker)|window\.open/

    refute copy_hook =~ ~r/\.download\s*=|setAttribute\(\s*["']download/

    for alias_probe <- [
          "alias Phoenix.PubSub\nPubSub.broadcast(\"topic\", :event)",
          "alias Phoenix.PubSub, as: Bus\nBus.broadcast(\"topic\", :event)",
          "alias File, as: FS\nFS.write!(\"draft.ex\", source)"
        ] do
      assert alias_probe
             |> remote_calls()
             |> Enum.any?(&forbidden_side_effect_call?/1)
    end
  end

  test "long generated source stays selectable inside its labelled code block" do
    {:ok, view, _html} = live(build_conn(), @controls_path)
    long_value = String.duplicate("wide-example-", 38)

    view
    |> element("#scenario-control-title")
    |> render_change(%{"name" => "title", "value" => long_value})

    assert_patch(view, @patch_guard_ms)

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

    css = File.read!(Path.expand("../../../priv/static/fablebook.css", __DIR__))
    assert css =~ ".scenario-copy-action {"
    assert css =~ "min-height: 44px;"
    assert css =~ ".scenario-copy-source {"
    assert css =~ "font: 14px/1.5 ui-monospace, SFMono-Regular, Menlo, Consolas, monospace;"

    assert css =~
             ".ui-catalog :where(a, button, input, select, iframe, .scenario-copy-source):focus-visible"

    assert css =~ "outline: 2px solid #17181c;"
    assert css =~ "outline-offset: 4px;"
    assert css =~ "max-width: 100%;"
    assert css =~ "overflow-wrap: anywhere;"
    assert css =~ "user-select: text;"

    assert css =~
             ~r/\.scenario-control-error,\s*\.scenario-state-error\s*\{[^}]*font-size: 13px;[^}]*font-weight: 400;[^}]*line-height: 1\.4;/s

    assert css =~
             ~r/\.scenario-copy-hint,\s*\.scenario-copy-failure p\s*\{[^}]*font-size: 13px;[^}]*font-weight: 400;[^}]*line-height: 1\.4;/s

    assert css =~
             ".scenario-copy-action:disabled {\n  background: var(--fb-bg);\n  color: var(--fb-ink);"

    assert css =~
             ".scenario-attrs-empty p:last-child {\n  margin-bottom: 0;\n  color: var(--fb-ink);"

    [_, inspector_and_controls_css] = String.split(css, ".scenario-inspector {", parts: 2)
    [inspector_css, _] = String.split(inspector_and_controls_css, ".canvas-shell {", parts: 2)

    refute inspector_css =~ "#8d1d18"
    refute inspector_css =~ "#fff8f6"
    refute inspector_css =~ "#245c36"
  end

  defp remote_calls(source) when is_binary(source) do
    ast = Code.string_to_quoted!(source)
    aliases = alias_map(ast)

    {_ast, calls} =
      Macro.prewalk(ast, [], fn
        {{:., _, [module_ast, function]}, _, _} = node, calls when is_atom(function) ->
          module = module_name(module_ast, aliases)

          if is_binary(module),
            do: {node, [{module, Atom.to_string(function)} | calls]},
            else: {node, calls}

        node, calls ->
          {node, calls}
      end)

    calls
  end

  defp alias_map(ast) do
    {_ast, aliases} =
      Macro.prewalk(ast, %{}, fn
        {:alias, _, [{:__aliases__, _, parts}]} = node, aliases ->
          module = Enum.join(parts, ".")
          alias_name = parts |> List.last() |> Atom.to_string()
          {node, Map.put(aliases, alias_name, module)}

        {:alias, _, [{:__aliases__, _, parts}, options]} = node, aliases when is_list(options) ->
          module = Enum.join(parts, ".")

          alias_name =
            case Keyword.get(options, :as) do
              {:__aliases__, _, alias_parts} -> Enum.join(alias_parts, ".")
              _ -> parts |> List.last() |> Atom.to_string()
            end

          {node, Map.put(aliases, alias_name, module)}

        node, aliases ->
          {node, aliases}
      end)

    aliases
  end

  defp module_name({:__aliases__, _, parts}, aliases) do
    name = Enum.join(parts, ".")
    if length(parts) == 1, do: Map.get(aliases, name, name), else: name
  end

  defp module_name(module, _aliases) when is_atom(module), do: Atom.to_string(module)
  defp module_name(_module, _aliases), do: nil

  defp forbidden_side_effect_call?({module, function}) do
    module in forbidden_side_effect_modules() or
      (module == "Phoenix.PubSub" and function != "subscribe")
  end

  defp forbidden_side_effect_modules do
    [
      "File",
      "file",
      "prim_file",
      "file_server",
      "Repo",
      "Ecto.Repo",
      "DBConnection",
      "Postgrex",
      "System",
      "Port",
      "Req",
      "Finch",
      "HTTPoison",
      "httpc",
      "gen_tcp",
      "gen_udp",
      "ssl",
      "socket",
      "ets",
      "persistent_term",
      "Agent",
      "GenServer",
      "Task",
      "Task.Supervisor"
    ]
  end
end
