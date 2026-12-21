defmodule Fablebook.Canon.SchemeTest do
  use ExUnit.Case, async: true

  alias Fablebook.Canon.Scheme
  alias Fablebook.Canon.Tokens
  alias Fablebook.Error

  @tokens "test/fixtures/canon/tokens/logistify.tokens.json"
  @scheme "test/fixtures/canon/tokens/scheme.json"
  @groups ["color", "font", "motion", "radius", "space", "type"]

  test "a scheme role resolves to the normalized token value end to end" do
    assert {:ok, loaded} = Tokens.load([@tokens])
    assert {:ok, scheme} = Scheme.load(@scheme, loaded.tokens)
    assert scheme.format == "fablebook-scheme/v1"
    assert scheme.default == "light"

    assert {:ok, %{"color" => %{"paper" => %{path: "color.light.paper", value: value}}}} =
             Scheme.resolve(scheme, "light")

    assert value.hex == "#F4F6F8"
  end

  test "both schemes resolve every role to a token of the matching type" do
    assert {:ok, loaded} = Tokens.load([@tokens])
    assert {:ok, scheme} = Scheme.load(@scheme, loaded.tokens)

    for name <- ["light", "dark"] do
      assert {:ok, groups} = Scheme.resolve(scheme, name)
      assert_roles(groups)
    end
  end

  test "light and dark declare identical group and role key sets" do
    assert {:ok, loaded} = Tokens.load([@tokens])
    assert {:ok, scheme} = Scheme.load(@scheme, loaded.tokens)

    assert {:ok, light} = Scheme.resolve(scheme, "light")
    assert {:ok, dark} = Scheme.resolve(scheme, "dark")

    for group <- @groups do
      assert light[group] |> Map.keys() |> Enum.sort() ==
               dark[group] |> Map.keys() |> Enum.sort()
    end
  end

  test "an unknown scheme fails with canon_invalid" do
    assert {:ok, loaded} = Tokens.load([@tokens])
    assert {:ok, scheme} = Scheme.load(@scheme, loaded.tokens)
    assert {:error, %Error{type: :canon_invalid}} = Scheme.resolve(scheme, "sepia")
  end

  @tag :tmp_dir
  test "a missing role fails with canon_invalid", %{tmp_dir: dir} do
    scheme = read_json(@scheme)
    color = Map.delete(scheme["schemes"]["dark"]["color"], "paper")
    dark = Map.put(scheme["schemes"]["dark"], "color", color)
    scheme = put_in(scheme, ["schemes", "dark"], dark)
    path = write_scheme(dir, scheme)

    assert {:ok, loaded} = Tokens.load([@tokens])

    assert {:error, %Error{type: :canon_invalid, details: %{group: "color"}}} =
             Scheme.load(path, loaded.tokens)
  end

  @tag :tmp_dir
  test "a role pointing at a missing token fails with canon_invalid", %{tmp_dir: dir} do
    scheme = read_json(@scheme)
    scheme = put_in(scheme, ["schemes", "light", "color", "paper"], "color.missing.paper")
    path = write_scheme(dir, scheme)

    assert {:ok, loaded} = Tokens.load([@tokens])
    assert {:error, %Error{type: :canon_invalid}} = Scheme.load(path, loaded.tokens)
  end

  @tag :tmp_dir
  test "a role with the wrong token type fails with canon_invalid", %{tmp_dir: dir} do
    scheme = read_json(@scheme)
    scheme = put_in(scheme, ["schemes", "light", "color", "paper"], "font.sans")
    path = write_scheme(dir, scheme)

    assert {:ok, loaded} = Tokens.load([@tokens])

    assert {:error, %Error{type: :canon_invalid, details: %{group: "color"}}} =
             Scheme.load(path, loaded.tokens)
  end

  @tag :tmp_dir
  test "a missing scheme file names the missing file", %{tmp_dir: dir} do
    assert {:ok, loaded} = Tokens.load([@tokens])
    path = Path.join(dir, "scheme.json")

    assert {:error, %Error{type: :canon_invalid, message: message, details: %{file: ^path}}} =
             Scheme.load(path, loaded.tokens)

    assert message =~ "missing"
  end

  @tag :tmp_dir
  test "a default that names no declared scheme fails with canon_invalid", %{tmp_dir: dir} do
    scheme = read_json(@scheme)
    scheme = Map.put(scheme, "default", "banana")
    path = write_scheme(dir, scheme)

    assert {:ok, loaded} = Tokens.load([@tokens])

    assert {:error, %Error{type: :canon_invalid, details: %{value: "banana"}}} =
             Scheme.load(path, loaded.tokens)
  end

  @tag :tmp_dir
  test "a present DTCG resolver fails closed with the deferred fix", %{tmp_dir: dir} do
    write_scheme(dir, read_json(@scheme))
    File.write!(Path.join(dir, "product.resolver.json"), "{}")

    assert {:ok, loaded} = Tokens.load([@tokens])

    assert {:error, %Error{type: :canon_invalid, details: %{fix: fix}}} =
             Scheme.load(Path.join(dir, "scheme.json"), loaded.tokens)

    assert fix == "Strict DTCG resolver support is deferred; use scheme.json"
  end

  defp assert_roles(groups) do
    assert Map.keys(groups) |> Enum.sort() == @groups

    for {_group, roles} <- groups, {_role, role} <- roles do
      assert is_binary(role.path)
      refute is_nil(role.value)
    end
  end

  defp read_json(path) do
    {:ok, decoded} = JSON.decode(File.read!(path))
    decoded
  end

  defp write_scheme(dir, scheme) do
    path = Path.join(dir, "scheme.json")
    File.write!(path, JSON.encode!(scheme))
    path
  end
end
