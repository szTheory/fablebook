defmodule Fablebook.Canon.CatalogIntegrationTest do
  use ExUnit.Case, async: false

  alias Fablebook.{Catalog, Error}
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

    module = malformed_book(brand, product)

    assert {:error,
            %Error{
              type: :canon_invalid,
              details: %{file: _, line: _, key: _, value: _, fix: _}
            }} = Catalog.build(module)
  end

  defp entry?(entries, kind, id), do: Enum.any?(entries, &(&1.kind == kind and &1.id == id))

  defp malformed_book(brand, product) do
    module =
      Module.concat([Fablebook.CanonFixtures, "Malformed#{System.unique_integer([:positive])}"])

    Module.create(
      module,
      quote do
        def __fablebook_book__ do
          %{
            id: "malformed_fixture",
            title: "Malformed fixture",
            description: "A compiled Book with a malformed canon file.",
            path: "/admin/dev/fablebook",
            story_modules: [],
            canon: [brand: unquote(brand), product: unquote(product)]
          }
        end
      end,
      Macro.Env.location(__ENV__)
    )

    module
  end
end
