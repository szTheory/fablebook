defmodule Fablebook.Canon.EntryTest do
  use ExUnit.Case, async: true

  alias Fablebook.Canon.Entry
  alias Fablebook.Canon.Frontmatter
  alias Fablebook.Error

  @path "design/brand/glossary/shipment.md"

  @term """
  ---
  kind: term
  id: shipment
  status: confirmed
  owner: brand
  reviewed: "2026-12-20"
  ui_label: Shipment
  ---
  A shipment is the unit a dispatcher tracks.
  """

  test "a term document becomes one validated entry end to end" do
    assert {:ok, frontmatter} = Frontmatter.parse(@term, @path)
    assert {:ok, %Entry{} = entry} = Entry.from_frontmatter(frontmatter, @path)

    assert entry.id == "shipment"
    assert entry.kind == "term"
    assert entry.status == "confirmed"
    assert entry.owner == "brand"
    assert entry.reviewed == ~D[2026-12-20]
    assert entry.layer == nil
    assert entry.file == @path
    assert entry.data["ui_label"] == "Shipment"
    assert entry.body == "A shipment is the unit a dispatcher tracks.\n"
  end

  test "a malformed document returns canon_invalid naming the file and value" do
    document = "---\nkind: term\nid: shipment\nstatus: confirmed\nowner: brand\nreviewed: 2026-12-20\n---\nbody\n"

    assert {:error, %Error{type: :canon_invalid, details: details}} =
             Frontmatter.parse(document, @path)

    assert %{file: @path, line: 6, key: "reviewed", value: "2026-12-20", fix: fix} = details
    assert is_binary(fix) and fix != ""
  end
end
