defmodule OperatorHost.CanonTest do
  use ExUnit.Case, async: false

  alias Fablebook.{Catalog, Error}
  alias Fablebook.Canon.{Entry, Frontmatter}

  @design Path.expand("../design", __DIR__)
  @fonts Path.expand("../priv/static/assets/fonts/logistify", __DIR__)
  @twin Path.expand("../design/brand/twins/logistify.md", __DIR__)
  @host_root Path.expand("..", __DIR__)
  @commit "6189eb2f013496644ece948f287d69a6695c1156"
  @notice "not cleared for real-world use"
  @token_hash "dd923fffd0ed104d664f3178d4beed106131c697d3c2601b54a7efdfa8b8a563"

  @required [
    {"term", "shipment"},
    {"term", "stop"},
    {"term", "route"},
    {"term", "assignment"},
    {"term", "delivery-window"},
    {"term", "delivered"},
    {"term", "failed"},
    {"term", "proof-of-delivery"},
    {"term", "recipient"},
    {"term", "shipper"},
    {"term", "carrier"},
    {"term", "pallet"},
    {"voice", "voice"},
    {"tone", "console-errors"},
    {"tone", "portal-tracking"},
    {"rule", "name"},
    {"rule", "typemark"},
    {"rule", "orange-not-status"},
    {"rule", "microcopy-plain"},
    {"rule", "status-words"},
    {"twin", "logistify"}
  ]

  setup_all do
    assert {:ok, catalog} = Catalog.build(OperatorHost.Book)
    %{canon: catalog.canon}
  end

  test "the Book declares the canon and the catalog resolves it" do
    assert OperatorHost.Book.__fablebook_book__()[:canon] == [
             brand: "design/brand",
             product: "design/product"
           ]

    assert {:ok, catalog} = Catalog.build(OperatorHost.Book)
    assert %Fablebook.Canon{} = catalog.canon
    assert MapSet.new(Enum.map(catalog.canon.entries, & &1.kind)) == MapSet.new(Entry.kinds())
  end

  test "every required brand entry exists with all fields and a non-empty body", %{canon: canon} do
    for {kind, id} <- @required do
      entry = Enum.find(canon.entries, &(&1.kind == kind and &1.id == id))
      assert entry, "missing #{kind}/#{id}"
      assert entry.status in ["assumed", "proposal"]
      assert is_binary(entry.owner) and String.trim(entry.owner) != ""
      assert %Date{} = entry.reviewed
      assert is_binary(entry.body) and String.trim(entry.body) != ""
      assert entry.id == Path.basename(entry.file, ".md")
    end
  end

  test "the persona and job ids match the source", %{canon: canon} do
    assert Enum.any?(
             canon.entries,
             &(&1.kind == "persona" and &1.id == "persona-dispatcher" and
                 &1.data["job"] == "job-dispatcher")
           )

    assert Enum.any?(canon.entries, &(&1.kind == "job" and &1.id == "job-dispatcher"))
  end

  test "the journey has five steps and two scenario references", %{canon: canon} do
    journey = Enum.find(canon.entries, &(&1.kind == "journey" and &1.id == "dispatcher-recovery"))
    assert is_list(journey.data["steps"])
    assert length(journey.data["steps"]) == 5

    scenarios =
      journey.data["steps"]
      |> Enum.map(& &1["scenario"])
      |> Enum.reject(&is_nil/1)

    assert scenarios == [
             "dispatcher_recovery/failed_shipment",
             "dispatcher_recovery/bulk_reassignment"
           ]
  end

  test "both schemes resolve every role and the heading is the product override", %{canon: canon} do
    for scheme <- ["light", "dark"] do
      roles = canon.scheme.schemes[scheme]

      assert Map.keys(roles) |> Enum.sort() == [
               "color",
               "font",
               "motion",
               "radius",
               "space",
               "type"
             ]

      for {_group, group_roles} <- roles, {_role, resolved} <- group_roles do
        assert is_binary(resolved.path)
        assert resolved.value != nil
      end
    end

    heading = canon.scheme.schemes["light"]["type"]["heading"]
    assert heading.path == "typography.heading"
    assert heading.value["fontWeight"] == 600
    assert heading.value["lineHeight"] == %{"value" => 34, "unit" => "px"}
  end

  test "the eight contrast pairs pass", %{canon: canon} do
    assert map_size(canon.contrast) == 8

    for {_pair, schemes} <- canon.contrast, {_scheme, entry} <- schemes do
      assert entry.ok?
    end
  end

  test "provenance records the source and verifies every listed file", %{canon: canon} do
    provenance = canon.provenance
    assert provenance["format"] == "fablebook-canon-provenance/v1"
    assert provenance["source"]["tag"] == "v1.0"
    assert provenance["source"]["commit"] == @commit
    assert length(provenance["files"]) == 5

    for %{"path" => relative, "sha256" => expected} <- provenance["files"] do
      bytes = File.read!(Path.expand(relative, @host_root))
      assert Base.encode16(:crypto.hash(:sha256, bytes), case: :lower) == expected
    end
  end

  test "the Book description and provenance carry the name-not-cleared notice", %{canon: canon} do
    description = OperatorHost.Book.__fablebook_book__()[:description]
    assert String.contains?(String.downcase(description), @notice)

    assert Enum.any?(canon.provenance["notices"], fn notice ->
             String.contains?(String.downcase(notice), @notice)
           end)
  end

  test "the font allowlist holds exactly the four files and leaves Schibsted in place" do
    assert File.stat!(Path.join(@fonts, "Archivo-normal-400-700.woff2")).size == 90_096
    assert File.stat!(Path.join(@fonts, "RedHatMono-normal-400.woff2")).size == 22_392
    assert File.stat!(Path.join(@fonts, "OFL-Archivo.txt")).size > 0
    assert File.stat!(Path.join(@fonts, "OFL-RedHatMono.txt")).size > 0

    files = @fonts |> File.ls!() |> Enum.sort()

    assert files == [
             "Archivo-normal-400-700.woff2",
             "OFL-Archivo.txt",
             "OFL-RedHatMono.txt",
             "RedHatMono-normal-400.woff2"
           ]

    assert Enum.all?(files, &(Path.extname(&1) in [".woff2", ".txt"]))

    fonts = Path.dirname(@fonts)
    assert File.exists?(Path.join(fonts, "SchibstedGrotesk-Variable.ttf"))
    assert File.exists?(Path.join(fonts, "OFL-SchibstedGrotesk.txt"))
  end

  test "the checked-in token file still hashes to the pinned source" do
    bytes = File.read!(Path.join(@design, "brand/tokens/logistify.tokens.json"))
    assert Base.encode16(:crypto.hash(:sha256, bytes), case: :lower) == @token_hash
  end

  test "a missing required canon file fails :canon_invalid" do
    root = Path.join("_build", "canon_missing_#{System.unique_integer([:positive])}")
    brand = Path.join(root, "brand")
    product = Path.join(root, "product")

    File.mkdir_p!(Path.join(brand, "glossary"))
    File.mkdir_p!(Path.join(brand, "tokens"))
    File.mkdir_p!(product)

    File.cp!(
      Path.join(@design, "brand/glossary/shipment.md"),
      Path.join(brand, "glossary/shipment.md")
    )

    File.cp!(
      Path.join(@design, "brand/tokens/scheme.json"),
      Path.join(brand, "tokens/scheme.json")
    )

    on_exit(fn -> File.rm_rf(root) end)

    assert {:error, %Error{type: :canon_invalid}} = Catalog.build(host_book(brand, product))
  end

  test "the Twin entry is valid UTF-8 and round-trips the German and French samples" do
    bytes = File.read!(@twin)
    assert String.valid?(bytes)

    german = "Zustellfenster: Donnerstag, 14:00 bis 16:00 Uhr MEZ"
    french = "Livraison prévue jeudi, de 14 h 00 à 16 h 00 (CET)"

    assert {:ok, parsed} = Frontmatter.parse(bytes, "design/brand/twins/logistify.md")
    assert parsed.body =~ german
    assert parsed.body =~ french

    assert {:ok, entry} =
             Entry.from_frontmatter(parsed, "design/brand/twins/logistify.md")

    assert entry.body == parsed.body
    assert entry.body =~ german
    assert entry.body =~ french
  end

  defp host_book(brand, product) do
    module = Module.concat([OperatorHost, "CanonMissing#{System.unique_integer([:positive])}"])

    Module.create(
      module,
      quote do
        def __fablebook_book__ do
          %{
            id: "canon_missing_fixture",
            title: "Canon missing fixture",
            description: "A host-local Book with a missing canon file.",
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
