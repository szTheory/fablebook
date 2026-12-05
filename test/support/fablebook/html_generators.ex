defmodule Fablebook.Test.HTMLGenerators do
  @moduledoc false

  import StreamData

  @containers ~w(div section article span em strong)
  @voids ~w(br hr img input)
  @attribute_names ~w(class title data-x aria-label lang role disabled hidden)
  @value_chars Enum.concat([?a..?z, [?\s, ?>, ?<, ?=, ?/, ?0]])

  def fragment, do: list_of(tree_node(), max_length: 4) |> map(&render_all/1)

  def void_elements, do: @voids

  defp tree_node do
    tree(leaf(), fn child ->
      one_of([container(child), bullets(child), definitions(child)])
    end)
  end

  defp leaf do
    one_of([
      map(text(), &{:text, &1}),
      map({member_of(@voids), attributes(), boolean()}, fn {tag, attrs, slash?} ->
        {:void, tag, attrs, slash?}
      end),
      map(string(?a..?z, min_length: 1, max_length: 6), &{:comment, &1})
    ])
  end

  defp container(child) do
    map({member_of(@containers), attributes(), list_of(child, max_length: 3)}, fn {tag, attrs,
                                                                                   kids} ->
      {:el, tag, attrs, kids}
    end)
  end

  defp bullets(child) do
    map({attributes(), list_of(child, min_length: 1, max_length: 3)}, fn {attrs, kids} ->
      {:el, "ul", attrs, Enum.map(kids, &{:el, "li", [], [&1]})}
    end)
  end

  defp definitions(child) do
    map(
      {attributes(), list_of({member_of(~w(dt dd)), child}, min_length: 1, max_length: 3)},
      fn {attrs, kids} ->
        {:el, "dl", attrs, Enum.map(kids, fn {tag, kid} -> {:el, tag, [], [kid]} end)}
      end
    )
  end

  defp text do
    map({string(?a..?z, min_length: 1, max_length: 5), string(?a..?z, max_length: 5)}, fn {a, b} ->
      if b == "", do: a, else: a <> " " <> b
    end)
  end

  defp attributes do
    uniq_list_of({member_of(@attribute_names), maybe(value())},
      uniq_fun: &elem(&1, 0),
      max_length: 3
    )
  end

  defp maybe(generator), do: one_of([constant(nil), generator])

  defp value do
    {string(@value_chars, max_length: 8), member_of([nil, "\"", "'"])}
    |> map(fn
      {chars, nil} -> chars
      {chars, mark} -> chars <> mark <> "q"
    end)
  end

  defp render_all(nodes), do: nodes |> Enum.map(&render/1) |> IO.iodata_to_binary()

  defp render({:text, text}), do: text
  defp render({:comment, text}), do: ["<!--", text, "-->"]

  defp render({:void, tag, attrs, slash?}),
    do: ["<", tag, render_attributes(attrs), if(slash?, do: "/>", else: ">")]

  defp render({:el, tag, attrs, kids}),
    do: ["<", tag, render_attributes(attrs), ">", Enum.map(kids, &render/1), "</", tag, ">"]

  defp render_attributes(attrs), do: Enum.map(attrs, &render_attribute/1)

  defp render_attribute({name, nil}), do: [?\s, name]

  defp render_attribute({name, value}) do
    mark = if String.contains?(value, "\""), do: "'", else: "\""
    [?\s, name, "=", mark, value, mark]
  end
end
