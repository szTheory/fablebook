defmodule Fablebook.Contract.DocsDriftTest do
  use ExUnit.Case, async: true

  @root Path.expand("../..", __DIR__)
  @documents ["README.md", "usage-rules.md"]
  @options ["canvas_pipeline", "canvas_root_layout", "csp_nonce_assign_key"]
  @vanilla_app "hosts/vanilla/assets/js/app.js"

  test "both documents name the shipped asset paths, the hook global and the three options" do
    for document <- @documents do
      text = read(document)

      for needle <- ["assets/css-", "assets/js-", "window.FablebookHooks" | @options] do
        assert text =~ needle, "#{document} does not mention #{needle}"
      end
    end
  end

  test "the documented merge line equals the vanilla host merge line" do
    assert documented_merge_line(read("README.md")) == merge_line(read(@vanilla_app))
  end

  test "the router schema carries the three documented options" do
    schema = read("lib/fablebook/router.ex")

    for option <- @options do
      assert schema =~ "#{option}:", "router schema does not declare #{option}"
    end
  end

  test "the operator host serves the documented asset routes and session keys" do
    host = read("hosts/operator/lib/operator_host.ex")

    assert host =~ ~s(get("/fablebook/assets/css-:digest")
    assert host =~ ~s(get("/fablebook/assets/js-:digest")

    book = read("hosts/operator/storybook/operator_book.ex")
    assert book =~ ~s("asset_base")
    assert book =~ ~s("csp_nonce_assign_key")
  end

  test "the vanilla host carries the hand-wired workbench session" do
    router = read("hosts/vanilla/lib/vanilla_web/router.ex")

    assert router =~ ~s(fablebook "/fablebook")
    assert router =~ "live_session :vanilla_workbench"
  end

  test "no root layout adds a Fablebook asset tag" do
    operator_root = root_layout(read("hosts/operator/lib/operator_host.ex"))
    vanilla_root = read("hosts/vanilla/lib/vanilla_web/components/layouts/root.html.heex")

    for body <- [operator_root, vanilla_root],
        tag <- ["FablebookHooks", "fablebook.css", "fablebook.js"] do
      refute body =~ tag, "root layout carries a Fablebook asset tag: #{tag}"
    end
  end

  test "ADR 0005 records the implemented and deferred option sets" do
    adr = read("docs/adr/0005-livedashboard-style-packaging.md")

    implemented =
      bullet(adr, "Implemented options") || flunk("ADR 0005 has no implemented-option bullet")

    for option <- @options, do: assert(implemented =~ "`#{option}`")

    deferred =
      bullet(adr, "Deferred and not implemented") ||
        flunk("ADR 0005 has no deferred-option bullet")

    for option <- ["on_mount", "live_session_name", "as"], do: assert(deferred =~ "`#{option}`")
  end

  test "ADR 0020 carries the dated Phase 26 amendment" do
    adr = read("docs/adr/0020-host-apps-dogfood.md")

    assert adr =~ "## Amendment (Phase 26 host consumption, 2026-12-20)"
  end

  test "the drift check reports a seeded divergence and clears the real pair" do
    assert divergences(read("README.md"), read(@vanilla_app)) == []
    assert divergences(read("usage-rules.md"), read(@vanilla_app)) == []

    seeded_doc = """
    Shipped assets load from the mount.
    hooks: {...window.FablebookHooks},
    """

    seeded_host = "hooks: {...colocatedHooks, ...(window.FablebookHooks || {})},"

    assert divergences(seeded_doc, seeded_host) != []
  end

  defp divergences(document, host) do
    [
      {document =~ "assets/css-", "stylesheet path missing"},
      {document =~ "assets/js-", "script path missing"},
      {document =~ "window.FablebookHooks", "hook global missing"},
      {merge_documented?(document, merge_line(host)), "merge line drifted from the host"},
      {Enum.all?(@options, &(document =~ &1)), "router option missing"}
    ]
    |> Enum.reject(fn {ok?, _reason} -> ok? end)
    |> Enum.map(fn {_ok?, reason} -> reason end)
  end

  defp merge_documented?(document, merge) do
    case documented_merge_line(document) do
      nil -> false
      documented -> documented == merge
    end
  end

  defp documented_merge_line(document) do
    case Regex.run(~r/^```javascript\n(.*?)\n```/ms, document, capture: :all_but_first) do
      [fence] ->
        fence
        |> String.split("\n")
        |> Enum.map(&String.trim/1)
        |> Enum.find(&String.starts_with?(&1, "hooks:"))

      _ ->
        nil
    end
  end

  defp merge_line(host) do
    host
    |> String.split("\n")
    |> Enum.map(&String.trim/1)
    |> Enum.find(&String.starts_with?(&1, "hooks: {...colocatedHooks"))
  end

  defp bullet(document, label) do
    document
    |> String.split("\n")
    |> Enum.find(&(&1 =~ ~r/^\s*-\s*#{Regex.escape(label)}:/))
  end

  defp root_layout(source) do
    case Regex.run(~r/def root\(assigns\) do\n(.*?)\n  end\nend/ms, source,
           capture: :all_but_first
         ) do
      [body] -> body
      _ -> flunk("could not extract OperatorHost.Layouts.root/1")
    end
  end

  defp read(relative), do: @root |> Path.join(relative) |> File.read!()
end
