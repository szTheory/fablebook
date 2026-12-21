defmodule Fablebook.Canon.ProvenanceTest do
  use ExUnit.Case, async: false

  alias Fablebook.Canon.Provenance
  alias Fablebook.Error

  @fixture "test/fixtures/canon/provenance.json"
  @base "test/fixtures"
  @commit String.duplicate("0", 40)
  @zero_hash String.duplicate("0", 64)

  test "the fixture provenance verifies every listed file under the host root" do
    assert {:ok, provenance} = Provenance.load(@fixture, @base)
    assert provenance["format"] == "fablebook-canon-provenance/v1"
    assert provenance["source"]["commit"] == @commit
    assert length(provenance["files"]) == 2

    assert Enum.any?(
             provenance["notices"],
             &String.contains?(String.downcase(&1), "not cleared")
           )
  end

  test "a mismatched hash fails and names the file" do
    overrides = %{
      "files" => [%{"path" => "canon/brand/tokens/acme.tokens.json", "sha256" => @zero_hash}]
    }

    with_temp_provenance(overrides, fn path ->
      assert {:error,
              %Error{
                type: :canon_invalid,
                details: %{file: "canon/brand/tokens/acme.tokens.json"}
              }} = Provenance.load(path, @base)
    end)
  end

  test "a missing listed file fails" do
    overrides = %{
      "files" => [%{"path" => "canon/brand/tokens/missing.json", "sha256" => @zero_hash}]
    }

    with_temp_provenance(overrides, fn path ->
      assert {:error, %Error{type: :canon_invalid}} = Provenance.load(path, @base)
    end)
  end

  test "absolute, parent, current, NUL and tilde paths are rejected" do
    for unsafe <- [
          "/etc/passwd",
          "../secret",
          "canon/./brand",
          "canon/brand" <> <<0>>,
          "~/secret"
        ] do
      overrides = %{"files" => [%{"path" => unsafe, "sha256" => @zero_hash}]}

      with_temp_provenance(overrides, fn path ->
        assert {:error, %Error{type: :path_rejected}} = Provenance.load(path, @base)
      end)
    end
  end

  test "a commit that is not a 40-character lowercase hex SHA is rejected" do
    overrides = %{
      "source" => %{
        "repository" => "https://example.invalid/x",
        "tag" => "v1.0",
        "commit" => "abc"
      }
    }

    with_temp_provenance(overrides, fn path ->
      assert {:error, %Error{type: :canon_invalid, details: %{value: "abc"}}} =
               Provenance.load(path, @base)
    end)
  end

  test "notices must include the name-not-cleared notice" do
    overrides = %{
      "files" => [
        %{
          "path" => "canon/brand/tokens/acme.tokens.json",
          "sha256" => token_hash()
        }
      ],
      "notices" => ["A generic notice."]
    }

    with_temp_provenance(overrides, fn path ->
      assert {:error, %Error{type: :canon_invalid}} = Provenance.load(path, @base)
    end)
  end

  test "a symlink component is rejected" do
    dir = "test/fixtures/tmp_provenance_symlink_#{System.unique_integer([:positive])}"
    File.mkdir_p!(dir)
    on_exit(fn -> File.rm_rf(dir) end)

    File.write!(Path.join(dir, "real.txt"), "payload")
    File.ln_s!(Path.join(dir, "real.txt"), Path.join(dir, "link.txt"))

    hash = Base.encode16(:crypto.hash(:sha256, "payload"), case: :lower)
    path = Path.join(dir, "provenance.json")
    File.write!(path, JSON.encode!(base_provenance(%{"files" => [file_entry("link.txt", hash)]})))

    assert {:error, %Error{type: :path_rejected}} = Provenance.load(path, dir)
  end

  defp with_temp_provenance(overrides, fun) do
    dir = "test/fixtures/tmp_provenance_#{System.unique_integer([:positive])}"
    File.mkdir_p!(dir)
    path = Path.join(dir, "provenance.json")
    File.write!(path, JSON.encode!(base_provenance(overrides)))

    try do
      fun.(path)
    after
      File.rm_rf(dir)
    end
  end

  defp base_provenance(overrides) do
    Map.merge(
      %{
        "format" => "fablebook-canon-provenance/v1",
        "source" => %{
          "repository" => "https://example.invalid/x",
          "tag" => "v1.0",
          "commit" => @commit
        },
        "files" => [],
        "entries" => [],
        "notices" => ["This name is not cleared for real-world use."]
      },
      overrides
    )
  end

  defp file_entry(path, hash), do: %{"path" => path, "sha256" => hash}

  defp token_hash do
    :crypto.hash(:sha256, File.read!("test/fixtures/canon/brand/tokens/acme.tokens.json"))
    |> Base.encode16(case: :lower)
  end
end
