defmodule Fablebook.InstallDocsTest do
  use ExUnit.Case, async: true

  @root Path.expand("../..", __DIR__)
  @documents ["README.md", "usage-rules.md"]
  @cited ~r/^`(hosts\/vanilla\/[^`]+)`[^\n]*\n\n```elixir\n(.*?)\n```/ms
  @fence ~r/^```elixir$/m
  @elision "# ..."
  @definition ~r/^(defmodule|def|defp) /

  test "every elixir fence is cited with the host file it quotes" do
    for document <- @documents do
      text = read(document)
      fences = length(Regex.scan(@fence, text))
      citations = length(Regex.scan(@cited, text))

      assert fences == citations,
             "#{document} has #{fences} elixir fences but #{citations} cite a hosts/vanilla file"
    end
  end

  test "every cited fence is a faithful excerpt of the host file it cites" do
    for document <- @documents, {path, snippet} <- citations(document) do
      assert {:ok, _} = excerpt(snippet, host_lines(path)),
             "#{document} fence citing #{path} no longer matches the host"
             |> with_unmatched(snippet, path)
    end
  end

  test "the citations cover the mount, the compile wiring, a Book and a Story" do
    cited = for document <- @documents, {path, _} <- citations(document), do: path

    for required <- [
          "hosts/vanilla/mix.exs",
          "hosts/vanilla/lib/vanilla_web/router.ex",
          "hosts/vanilla/storybook/book.ex"
        ] do
      assert required in cited
    end

    assert Enum.any?(cited, &story?/1)

    for path <- Enum.uniq(cited), do: assert(File.regular?(Path.join(@root, path)), path)
  end

  test "the checker rejects a changed line and swapped lines" do
    {path, snippet} = citations("README.md") |> List.last()
    host = host_lines(path)
    lines = snippet |> normalise() |> split()

    assert {:ok, _} = excerpt(snippet, host)

    changed = List.update_at(lines, 1, &(&1 <> "x"))
    assert {:error, _} = excerpt(Enum.join(changed, "\n"), host)

    [first, second | rest] = lines
    refute first == second
    assert {:error, _} = excerpt(Enum.join([second, first | rest], "\n"), host)
  end

  test "the checker rejects a line moved out of its enclosing function" do
    {path, snippet} = Enum.find(citations("README.md"), &match?({_, "def project do" <> _}, &1))
    moved = "compilers: compilers(Mix.env()),"
    host = host_lines(path)

    assert {:ok, _} = excerpt(snippet, host)

    {before, [_ | rest]} = Enum.split_while(host, &(&1 != moved))
    {head, [deps | tail]} = Enum.split_while(rest, &(&1 != "defp deps do"))
    relocated = before ++ head ++ [deps, moved | tail]

    assert {:error, _} = excerpt(snippet, relocated)
  end

  test "the checker rejects a fence with no host line and an elision across a block edge" do
    assert {:error, _} = excerpt("# ...\n# ...", ["a"])

    snippet = "a do\n# ...\nb"

    assert {:ok, _} = excerpt(snippet, ["a do", "x do", "y", "end", "b"])
    assert {:error, _} = excerpt(snippet, ["a do", "x do", "b", "end"])
    assert {:error, _} = excerpt(snippet, ["a do", "x", "end", "b"])
  end

  test "the README and usage rules keep their release wording" do
    readme = read("README.md")
    rules = read("usage-rules.md")

    for text <- [readme, rules], phrase <- ["reserves the name", "unreleased"] do
      assert text =~ phrase
    end

    for heading <- [
          "### Fablebook cannot be mounted in a prod build",
          "## Mounting",
          "## Install and authoring"
        ] do
      assert heading in String.split(readme, "\n")
    end

    assert rules =~ "mix fablebook.bundle"
    assert rules =~ "__fablebook_book__/0"
  end

  defp read(relative), do: @root |> Path.join(relative) |> File.read!()

  defp citations(document) do
    for [_, path, snippet] <- Regex.scan(@cited, read(document)), do: {path, snippet}
  end

  defp story?(path), do: path =~ ~r{storybook/(?!book\.ex)}

  defp host_lines(path), do: path |> read() |> split()

  defp split(text) do
    text |> String.split("\n") |> Enum.map(&String.trim/1) |> Enum.reject(&(&1 == ""))
  end

  defp normalise(snippet) do
    snippet |> String.replace("my_app", "vanilla") |> String.replace("MyApp", "Vanilla")
  end

  defp excerpt(snippet, host) do
    lines = snippet |> normalise() |> split()

    segments =
      lines
      |> Enum.chunk_by(&(&1 == @elision))
      |> Enum.reject(&Enum.all?(&1, fn line -> line == @elision end))

    case segments do
      [] -> {:error, "fence quotes no host line"}
      _ -> place_all(segments, host, lines)
    end
  end

  defp place_all(segments, host, lines) do
    case place(segments, host, :anywhere) do
      :ok -> {:ok, lines}
      {:missing, line} -> {:error, line}
    end
  end

  defp place([], _host, _gap), do: :ok

  defp place([[first | _] = segment | rest], host, gap) do
    size = length(segment)

    host
    |> Enum.with_index()
    |> Enum.filter(fn {_, at} -> Enum.slice(host, at, size) == segment end)
    |> Enum.map(fn {_, at} -> at end)
    |> Enum.filter(&gap_allowed?(host, &1, gap))
    |> Enum.reduce_while({:missing, first}, fn at, missing ->
      case place(rest, Enum.drop(host, at + size), :bounded) do
        :ok -> {:halt, :ok}
        _ -> {:cont, missing}
      end
    end)
  end

  defp gap_allowed?(_host, _at, :anywhere), do: true

  defp gap_allowed?(host, at, :bounded) do
    gap = Enum.take(host, at)
    Enum.all?(gap, &(not Regex.match?(@definition, &1))) and balanced?(gap)
  end

  defp balanced?(gap) do
    Enum.count(gap, &(&1 == "do" or String.ends_with?(&1, " do"))) ==
      Enum.count(gap, &(&1 == "end"))
  end

  defp with_unmatched(message, snippet, path) do
    case excerpt(snippet, host_lines(path)) do
      {:error, line} -> "#{message}; first unmatched line: #{line}"
      _ -> message
    end
  end
end
