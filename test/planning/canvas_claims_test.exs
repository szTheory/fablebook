defmodule Fablebook.Planning.CanvasClaimsTest do
  use ExUnit.Case, async: true

  @moduletag :planning

  @sec03_files [
    "FABLEBOOK-SEED.md",
    ".planning/PROJECT.md",
    ".planning/references/PRODUCT-REQUIREMENTS.md"
  ]
  @checklist "docs/research/QUALITY-PERF-SRE.md"
  @adr "docs/adr/0003-iframe-canvas-through-host-pipeline.md"

  test "SEC-03 lists no iframe attribute as a security control" do
    for file <- @sec03_files do
      assert sec03_violations(File.read!(file)) == [], "#{file} still carries the claim"
      assert File.read!(file) =~ "csp_nonce_assign_key"
      assert File.read!(file) =~ "frame-ancestors 'self'"
    end
  end

  test "the QUALITY-PERF-SRE checklist carries no iframe attribute recipe" do
    text = File.read!(@checklist)

    assert checklist_violations(text) == []
    assert text =~ "frame-ancestors 'self'"
    assert text =~ "nonce"
  end

  test "ADR 0003 records the per-tile default and keeps its reversal trigger" do
    text = File.read!(@adr)

    assert amendment_violations(text) == []
    assert length(Regex.scan(~r/^## Reversal trigger/m, text)) == 1
  end

  test "control: the helpers flag the removed claims" do
    seeded =
      "- [ ] **SEC-03** CSP nonces. Iframe sandbox attributes and `frame-ancestors 'self'`. (ADR 0005)"

    assert sec03_violations(seeded) != []
    assert checklist_violations("The iframe uses sandbox=\"allow-scripts\".") != []
    assert amendment_violations("# 0003\n\n## Reversal trigger\nx") != []
  end

  defp sec03_violations(text) do
    text
    |> String.split("\n")
    |> Enum.filter(&(String.contains?(&1, "SEC-03") and &1 =~ ~r/sandbox/i))
  end

  defp checklist_violations(text) do
    text |> String.split("\n") |> Enum.filter(&String.contains?(&1, "sandbox="))
  end

  defp amendment_violations(text) do
    case Regex.scan(~r/^## Amendments[^\n]*\n(.*?)(?=^## |\z)/ms, text) do
      [[_, body]] ->
        for needle <- [
              "per-tile",
              "loading=\"lazy\"",
              "Primitive and Pattern",
              "INT-20261209-04",
              "reversal trigger"
            ],
            not String.contains?(String.downcase(body), String.downcase(needle)),
            do: {:missing, needle}

      other ->
        [{:amendments_headings, length(other)}]
    end
  end
end
