defmodule Fablebook.StorybookValueLintTest do
  @moduledoc false

  use ExUnit.Case, async: true

  @patterns [
    {~r/#[0-9a-fA-F]{3,6}\b/, "#f0501e"},
    {~r/\brgba?\(/, "rgba(0, 0, 0, 0.5)"},
    {~r/\bhsla?\(/, "hsl(20, 80%, 50%)"},
    {~r/\b\d+(?:\.\d+)?px\b/, "13px"},
    {~r/\b\d+(?:\.\d+)?rem\b/, "1.5rem"}
  ]

  test "operator screen modules carry no raw color or length literal" do
    paths = Path.wildcard("hosts/operator/storybook/*.ex")
    assert paths != [], "no operator screen modules matched hosts/operator/storybook/*.ex"
    hits = scan(paths, @patterns)

    assert hits == [], "raw color or length literal found: #{Enum.join(hits, ", ")}"
  end

  test "every pattern matches its own sample" do
    for {pattern, sample} <- @patterns do
      assert Regex.match?(pattern, sample), "#{inspect(pattern)} misses #{sample}"
    end
  end

  defp scan(paths, patterns) do
    for path <- paths,
        {line, number} <- path |> File.read!() |> String.split("\n") |> Enum.with_index(1),
        Enum.any?(patterns, fn {pattern, _sample} -> Regex.match?(pattern, line) end),
        do: "#{path}:#{number}"
  end
end
