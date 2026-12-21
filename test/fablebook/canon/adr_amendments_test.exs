defmodule Fablebook.Canon.AdrAmendmentsTest do
  use ExUnit.Case, async: true

  @root Path.expand("../../..", __DIR__)
  @canon_adr "docs/adr/0012-canon-format.md"
  @host_adr "docs/adr/0020-host-apps-dogfood.md"

  @canon_heading "## Amendment (Phase 27 canon foundation, 2026-12-20)"
  @host_heading "## Amendment (Phase 27 topology, 2026-12-20)"
  @phase_26_heading "## Amendment (Phase 26 host consumption, 2026-12-20)"

  @canon_clauses [
    "product/journeys/<id>.md",
    "supersedes the 2026-10-28",
    "five story-qualified steps",
    "unresolved scenario id as a warning",
    "DTCG 2025.10 compatibility profile",
    "colorSpace",
    "components",
    "*.resolver.json",
    "16 numeric `contrast`",
    "color.contrast-pairs.<pair>.<scheme>",
    "only documented source deviation",
    "$extensions",
    "fablebook-scheme/v1",
    "fails closed",
    "typography.heading",
    "weight 600",
    "line height 34px",
    "waiver",
    "weight 700",
    "line height 1.2",
    "--lx-*",
    "--fb-*",
    "deterministic function of the Book declaration, the compiled modules and the canon files",
    "no process",
    "never reads a runtime `.cache/` path",
    "strict YAML subset",
    "500-line reversal trigger"
  ]

  @host_clauses [
    "one Logistify Book",
    "Operator console",
    "Driver app",
    "one product canon layered over the brand canon",
    "three-Book split remains directional",
    "Journey cannot reference a Scenario in another Book"
  ]

  test "ADR 0012 records the Phase 27 canon decisions exactly once" do
    text = normalized(@canon_adr)

    assert occurrences(text, @canon_heading) == 1

    for clause <- @canon_clauses do
      assert text =~ clause, "ADR 0012 is missing: #{clause}"
    end
  end

  test "ADR 0020 records the Phase 27 topology exactly once" do
    text = normalized(@host_adr)

    assert occurrences(text, @host_heading) == 1

    for clause <- @host_clauses do
      assert text =~ clause, "ADR 0020 is missing: #{clause}"
    end
  end

  test "ADR 0012 keeps the strict subset and the reversal trigger" do
    text = normalized(@canon_adr)

    assert text =~ "strict YAML subset"
    assert text =~ "The YAML subset parser exceeds 500 lines"
  end

  test "ADR 0020 keeps the Phase 26 amendment verbatim" do
    assert normalized(@host_adr) =~ @phase_26_heading
  end

  test "the docs scan is order-independent" do
    text = normalized(@canon_adr)

    assert Enum.all?(@canon_clauses, &(text =~ &1))
    assert text =~ @canon_heading
  end

  defp normalized(relative) do
    relative
    |> read()
    |> String.replace(~r/\s+/, " ")
  end

  defp occurrences(text, needle), do: length(String.split(text, needle)) - 1

  defp read(relative), do: @root |> Path.join(relative) |> File.read!()
end
