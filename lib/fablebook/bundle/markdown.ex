defmodule Fablebook.Bundle.Markdown do
  @moduledoc false

  @spec render(map()) :: binary()
  def render(view) do
    overrides = Map.get(view, :overrides, %{})
    fence = String.duplicate("`", max(3, longest_backtick_run(view.markup) + 1))

    [
      "# Fablebook Scenario Bundle\n\n",
      "## Task\n\n",
      task(view, overrides),
      "\n\n",
      "## Situation\n\n",
      "**",
      inline(view.title),
      "**\n\n",
      paragraph(view.text),
      "\n\n",
      note(view, overrides),
      "## Contract\n\n",
      contract(view.contract),
      "## Rendered markup\n\n",
      fence,
      "html\n",
      view.markup,
      "\n",
      fence,
      "\n\n",
      evidence(view, overrides),
      "## Checks\n\n",
      checks(overrides)
    ]
    |> IO.iodata_to_binary()
  end

  defp task(view, overrides), do: Map.get_lazy(overrides, :task, fn -> paragraph(view.task) end)

  defp note(view, overrides) do
    case Map.fetch(overrides, :situation_note) do
      {:ok, note} -> [note, "\n\n"]
      :error -> default_note(view.supporting_citations)
    end
  end

  defp default_note([]), do: []

  defp default_note(citations) do
    [
      "Authored framing; supporting evidence: ",
      citations |> Enum.map(&code_span/1) |> Enum.intersperse(", "),
      ".\n\n"
    ]
  end

  defp evidence(view, overrides),
    do: Map.get_lazy(overrides, :evidence, fn -> citations(view.citations) end)

  defp citations([]), do: "## Citations\n\nNo citations declared.\n\n"

  defp citations(rows) do
    [
      "## Citations\n\n| Kind | Id |\n| --- | --- |\n",
      Enum.map(rows, fn row ->
        ["| ", table_cell(row["kind"]), " | ", code_span(table_cell(row["id"])), " |\n"]
      end),
      "\n"
    ]
  end

  defp checks(overrides) do
    Map.get(overrides, :checks, [
      "- Capture: no-browser\n",
      "- Uncaptured and stale evidence: not-run\n",
      "- Browser checks: not-run\n",
      "- Reproducibility checks: not-run\n"
    ])
  end

  defp contract(%{"status" => "present", "declaration" => declaration}) do
    [
      "**Status: present.** Declared by `#{declaration["component"]}`.\n\n",
      doc_text(declaration["doc"]),
      "\n\nAttributes:\n\n",
      Enum.map(declaration["attrs"], &attr_row/1),
      "\n",
      slots(declaration["slots"])
    ]
  end

  defp contract(%{"status" => "missing"}) do
    "**Status: missing.** The subject declares no attrs or slots. No Contract fields are inferred from Scenario data or rendered HTML.\n\n"
  end

  defp attr_row(attr) do
    [
      "- `:#{attr["name"]}` (`:#{attr["type"]}`",
      if(attr["required"], do: ", required)", else: ")"),
      " — ",
      doc_text(attr["doc"]),
      "\n"
    ]
  end

  defp slots([]), do: "Declared slots: none.\n\n"

  defp slots(declared) do
    [
      "Declared slots:\n\n",
      Enum.map(declared, fn slot ->
        "- `:#{slot["name"]}`#{if(slot["required"], do: " (required)", else: "")} — #{doc_text(slot["doc"])}\n"
      end),
      "\n"
    ]
  end

  defp doc_text(doc) when is_binary(doc), do: paragraph(doc)
  defp doc_text(:null), do: "No documentation provided."

  defp inline(text) do
    text
    |> String.replace(~r/\s+/, " ")
    |> String.replace(~r/([\\*_`<|])/, "\\\\\\1")
  end

  defp paragraph(text) do
    text
    |> String.split(~r/\r\n|\r|\n/)
    |> Enum.map_join("\n", &neutralize/1)
  end

  defp neutralize(line) do
    line
    |> String.replace("<", "\\<")
    |> then(&Regex.replace(~r/\A(\s{0,3})([#>*+|~`=-])/, &1, "\\1\\\\\\2"))
    |> then(&Regex.replace(~r/\A(\s{0,3}\d+)([.)])/, &1, "\\1\\\\\\2"))
  end

  defp table_cell(value) when is_binary(value) do
    value
    |> String.replace("|", "\\|")
    |> String.replace(~r/[\r\n]+/, " ")
  end

  defp code_span(value) do
    value = String.replace(value, ~r/[\r\n]+/, " ")
    fence = String.duplicate("`", longest_backtick_run(value) + 1)
    pad = if String.starts_with?(value, "`") or String.ends_with?(value, "`"), do: " ", else: ""
    [fence, pad, value, pad, fence]
  end

  defp longest_backtick_run(text) do
    ~r/`+/
    |> Regex.scan(text)
    |> List.flatten()
    |> Enum.map(&byte_size/1)
    |> Enum.max(fn -> 0 end)
  end
end
