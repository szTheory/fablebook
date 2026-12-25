defmodule Fablebook.Canon.CatalogIntegrationTest do
  use ExUnit.Case, async: false

  alias Fablebook.Canon
  alias Fablebook.Canon.Entry
  alias Fablebook.CanonFixtures
  alias Fablebook.{Catalog, Error}

  setup_all do
    dir = "test/fixtures/tmp_canon_journey"
    File.rm_rf!(dir)
    File.mkdir_p!(dir)
    File.cp_r!("test/fixtures/canon/brand", Path.join(dir, "brand"))
    File.cp_r!("test/fixtures/canon/product", Path.join(dir, "product"))
    File.cp!("test/fixtures/canon/provenance.json", Path.join(dir, "provenance.json"))
    File.mkdir_p!(Path.join([dir, "product", "journeys"]))

    File.write!(
      Path.join([dir, "product", "journeys", "dispatcher-recovery.md"]),
      """
      ---
      kind: journey
      id: dispatcher-recovery
      status: proposal
      owner: "Fablebook"
      reviewed: "2026-12-20"
      title: "Dispatcher recovery"
      job: "job-dispatcher"
      provenance: ["persona-dispatcher"]
      steps:
        - title: "Find the failed shipment"
          scenario: "journey_fixture/fixture_step"
      ---
      A driver reports a failed stop so the dispatcher can reassign the shipment.
      """
    )

    on_exit(fn -> File.rm_rf(dir) end)
    :ok
  end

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

  test "the canon journey resolves its step against the built Story" do
    assert {:ok, catalog} = Catalog.build(CanonFixtures.Book)
    assert [%{id: "dispatcher-recovery", steps: [step]}] = catalog.journeys
    assert step.number == 1
    assert step.title == "Find the failed shipment"
    assert step.scenario.story_id == "journey_fixture"
    assert step.scenario.id == "fixture_step"

    assert {:ok, again} = Catalog.build(CanonFixtures.Book)
    assert again.journeys == catalog.journeys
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
    root = "test/fixtures/tmp_canon_malformed"
    File.rm_rf!(root)
    File.mkdir_p!(Path.join(root, "brand"))
    File.mkdir_p!(Path.join(root, "product"))
    on_exit(fn -> File.rm_rf(root) end)

    File.write!(
      Path.join([root, "brand", "bad.md"]),
      "---\nkind: term\nid: bad\nstatus: assumed\nowner: \"Fablebook\"\nreviewed: 2026-12-20\n---\nA malformed entry.\n"
    )

    assert {:error,
            %Error{
              type: :canon_invalid,
              details: %{file: _, line: _, key: _, value: _, fix: _}
            }} = Catalog.build(CanonFixtures.MalformedBook)
  end

  test "a top-level block list surfaces :canon_invalid through Catalog.build/1" do
    root = "test/fixtures/tmp_canon_list"
    File.rm_rf!(root)
    File.mkdir_p!(Path.join(root, "brand"))
    File.mkdir_p!(Path.join(root, "product"))
    on_exit(fn -> File.rm_rf(root) end)

    File.write!(Path.join([root, "brand", "list.md"]), "---\n- one\n- two\n---\n")

    assert {:error,
            %Error{
              type: :canon_invalid,
              details: %{file: _, line: _, key: _, value: _, fix: _}
            }} = Catalog.build(CanonFixtures.ListCanonBook)
  end

  test "a brand and product Section with the same title fail :canon_invalid" do
    dir = "test/fixtures/tmp_canon_duplicate_section"
    File.rm_rf!(dir)
    File.mkdir_p!(Path.join(dir, "canon"))
    File.cp_r!("test/fixtures/canon/brand", Path.join([dir, "canon", "brand"]))
    File.cp_r!("test/fixtures/canon/product", Path.join([dir, "canon", "product"]))
    File.cp!("test/fixtures/canon/provenance.json", Path.join([dir, "canon", "provenance.json"]))
    on_exit(fn -> File.rm_rf(dir) end)

    File.mkdir_p!(Path.join([dir, "canon", "brand", "sections"]))

    File.write!(
      Path.join([dir, "canon", "brand", "sections", "brand-console.md"]),
      "---\nkind: section\nid: brand-console\nstatus: assumed\nowner: brand\nreviewed: \"2026-12-20\"\ntitle: \"Operator console\"\n---\nA brand Section.\n"
    )

    assert {:error,
            %Error{
              type: :canon_invalid,
              details: %{key: "title", value: "Operator console", fix: fix}
            }} =
             Canon.load(%{brand: "#{dir}/canon/brand", product: "#{dir}/canon/product"})

    assert fix =~ "brand/sections/brand-console.md"
  end

  test "a resolver under the product token root fails closed" do
    root = "test/fixtures/tmp_canon_resolver"
    File.rm_rf!(root)
    File.mkdir_p!(Path.join([root, "brand", "tokens"]))
    File.mkdir_p!(Path.join([root, "product", "tokens"]))
    File.write!(Path.join([root, "product", "tokens", "product.resolver.json"]), "{}")
    on_exit(fn -> File.rm_rf(root) end)

    assert {:error, %Error{type: :canon_invalid, details: %{fix: fix}}} =
             Canon.load(%{brand: "#{root}/brand", product: "#{root}/product"})

    assert fix == "Strict DTCG resolver support is deferred; use scheme.json"
  end

  test "membership includes canon digests and changes when a canon file changes" do
    dir = "test/fixtures/tmp_canon_membership"
    File.rm_rf!(dir)
    File.mkdir_p!(Path.join(dir, "canon"))
    File.cp_r!("test/fixtures/canon/brand", Path.join([dir, "canon", "brand"]))
    File.cp_r!("test/fixtures/canon/product", Path.join([dir, "canon", "product"]))
    File.cp!("test/fixtures/canon/provenance.json", Path.join([dir, "canon", "provenance.json"]))
    on_exit(fn -> File.rm_rf(dir) end)

    assert {:ok, before} = Catalog.membership(CanonFixtures.MembershipBook)

    canon_keys =
      before
      |> Map.keys()
      |> Enum.filter(&(is_binary(&1) and String.starts_with?(&1, "canon:")))

    assert canon_keys != []

    file = Path.join([dir, "canon", "brand", "glossary", "shipment.md"])
    File.write!(file, String.replace(File.read!(file), "One consignment", "Two consignments"))

    assert {:ok, after_membership} = Catalog.membership(CanonFixtures.MembershipBook)
    key = "canon:" <> file
    assert before[key] != after_membership[key]

    waivers = Path.join([dir, "canon", "product", "waivers.json"])
    File.write!(waivers, String.replace(File.read!(waivers), "narrows", "keeps"))

    assert {:ok, after_waivers} = Catalog.membership(CanonFixtures.MembershipBook)
    waiver_key = "canon:" <> waivers
    assert after_membership[waiver_key] != after_waivers[waiver_key]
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
    for book <- [
          CanonFixtures.AbsoluteCanonBook,
          CanonFixtures.ParentCanonBook,
          CanonFixtures.CurrentCanonBook,
          CanonFixtures.NulCanonBook,
          CanonFixtures.TildeCanonBook,
          CanonFixtures.NonBinaryCanonBook
        ] do
      assert {:error, %Error{type: :path_rejected}} = Catalog.build(book)
    end
  end

  test "a tilde canon declaration is rejected before any read" do
    assert {:error, %Error{type: :path_rejected}} = Canon.load(%{brand: "~/x", product: "~/y"})
  end

  test "entries are ordered and concurrent loads are equal" do
    declaration = %{
      brand: "test/fixtures/canon/brand",
      product: "test/fixtures/canon/product"
    }

    assert {:ok, canon} = Canon.load(declaration)
    assert canon.entries == Entry.sort(canon.entries)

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
end
