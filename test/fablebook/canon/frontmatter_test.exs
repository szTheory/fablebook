defmodule Fablebook.Canon.FrontmatterTest do
  use ExUnit.Case, async: true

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
  avoid:
    - consignment
  ---
  A shipment is the unit a dispatcher tracks.
  """

  test "a term document parses into data, key lines, body and body line" do
    assert {:ok, %{data: data, key_lines: key_lines, body: body, body_line: body_line}} =
             Frontmatter.parse(@term, @path)

    assert data["kind"] == "term"
    assert data["id"] == "shipment"
    assert data["reviewed"] == "2026-12-20"
    assert data["ui_label"] == "Shipment"
    assert data["avoid"] == ["consignment"]
    assert key_lines["kind"] == 2
    assert key_lines["avoid"] == 8
    assert body == "A shipment is the unit a dispatcher tracks.\n"
    assert body_line == 11
  end

  test "a malformed document names file, line, key, value and a fix" do
    document = "---\nkind: term\nreviewed: 2026-12-20\n---\nbody\n"

    assert {:error, %Error{type: :canon_invalid, message: message, details: details}} =
             Frontmatter.parse(document, @path)

    assert is_binary(message)
    assert %{file: @path, line: 3, key: "reviewed", value: "2026-12-20", fix: fix} = details
    assert is_binary(fix) and fix != ""
  end
end
