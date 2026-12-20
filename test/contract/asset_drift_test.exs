defmodule Fablebook.Contract.AssetDriftTest do
  use ExUnit.Case, async: true

  @globs ["assets/css/*.css", "assets/js/*.js"]

  test "committed assets are byte-identical to their authored sources" do
    for authored <- authored_files() do
      committed = Path.join("priv/static", Path.basename(authored))

      assert File.regular?(committed),
             "#{committed} is missing; run bin/build_chrome_assets"

      assert File.read!(committed) == File.read!(authored),
             "#{committed} drifted from #{authored}; run bin/build_chrome_assets"
    end
  end

  @tag :tmp_dir
  test "the byte comparison detects a mutated copy", %{tmp_dir: dir} do
    authored = hd(authored_files())
    copy = Path.join(dir, Path.basename(authored))

    File.cp!(authored, copy)
    File.write!(copy, File.read!(authored) <> "\n/* mutated */\n")

    refute File.read!(copy) == File.read!(authored)
  end

  defp authored_files do
    case @globs |> Enum.flat_map(&Path.wildcard/1) |> Enum.sort() do
      [] -> flunk("no authored assets matched #{inspect(@globs)}")
      files -> files
    end
  end
end
