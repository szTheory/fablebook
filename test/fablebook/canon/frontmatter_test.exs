defmodule Fablebook.Canon.FrontmatterTest do
  use ExUnit.Case, async: true
  use ExUnitProperties

  alias Fablebook.Canon.Frontmatter
  alias Fablebook.Error
  alias Fablebook.Test.CanonGenerators

  @path "design/brand/glossary/shipment.md"
  @source Path.expand("../../../lib/fablebook/canon/frontmatter.ex", __DIR__)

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

  @rejections [
    {"an anchor", "---\nmeta: &x value\n---\n"},
    {"an alias", "---\nmeta: *x\n---\n"},
    {"a tag", "---\nmeta: !tag value\n---\n"},
    {"a literal block scalar", "---\nmeta: |\n---\n"},
    {"a folded block scalar", "---\nmeta: >\n---\n"},
    {"a directive", "---\n%YAML 1.2\n---\n"},
    {"a flow map", "---\nmeta: {a: b}\n---\n"},
    {"an unquoted date", "---\nreviewed: 2026-12-20\n---\n"},
    {"the YAML 1.1 boolean yes", "---\nactive: yes\n---\n"},
    {"the YAML 1.1 boolean off", "---\nactive: off\n---\n"},
    {"a duplicate key", "---\nkind: term\nkind: term\n---\n"},
    {"three-space indentation", "---\nmeta:\n   a: b\n---\n"},
    {"tab indentation", "---\nmeta:\n\ta: b\n---\n"},
    {"a missing closing delimiter", "---\nkind: term\n"},
    {"a missing opening delimiter", "kind: term\n---\n"},
    {"an ambiguous plain scalar", "---\nnote: a: b\n---\n"},
    {"an unterminated quote", "---\nnote: \"a\n---\n"},
    {"an unterminated inline list", "---\nnote: [a, b\n---\n"},
    {"an empty inline list item", "---\nnote: [a, , b]\n---\n"},
    {"a fourth nesting level", "---\na:\n  b:\n    c:\n      d: e\n---\n"},
    {"a top-level block list", "---\n- one\n- two\n---\n"}
  ]

  for {what, document} <- @rejections do
    test "fails closed on #{what}" do
      assert {:error, %Error{type: :canon_invalid, details: details}} =
               Frontmatter.parse(unquote(document), @path)

      assert %{file: @path, line: line, key: key, value: value, fix: fix} = details
      assert is_integer(line) and line > 0
      assert is_nil(key) or is_binary(key)
      assert is_nil(value) or is_binary(value) or is_number(value)
      assert is_binary(fix) and fix != ""
    end
  end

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

  test "accepts a CRLF document" do
    document = "---\r\nkind: term\r\nid: shipment\r\n---\r\nBody.\r\n"

    assert {:ok, %{data: data, body: body}} = Frontmatter.parse(document, @path)
    assert data["kind"] == "term"
    assert data["id"] == "shipment"
    assert String.starts_with?(body, "Body.")
  end

  test "a malformed document names file, line, key, value and a fix" do
    document = "---\nkind: term\nreviewed: 2026-12-20\n---\nbody\n"

    assert {:error, %Error{type: :canon_invalid, message: message, details: details}} =
             Frontmatter.parse(document, @path)

    assert is_binary(message)
    assert %{file: @path, line: 3, key: "reviewed", value: "2026-12-20", fix: fix} = details
    assert is_binary(fix) and fix != ""
  end

  test "accepts block maps, block lists, lists of flat maps, inline lists and comments" do
    document = """
    ---
    # a comment
    meta:
      a: 1
      b: true
    tags:
      - one
      - two
    people:
      - name: Ada
        role: dispatcher
      - name: Bo
        role: driver
    inline: [x, "y", 3]
    empty: []
    ---
    Body.
    """

    assert {:ok, %{data: data}} = Frontmatter.parse(document, @path)

    assert data["meta"] == %{"a" => 1, "b" => true}
    assert data["tags"] == ["one", "two"]
    assert data["inline"] == ["x", "y", 3]
    assert data["empty"] == []

    assert data["people"] == [
             %{"name" => "Ada", "role" => "dispatcher"},
             %{"name" => "Bo", "role" => "driver"}
           ]
  end

  test "rejects frontmatter over 16 KiB" do
    document = "---\nnote: \"" <> String.duplicate("a", 16_384) <> "\"\n---\n"

    assert {:error, %Error{details: %{line: 1, fix: fix}}} = Frontmatter.parse(document, @path)
    assert fix =~ "16 KiB"
  end

  test "rejects a body over 256 KiB" do
    document = "---\nkind: term\n---\n" <> String.duplicate("a", 262_145)

    assert {:error, %Error{details: %{line: 1, fix: fix}}} = Frontmatter.parse(document, @path)
    assert fix =~ "256 KiB"
  end

  test "rejects more than 128 keys in one block" do
    keys = Enum.map_join(1..129, fn number -> "k#{number}: v\n" end)
    document = "---\n" <> keys <> "---\n"

    assert {:error, %Error{details: %{fix: fix}}} = Frontmatter.parse(document, @path)
    assert fix =~ "128"
  end

  test "rejects more than 1000 list items" do
    items = Enum.map_join(1..1001, fn number -> "  - v#{number}\n" end)
    document = "---\nitems:\n" <> items <> "---\n"

    assert {:error, %Error{details: %{fix: fix}}} = Frontmatter.parse(document, @path)
    assert fix =~ "1000"
  end

  test "rejects invalid UTF-8" do
    document = "---\nnote: \"" <> <<255>> <> "\"\n---\n"

    assert {:error, %Error{details: %{file: @path, line: 1, fix: fix}}} =
             Frontmatter.parse(document, @path)

    assert fix =~ "UTF-8"
  end

  test "rejects a NUL byte" do
    document = "---\nnote: a" <> <<0>> <> "b\n---\n"

    assert {:error, %Error{details: %{file: @path, line: 1, fix: fix}}} =
             Frontmatter.parse(document, @path)

    assert fix =~ "NUL"
  end

  property "parse(encode(document)) returns the generated document" do
    check all(document <- CanonGenerators.document(), max_runs: 100) do
      assert {:ok, %{data: data}} = Frontmatter.parse(CanonGenerators.encode(document), @path)
      assert data == document
    end
  end

  test "the parser stays at or below 500 non-comment, non-blank lines" do
    count =
      @source
      |> File.read!()
      |> String.split("\n")
      |> Enum.map(&String.trim/1)
      |> Enum.reject(&(&1 == "" or String.starts_with?(&1, "#")))
      |> length()

    assert count <= 500
  end

  test "the parser creates no atoms and references no YAML library" do
    code = File.read!(@source)

    refute code =~ "to_atom"
    refute code =~ "YamlElixir"
    refute code =~ "yamerl"
  end
end
