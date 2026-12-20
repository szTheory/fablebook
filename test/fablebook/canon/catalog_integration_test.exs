defmodule Fablebook.Canon.CatalogIntegrationTest do
  use ExUnit.Case, async: false

  alias Fablebook.{Catalog, Error}
  alias Fablebook.Canon
  alias Fablebook.CanonFixtures

  test "a canon-backed Book resolves the canon onto the Catalog" do
    assert {:ok, catalog} = Catalog.build(CanonFixtures.Book)
    assert %Fablebook.Canon{} = canon = catalog.canon

    assert entry?(canon.entries, "term", "shipment")
    assert entry?(canon.entries, "twin", "acme")
    assert entry?(canon.entries, "persona", "persona-dispatcher")
    assert entry?(canon.entries, "job", "job-dispatcher")
    assert entry?(canon.entries, "section", "operator-console")
    assert entry?(canon.entries, "journey", "dispatcher-recovery")

    assert is_map(canon.tokens)
    assert is_map(canon.scheme)
    assert is_map(canon.contrast)
    assert is_map(canon.provenance)
    assert map_size(canon.digests) > 0
  end

  test "the product layer overrides the brand rule and token with waivers" do
    assert {:ok, catalog} = Catalog.build(CanonFixtures.Book)
    canon = catalog.canon

    rule = Enum.find(canon.entries, &(&1.kind == "rule" and &1.id == "orange-not-status"))
    assert rule.status == "proposal"
    assert rule.data["waiver"]["reason"] != ""

    heading = canon.scheme.schemes["light"]["type"]["heading"]
    assert heading.path == "typography.heading"
    assert heading.value["fontWeight"] == 600
  end

  test "a Book without canon resolves the canon to nil" do
    assert {:ok, catalog} = Catalog.build(CanonFixtures.CanonlessBook)
    assert catalog.canon == nil
  end

  test "a malformed canon file surfaces :canon_invalid through Catalog.build/1" do
    root = "test/fixtures/tmp_canon_malformed_#{System.unique_integer([:positive])}"
    brand = Path.join(root, "brand")
    product = Path.join(root, "product")

    File.mkdir_p!(brand)
    File.mkdir_p!(product)

    File.write!(
      Path.join(brand, "bad.md"),
      "---\nkind: term\nid: bad\nstatus: assumed\nowner: \"Fablebook\"\nreviewed: 2026-12-20\n---\nA malformed entry.\n"
    )

    on_exit(fn -> File.rm_rf(root) end)

    module = canon_book(brand, product)

    assert {:error,
            %Error{
              type: :canon_invalid,
              details: %{file: _, line: _, key: _, value: _, fix: _}
            }} = Catalog.build(module)
  end

  test "membership includes canon digests and changes when a canon file changes" do
    dir = "test/fixtures/tmp_canon_membership_#{System.unique_integer([:positive])}"
    File.mkdir_p!(Path.join(dir, "canon"))
    File.cp_r!("test/fixtures/canon/brand", Path.join([dir, "canon", "brand"]))
    File.cp_r!("test/fixtures/canon/product", Path.join([dir, "canon", "product"]))
    File.cp!("test/fixtures/canon/provenance.json", Path.join([dir, "canon", "provenance.json"]))
    on_exit(fn -> File.rm_rf(dir) end)

    module = canon_book(Path.join([dir, "canon", "brand"]), Path.join([dir, "canon", "product"]))

    assert {:ok, before} = Catalog.membership(module)

    canon_keys =
      before
      |> Map.keys()
      |> Enum.filter(&is_binary/1)
      |> Enum.filter(&String.starts_with?(&1, "canon:"))

    assert canon_keys != []

    file = Path.join([dir, "canon", "brand", "glossary", "shipment.md"])
    File.write!(file, String.replace(File.read!(file), "One consignment", "Two consignments"))

    assert {:ok, after_membership} = Catalog.membership(module)
    key = "canon:" <> file
    assert before[key] != after_membership[key]
  end

  test "catalog stop metadata keeps exactly the documented keys" do
    handler = "canon-stop-#{System.unique_integer([:positive])}"

    :telemetry.attach(
      handler,
      [:fablebook, :catalog, :build, :stop],
      fn _event, _measurements, metadata, pid -> send(pid, {:canon_stop, metadata}) end,
      self()
    )

    on_exit(fn -> :telemetry.detach(handler) end)

    assert {:ok, _catalog} = Catalog.load(CanonFixtures.Book, "compile")
    assert_receive {:canon_stop, metadata}, 1_000

    assert Map.keys(metadata) --
             [
               :build_id,
               :source,
               :outcome,
               :story_count,
               :scenario_count,
               :telemetry_span_context
             ] == []
  end

  test "unsafe canon declarations are rejected before any read" do
    for canon <- [
          [brand: "/etc", product: "x"],
          [brand: "../x", product: "x"],
          [brand: "a/./b", product: "x"],
          [brand: "a" <> <<0>> <> "b", product: "x"],
          [brand: 1, product: "x"]
        ] do
      module = canon_book_from(canon)
      assert {:error, %Error{type: :path_rejected}} = Catalog.build(module)
    end
  end

  test "entries are ordered and concurrent loads are equal" do
    declaration = %{
      brand: "test/fixtures/canon/brand",
      product: "test/fixtures/canon/product"
    }

    assert {:ok, canon} = Canon.load(declaration)
    assert canon.entries == Fablebook.Canon.Entry.sort(canon.entries)

    results =
      1..8
      |> Task.async_stream(fn _ -> Canon.load(declaration) end, ordered: true, timeout: 5_000)
      |> Enum.map(fn {:ok, result} -> result end)

    assert Enum.all?(results, &(&1 == {:ok, canon}))
  end

  test "the canon modules read only checked-in files and never write" do
    paths = ["lib/fablebook/canon.ex" | Path.wildcard("lib/fablebook/canon/*.ex")]
    source = Enum.map_join(paths, "\n", &File.read!/1)

    for forbidden <- [
          ".cache",
          "brand_sources",
          "File.write",
          "File.rm",
          "File.cp",
          "File.mkdir",
          "File.rename"
        ] do
      refute source =~ forbidden, "canon source must not contain #{forbidden}"
    end
  end

  defp entry?(entries, kind, id), do: Enum.any?(entries, &(&1.kind == kind and &1.id == id))

  defp canon_book(brand, product), do: canon_book_from(brand: brand, product: product)

  defp canon_book_from(canon) do
    module = Module.concat([Fablebook.CanonFixtures, "Book#{System.unique_integer([:positive])}"])

    Module.create(
      module,
      quote do
        def __fablebook_book__ do
          %{
            id: "canon_fixture",
            title: "Canon fixture",
            description: "A compiled Book with a declared canon.",
            path: "/admin/dev/fablebook",
            story_modules: [],
            canon: unquote(canon)
          }
        end
      end,
      Macro.Env.location(__ENV__)
    )

    module
  end
end
