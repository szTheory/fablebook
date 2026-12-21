defmodule Fablebook.Canon.LayersTest do
  use ExUnit.Case, async: true

  alias Fablebook.Canon.{Entry, Layers}
  alias Fablebook.Error

  @reviewed ~D[2026-12-20]

  test "a product entry replaces the same kind and id and the result is sorted" do
    brand = layer([entry("rule", "b"), entry("term", "a")])

    product =
      layer([
        entry("rule", "b", status: "proposal", data: %{"waiver" => %{"reason" => "narrow"}})
      ])

    assert {:ok, %{entries: entries}} = Layers.merge(brand, product)
    assert Enum.map(entries, &{&1.kind, &1.id}) == [{"term", "a"}, {"rule", "b"}]
    assert Enum.find(entries, &(&1.kind == "rule")).status == "proposal"
  end

  test "an entry override without a waiver fails and names the file" do
    brand = layer([entry("rule", "x")])
    product = layer([entry("rule", "x", status: "proposal")])

    assert {:error, %Error{type: :canon_invalid, details: %{file: "rule/x.md", id: "x"}}} =
             Layers.merge(brand, product)
  end

  test "an entry override with an empty waiver reason fails" do
    brand = layer([entry("rule", "x")])

    product =
      layer([entry("rule", "x", data: %{"waiver" => %{"reason" => "   "}})])

    assert {:error, %Error{type: :canon_invalid}} = Layers.merge(brand, product)
  end

  test "a token override without a waiver fails and names the path" do
    brand = %{entries: [], tokens: %{"typography.heading" => %{value: 700}}, waivers: %{}}
    product = %{entries: [], tokens: %{"typography.heading" => %{value: 600}}, waivers: %{}}

    assert {:error, %Error{type: :canon_invalid, details: %{path: "typography.heading"}}} =
             Layers.merge(brand, product)
  end

  test "a token override with a waiver replaces the value" do
    brand = %{entries: [], tokens: %{"typography.heading" => %{value: 700}}, waivers: %{}}

    product = %{
      entries: [],
      tokens: %{"typography.heading" => %{value: 600}},
      waivers: %{"typography.heading" => "Approved by the UI-SPEC."}
    }

    assert {:ok, %{tokens: tokens}} = Layers.merge(brand, product)
    assert tokens["typography.heading"] == %{value: 600}
  end

  test "a product list value replaces rather than appends" do
    brand = %{entries: [], tokens: %{"font.sans" => %{value: ["Archivo"]}}, waivers: %{}}

    product = %{
      entries: [],
      tokens: %{"font.sans" => %{value: ["Acme Sans"]}},
      waivers: %{"font.sans" => "The product swaps the family."}
    }

    assert {:ok, %{tokens: tokens}} = Layers.merge(brand, product)
    assert tokens["font.sans"] == %{value: ["Acme Sans"]}
  end

  test "a brand entry with no product counterpart is kept" do
    brand = layer([entry("term", "keep")])
    product = layer([])

    assert {:ok, %{entries: entries}} = Layers.merge(brand, product)
    assert Enum.map(entries, & &1.id) == ["keep"]
  end

  defp layer(entries), do: %{entries: entries, tokens: %{}, waivers: %{}}

  defp entry(kind, id, opts \\ []) do
    %Entry{
      id: id,
      kind: kind,
      status: Keyword.get(opts, :status, "assumed"),
      owner: "Fablebook",
      reviewed: @reviewed,
      layer: Keyword.get(opts, :layer, "brand"),
      file: Keyword.get(opts, :file, "#{kind}/#{id}.md"),
      data: Keyword.get(opts, :data, %{}),
      body: Keyword.get(opts, :body, "body")
    }
  end
end
