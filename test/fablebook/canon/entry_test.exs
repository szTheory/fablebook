defmodule Fablebook.Canon.EntryTest do
  use ExUnit.Case, async: true

  alias Fablebook.Canon.Entry
  alias Fablebook.Canon.Frontmatter
  alias Fablebook.Error

  @path "design/brand/glossary/shipment.md"
  @sample_path "design/brand/term/sample.md"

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
    assert entry.key_lines == frontmatter.key_lines
    assert entry.key_lines["ui_label"] == 7
  end

  test "a malformed document returns canon_invalid naming the file and value" do
    document =
      "---\nkind: term\nid: shipment\nstatus: confirmed\nowner: brand\nreviewed: 2026-12-20\n---\nbody\n"

    assert {:error, %Error{type: :canon_invalid, details: details}} =
             Frontmatter.parse(document, @path)

    assert %{file: @path, line: 6, key: "reviewed", value: "2026-12-20", fix: fix} = details
    assert is_binary(fix) and fix != ""
  end

  for kind <- Entry.kinds() do
    test "loads a #{kind} entry" do
      entry = entry(unquote(kind), "sample")
      assert %Entry{kind: unquote(kind), id: "sample"} = entry
      assert entry.reviewed == ~D[2026-12-20]
    end
  end

  test "accepts every documented status" do
    for status <- Entry.statuses() do
      document =
        "---\nkind: term\nid: shipment\nstatus: #{status}\nowner: brand\nreviewed: \"2026-12-20\"\n---\nBody.\n"

      assert {:ok, frontmatter} = Frontmatter.parse(document, @path)
      assert {:ok, %Entry{status: ^status}} = Entry.from_frontmatter(frontmatter, @path)
    end
  end

  test "names kind when it is missing" do
    assert_missing(
      "kind",
      "---\nid: sample\nstatus: assumed\nowner: brand\nreviewed: \"2026-12-20\"\n---\n"
    )
  end

  test "names id when it is missing" do
    assert_missing(
      "id",
      "---\nkind: term\nstatus: assumed\nowner: brand\nreviewed: \"2026-12-20\"\n---\n"
    )
  end

  test "names status when it is missing" do
    assert_missing(
      "status",
      "---\nkind: term\nid: sample\nowner: brand\nreviewed: \"2026-12-20\"\n---\n"
    )
  end

  test "names owner when it is missing" do
    assert_missing(
      "owner",
      "---\nkind: term\nid: sample\nstatus: assumed\nreviewed: \"2026-12-20\"\n---\n"
    )
  end

  test "names reviewed when it is missing" do
    assert_missing(
      "reviewed",
      "---\nkind: term\nid: sample\nstatus: assumed\nowner: brand\n---\n"
    )
  end

  test "rejects an unknown kind" do
    assert {:error,
            %Error{type: :canon_invalid, details: %{key: "kind", value: "widget", fix: fix}}} =
             error(
               "---\nkind: widget\nid: sample\nstatus: assumed\nowner: brand\nreviewed: \"2026-12-20\"\n---\n",
               @sample_path
             )

    assert fix =~ "term"
  end

  test "rejects an unknown status" do
    assert {:error,
            %Error{type: :canon_invalid, details: %{key: "status", value: "maybe", fix: fix}}} =
             error(
               "---\nkind: term\nid: sample\nstatus: maybe\nowner: brand\nreviewed: \"2026-12-20\"\n---\n",
               @sample_path
             )

    assert fix =~ "confirmed"
  end

  test "rejects an id that differs from the file basename" do
    assert {:error, %Error{type: :canon_invalid, details: details}} =
             error(@term, "design/brand/glossary/consignment.md")

    assert %{key: "id", value: "shipment", fix: fix} = details
    assert fix =~ "shipment.md"
    assert fix =~ "consignment"
  end

  test "rejects an invalid calendar date" do
    document =
      "---\nkind: term\nid: sample\nstatus: assumed\nowner: brand\nreviewed: \"2026-02-30\"\n---\n"

    assert {:error,
            %Error{type: :canon_invalid, details: %{key: "reviewed", value: "2026-02-30"}}} =
             error(document, @sample_path)
  end

  test "rejects a duplicate id within one layer naming the id and both files" do
    first = entry_at("term", "shipment", "design/brand/glossary/shipment.md")
    second = entry_at("term", "shipment", "design/product/glossary/shipment.md")

    assert {:error, %Error{type: :canon_invalid, details: details}} =
             Entry.validate_set([first, second])

    assert %{file: file, key: "id", value: "shipment", fix: fix} = details
    assert file == second.file
    assert fix =~ first.file
  end

  test "validate_set accepts unique ids" do
    assert :ok =
             Entry.validate_set([
               entry("term", "shipment"),
               entry("persona", "dispatcher"),
               entry("rule", "always-confirm")
             ])
  end

  test "rejects two Sections with the same title naming both files" do
    first =
      entry_at(
        "section",
        "operator-console",
        "design/product/sections/operator-console.md",
        "title: \"Operator console\"\n"
      )

    second =
      entry_at(
        "section",
        "driver-app",
        "design/product/sections/driver-app.md",
        "title: \"Operator console\"\n"
      )

    assert {:error, %Error{type: :canon_invalid, details: details}} =
             Entry.validate_set([first, second])

    assert %{file: file, key: "title", value: "Operator console", fix: fix} = details
    assert file == second.file
    assert fix =~ first.file
    assert fix =~ "Rename or merge the Sections"
  end

  test "validate_set accepts distinct Section titles and ignores non-Section titles" do
    assert :ok =
             Entry.validate_set([
               entry_at(
                 "section",
                 "operator-console",
                 "design/product/sections/operator-console.md",
                 "title: \"Operator console\"\n"
               ),
               entry_at(
                 "section",
                 "driver-app",
                 "design/product/sections/driver-app.md",
                 "title: \"Driver app\"\n"
               ),
               entry_at(
                 "rule",
                 "status-words",
                 "design/brand/rules/status-words.md",
                 "title: \"Operator console\"\n"
               )
             ])
  end

  test "passes unknown keys through in data" do
    entry = entry("rule", "waived", "waiver:\n  reason: Product override.\n")

    assert entry.data["waiver"] == %{"reason" => "Product override."}
  end

  test "sort is deterministic under every permutation of five entries" do
    entries = [
      entry("voice", "voice"),
      entry("term", "zulu"),
      entry("term", "alpha"),
      entry("persona", "dispatcher"),
      entry("rule", "always-confirm")
    ]

    expected = [
      entry("term", "alpha"),
      entry("term", "zulu"),
      entry("persona", "dispatcher"),
      entry("rule", "always-confirm"),
      entry("voice", "voice")
    ]

    assert Entry.sort(entries) == expected

    permutations = permutations(entries)
    assert length(permutations) >= 20
    assert Enum.all?(permutations, &(Entry.sort(&1) == expected))
  end

  defp entry(kind, id, fields \\ "") do
    entry_at(kind, id, "design/brand/#{kind}/#{id}.md", fields)
  end

  defp entry_at(kind, id, path, fields \\ "") do
    document =
      "---\nkind: #{kind}\nid: #{id}\nstatus: assumed\nowner: brand\nreviewed: \"2026-12-20\"\n" <>
        fields <> "---\nBody.\n"

    assert {:ok, frontmatter} = Frontmatter.parse(document, path)
    assert {:ok, entry} = Entry.from_frontmatter(frontmatter, path)
    entry
  end

  defp error(document, path) do
    assert {:ok, frontmatter} = Frontmatter.parse(document, path)
    Entry.from_frontmatter(frontmatter, path)
  end

  defp assert_missing(key, document) do
    assert {:error, %Error{type: :canon_invalid, details: details}} =
             error(document, @sample_path)

    assert %{key: ^key, value: nil, fix: fix} = details
    assert is_binary(fix) and fix != ""
  end

  defp permutations([]), do: [[]]

  defp permutations(list) do
    for item <- list,
        rest <- permutations(List.delete(list, item)),
        do: [item | rest]
  end
end
