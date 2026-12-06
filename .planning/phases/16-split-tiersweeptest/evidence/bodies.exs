defmodule Bodies do
  @skip_attrs [:tag, :moduletag, :doc, :moduledoc, :describetag]

  def main(["rows", out | rest]) do
    {groups, wholes, files} = parse_rows_args(rest, %{}, [], [])
    rows = Enum.flat_map(files, &file_rows(&1, groups, wholes))
    keys = Enum.map(rows, &Enum.drop(&1, -1))

    case keys -- Enum.uniq(keys) do
      [] -> :ok
      dup -> fail("duplicate keys: #{inspect(Enum.uniq(dup))}")
    end

    File.write!(out, rows |> Enum.map(&Enum.join(&1, "\t")) |> Enum.sort() |> Enum.join("\n") |> Kernel.<>("\n"))

    for kind <- ~w(T H A M) do
      IO.puts("#{kind}: #{Enum.count(rows, &(hd(&1) == kind))}")
    end
  end

  def main(["compare", before, after_ | rest]) do
    {changed, added} = parse_compare_args(rest, [], [])
    b = load(before)
    a = load(after_)
    removed = for {k, _} <- b, not Map.has_key?(a, k), do: k
    new = for {k, _} <- a, not Map.has_key?(b, k), do: k
    diff = for {k, h} <- b, Map.has_key?(a, k), a[k] != h, do: k

    print("removed", removed)
    print("changed", diff)
    print("added", new)

    unlisted_changed = diff -- changed
    vacuous = for k <- changed, k not in diff, do: k
    unlisted_added = for k <- new, not Enum.any?(added, &String.starts_with?(k, &1)), do: k
    print("unlisted changed", unlisted_changed)
    print("vacuous allowance", vacuous)
    print("unlisted added", unlisted_added)

    if removed == [] and unlisted_changed == [] and vacuous == [] and unlisted_added == [] do
      IO.puts("COMPARE OK")
    else
      IO.puts("COMPARE FAILED")
      System.halt(1)
    end
  end

  defp parse_rows_args(["--group", spec | t], g, w, f) do
    [name, mod] = String.split(spec, "=", parts: 2)
    parse_rows_args(t, Map.put(g, mod, name), w, f)
  end

  defp parse_rows_args(["--whole", list | t], g, w, f),
    do: parse_rows_args(t, g, w ++ String.split(list, ","), f)

  defp parse_rows_args([file | t], g, w, f), do: parse_rows_args(t, g, w, f ++ [file])
  defp parse_rows_args([], g, w, f), do: {g, w, f}

  defp parse_compare_args(["--changed", k | t], c, a), do: parse_compare_args(t, [tabs(k) | c], a)
  defp parse_compare_args(["--added", k | t], c, a), do: parse_compare_args(t, c, [tabs(k) | a])
  defp parse_compare_args([], c, a), do: {c, a}

  defp tabs(s), do: String.replace(s, "\\t", "\t")

  defp load(path) do
    path
    |> File.read!()
    |> String.split("\n", trim: true)
    |> Map.new(fn line ->
      parts = String.split(line, "\t")
      {key, [hash]} = Enum.split(parts, -1)
      {Enum.join(key, "\t"), hash}
    end)
  end

  defp print(label, keys) do
    for k <- Enum.sort(keys), do: IO.puts("#{label}: #{String.replace(k, "\t", " | ")}")
  end

  defp fail(msg) do
    IO.puts(:stderr, msg)
    System.halt(1)
  end

  defp hash(ast) do
    ast
    |> Macro.prewalk(&Macro.update_meta(&1, fn _ -> [] end))
    |> then(&:erlang.term_to_binary(&1, [:deterministic]))
    |> then(&:crypto.hash(:sha256, &1))
    |> Base.encode16(case: :lower)
  end

  defp file_rows(file, groups, wholes) do
    ast = file |> File.read!() |> Code.string_to_quoted!()

    modules =
      case ast do
        {:__block__, _, items} -> items
        item -> [item]
      end

    {rows, _} =
      Enum.flat_map_reduce(modules, %{}, fn
        {:defmodule, _, [{:__aliases__, _, parts}, [do: body]]} = form, counters ->
          mod = Enum.join(parts, ".")
          group = Map.get(groups, mod, mod)
          module_rows(form, body, mod, group, mod in wholes, counters)

        _, counters ->
          {[], counters}
      end)

    rows
  end

  defp module_rows(form, body, _mod, group, whole?, counters) do
    items =
      case body do
        {:__block__, _, list} -> list
        item -> [item]
      end

    tests =
      body
      |> Macro.prewalk([], fn
        {:test, _, [name | _]} = node, acc -> {node, [["T", test_name(name), hash(node)] | acc]}
        node, acc -> {node, acc}
      end)
      |> elem(1)
      |> Enum.reverse()

    {defs_attrs, counters} =
      Enum.flat_map_reduce(items, counters, fn
        {kind, _, [head, rest]}, c when kind in [:def, :defp] ->
          item_row(c, {:h, group, head_key(head)}, ["H", group], fn n -> "#{head_key(head)}##{n}" end,
            hash({:def, [], [head, rest]}))

        {kind, _, [head]}, c when kind in [:def, :defp] ->
          item_row(c, {:h, group, head_key(head)}, ["H", group], fn n -> "#{head_key(head)}##{n}" end,
            hash({:def, [], [head]}))

        {:@, _, [{name, _, [_ | _]}]} = node, c when name not in @skip_attrs ->
          item_row(c, {:a, group, name}, ["A", group], fn n -> "#{name}##{n}" end, hash(node))

        _, c ->
          {[], c}
      end)

    whole = if whole?, do: [["M", group, hash(form)]], else: []
    {tests ++ defs_attrs ++ whole, counters}
  end

  defp item_row(counters, ckey, prefix, keyfun, h) do
    n = Map.get(counters, ckey, 0)
    {[prefix ++ [keyfun.(n), h]], Map.put(counters, ckey, n + 1)}
  end

  defp test_name(name) when is_binary(name), do: name
  defp test_name(other), do: Macro.to_string(other)

  defp head_key({:when, _, [head | _]}), do: head_key(head)
  defp head_key({name, _, args}) when is_list(args), do: "#{name}/#{length(args)}"
  defp head_key({name, _, nil}), do: "#{name}/0"
end

Bodies.main(System.argv())
