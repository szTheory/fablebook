defmodule Fablebook.Canon.TokensTest do
  use ExUnit.Case, async: true

  alias Fablebook.Bundle.JSON, as: BundleJSON
  alias Fablebook.Canon.Tokens
  alias Fablebook.Error

  @tracer "test/fixtures/canon/tokens/tracer.tokens.json"
  @source "test/fixtures/canon/tokens/logistify.tokens.json"
  @synthetic "test/fixtures/canon/tokens/synthetic.tokens.json"
  @cycle "test/fixtures/canon/tokens/synthetic-cycle.tokens.json"
  @source_sha "dd923fffd0ed104d664f3178d4beed106131c697d3c2601b54a7efdfa8b8a563"

  test "a token file loads and normalizes an object color end to end" do
    assert {:ok, %{tokens: tokens, raw: raw, digests: digests}} = Tokens.load([@tracer])

    assert %{
             color_space: "srgb",
             components: [0.9569, 0.9647, 0.9725],
             alpha: nil,
             hex: "#F4F6F8"
           } = tokens["color.light.paper"].value

    assert %{"color" => %{"light" => _}} = raw
    assert Map.has_key?(digests, @tracer)
    assert byte_size(digests[@tracer]) == 64
  end

  test "the checked-in token fixture is the pinned source byte for byte" do
    assert :crypto.hash(:sha256, File.read!(@source)) |> Base.encode16(case: :lower) ==
             @source_sha
  end

  test "the real token set loads every documented type and the failed status color" do
    assert {:ok, %{tokens: tokens}} = Tokens.load([@source])

    assert tokens["color.light.paper"].value.hex == "#F4F6F8"
    assert tokens["color.status.failed.text-light"].value.hex == "#A8231C"
    assert tokens["font.sans"].type == "fontFamily"
    assert tokens["typography.heading"].type == "typography"
    assert tokens["dimension.space.3"].type == "dimension"
    assert tokens["motion.duration.press"].type == "duration"
    assert tokens["motion.easing.enter"].type == "cubicBezier"
    assert tokens["font.width-condensed"].type == "number"
  end

  test "digests map every loaded file to its own SHA-256" do
    assert {:ok, %{digests: digests}} = Tokens.load([@tracer, @synthetic])

    assert Map.keys(digests) |> Enum.sort() == Enum.sort([@tracer, @synthetic])
    assert Enum.all?(Map.values(digests), &String.match?(&1, ~r/\A[0-9a-f]{64}\z/))
  end

  test "$extensions survive structurally with group inheritance" do
    assert {:ok, %{tokens: tokens}} = Tokens.load([@synthetic])

    expected = %{"com.example.note" => "group extension", "com.example.order" => 1}
    assert tokens["palette.paper"].extensions == expected
    assert tokens["palette.alias"].extensions == expected
    assert tokens["spacing.small"].extensions == %{"com.example.note" => "token extension"}
    assert tokens["palette.paper"].description == "Group-level type and description."
  end

  test "$extensions round-trip as canonical sorted-key bytes" do
    assert {:ok, %{raw: raw}} = Tokens.load([@synthetic])
    assert Tokens.canonical(raw) == BundleJSON.encode(raw)
    assert String.ends_with?(Tokens.canonical(raw), "\n")
  end

  test "an alias resolves against the merged set and keeps its alias string" do
    assert {:ok, %{tokens: tokens}} = Tokens.load([@synthetic])

    alias_token = tokens["palette.alias"]
    assert alias_token.alias == "palette.paper"
    assert alias_token.value == "{palette.paper}"
    assert alias_token.type == "color"
    assert alias_token.resolved == tokens["palette.paper"].value
  end

  @tag :tmp_dir
  test "an alias may point at a token supplied by resolve_against", %{tmp_dir: dir} do
    brand = %{
      "brand.paper" => %{
        path: "brand.paper",
        type: "color",
        value: %{
          color_space: "srgb",
          components: [1.0, 1.0, 1.0],
          alpha: nil,
          hex: "#FFFFFF",
          css: "#FFFFFF"
        },
        alias: nil,
        resolved: nil
      }
    }

    product = %{"product" => %{"alias" => %{"$type" => "color", "$value" => "{brand.paper}"}}}
    path = write_tokens(dir, "product.tokens.json", product)

    assert {:ok, %{tokens: tokens}} = Tokens.load([path], resolve_against: brand)
    assert tokens["product.alias"].resolved == brand["brand.paper"].value
    refute Map.has_key?(tokens, "brand.paper")
  end

  test "a two-link alias cycle fails with invalid_token_set" do
    assert {:error, %Error{type: :invalid_token_set, details: %{fix: fix}}} =
             Tokens.load([@cycle])

    assert is_binary(fix) and fix != ""
  end

  test "an alias chain of 16 links resolves and 17 fails" do
    assert {:ok, _tokens} = Tokens.resolve_aliases(alias_chain(16))
    assert {:error, %Error{type: :invalid_token_set}} = Tokens.resolve_aliases(alias_chain(17))
  end

  test "a missing alias target fails with invalid_token_set" do
    tokens = %{"a" => token("a", "{missing}")}
    assert {:error, %Error{type: :invalid_token_set}} = Tokens.resolve_aliases(tokens)
  end

  test "an srgb component outside 0..1 fails with invalid_token_set" do
    assert {:error, %Error{type: :invalid_token_set}} =
             Tokens.normalize_color(%{
               "colorSpace" => "srgb",
               "components" => [1.2, 0.5, 0.5],
               "hex" => "#FFFFFF"
             })
  end

  test "an alpha outside 0..1 fails with invalid_token_set" do
    assert {:error, %Error{type: :invalid_token_set}} =
             Tokens.normalize_color(%{
               "colorSpace" => "srgb",
               "components" => [1, 1, 1],
               "alpha" => 1.5
             })
  end

  test "a hex that disagrees with its components fails with invalid_token_set" do
    assert {:error, %Error{type: :invalid_token_set}} =
             Tokens.normalize_color(%{
               "colorSpace" => "srgb",
               "components" => [0.9569, 0.9647, 0.9725],
               "hex" => "#000000"
             })
  end

  test "a string color normalizes to the same shape as an object color" do
    assert {:ok, color} = Tokens.normalize_color("#F4F6F8")

    assert color == %{
             color_space: "srgb",
             components: [0.9569, 0.9647, 0.9725],
             alpha: nil,
             hex: "#F4F6F8",
             css: "#F4F6F8"
           }
  end

  @tag :tmp_dir
  test "a token file over 1 MiB fails before decoding", %{tmp_dir: dir} do
    path = Path.join(dir, "huge.tokens.json")
    File.write!(path, String.duplicate(" ", 1_048_577))
    assert {:error, %Error{type: :invalid_token_set}} = Tokens.load([path])
  end

  @tag :tmp_dir
  test "nesting deeper than 32 levels fails", %{tmp_dir: dir} do
    deep =
      Enum.reduce(1..34, %{"leaf" => %{"$type" => "number", "$value" => 1}}, fn index, acc ->
        %{"g#{index}" => acc}
      end)

    path = write_tokens(dir, "deep.tokens.json", deep)
    assert {:error, %Error{type: :invalid_token_set}} = Tokens.load([path])
  end

  @tag :tmp_dir
  test "a token at path depth 32 loads and depth 33 fails", %{tmp_dir: dir} do
    at_depth = fn groups ->
      Enum.reduce(1..groups, %{"leaf" => %{"$type" => "number", "$value" => 1}}, fn index, acc ->
        %{"g#{index}" => acc}
      end)
    end

    allowed = write_tokens(dir, "depth32.tokens.json", at_depth.(31))
    deep = write_tokens(dir, "depth33.tokens.json", at_depth.(32))

    assert {:ok, _loaded} = Tokens.load([allowed])
    assert {:error, %Error{type: :invalid_token_set}} = Tokens.load([deep])
  end

  @tag :tmp_dir
  test "more than 10,000 tokens fails", %{tmp_dir: dir} do
    many =
      for index <- 1..10_001, into: %{} do
        {"t#{index}", %{"$type" => "number", "$value" => index}}
      end

    path = write_tokens(dir, "many.tokens.json", many)
    assert {:error, %Error{type: :invalid_token_set}} = Tokens.load([path])
  end

  @tag :tmp_dir
  test "a numeric contrast is accepted only under color.contrast-pairs.<pair>.<scheme>", %{
    tmp_dir: dir
  } do
    allowed =
      write_tokens(dir, "allowed.tokens.json", %{
        "color" => %{"contrast-pairs" => %{"body" => %{"light" => %{"contrast" => 14.78}}}}
      })

    rejected =
      write_tokens(dir, "rejected.tokens.json", %{
        "color" => %{"light" => %{"contrast" => 14.78}}
      })

    assert {:ok, _loaded} = Tokens.load([allowed])
    assert {:error, %Error{type: :invalid_token_set}} = Tokens.load([rejected])
  end

  @tag :tmp_dir
  test "an unknown $type fails with invalid_token_set", %{tmp_dir: dir} do
    path =
      write_tokens(dir, "unknown.tokens.json", %{
        "x" => %{"$type" => "hologram", "$value" => 1}
      })

    assert {:error, %Error{type: :invalid_token_set}} = Tokens.load([path])
  end

  @tag :tmp_dir
  test "a value outside its type fails with invalid_token_set", %{tmp_dir: dir} do
    path =
      write_tokens(dir, "wrong.tokens.json", %{
        "x" => %{"$type" => "number", "$value" => "one"}
      })

    assert {:error, %Error{type: :invalid_token_set}} = Tokens.load([path])
  end

  @tag :tmp_dir
  test "an alias with an unknown declared $type fails with invalid_token_set", %{tmp_dir: dir} do
    path =
      write_tokens(dir, "alias-type.tokens.json", %{
        "palette" => %{
          "paper" => %{"$type" => "color", "$value" => "#FFFFFF"},
          "alias" => %{"$type" => "hologram", "$value" => "{palette.paper}"}
        }
      })

    assert {:error, %Error{type: :invalid_token_set}} = Tokens.load([path])
  end

  @tag :tmp_dir
  test "a color alias to a non-color token fails with invalid_token_set", %{tmp_dir: dir} do
    path =
      write_tokens(dir, "alias-mismatch.tokens.json", %{
        "palette" => %{
          "count" => %{"$type" => "number", "$value" => 1},
          "alias" => %{"$type" => "color", "$value" => "{palette.count}"}
        }
      })

    assert {:error, %Error{type: :invalid_token_set}} = Tokens.load([path])
  end

  @tag :tmp_dir
  test "a non-object $extensions fails with invalid_token_set", %{tmp_dir: dir} do
    path =
      write_tokens(dir, "extensions.tokens.json", %{
        "x" => %{"$type" => "number", "$value" => 1, "$extensions" => "nope"}
      })

    assert {:error, %Error{type: :invalid_token_set}} = Tokens.load([path])
  end

  @tag :tmp_dir
  test "an unknown $ key fails with invalid_token_set", %{tmp_dir: dir} do
    path =
      write_tokens(dir, "unknown-key.tokens.json", %{
        "x" => %{"$type" => "number", "$value" => 1, "$root" => true}
      })

    assert {:error, %Error{type: :invalid_token_set}} = Tokens.load([path])
  end

  test "tokens.ex performs reads only" do
    source = File.read!("lib/fablebook/canon/tokens.ex")
    refute source =~ "File.write"
    refute source =~ "File.cp"
    refute source =~ "File.rm"
    refute source =~ "File.mkdir"
    refute source =~ "File.rename"
    refute source =~ ".cache"
  end

  defp write_tokens(dir, name, term) do
    path = Path.join(dir, name)
    File.write!(path, JSON.encode!(term))
    path
  end

  defp alias_chain(links) do
    terminal = token("t#{links}", nil)

    aliases =
      for index <- 0..(links - 1), into: %{} do
        target = "t#{index + 1}"
        {"t#{index}", token("t#{index}", "{#{target}}")}
      end

    Map.put(aliases, terminal.path, terminal)
  end

  defp token(path, value) do
    %{
      path: path,
      type: "number",
      value: value || 1,
      description: nil,
      extensions: nil,
      deprecated: nil,
      raw: %{},
      alias: if(is_binary(value), do: String.slice(value, 1, byte_size(value) - 2)),
      resolved: nil
    }
  end
end
