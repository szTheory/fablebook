defmodule Fablebook.Contract.CanonSourceTest do
  use ExUnit.Case, async: true

  @root Path.expand("../..", __DIR__)
  @host_root "hosts/operator"
  @provenance "hosts/operator/design/provenance.json"
  @host_token "hosts/operator/design/brand/tokens/logistify.tokens.json"
  @fixture_token "test/fixtures/canon/tokens/logistify.tokens.json"
  @fonts "hosts/operator/priv/static/assets/fonts"
  @board_module "hosts/operator/storybook/dispatch_board.ex"
  @board_css "hosts/operator/priv/static/assets/app.css"
  @book "hosts/operator/storybook/operator_book.ex"
  @canon_loader "lib/fablebook/canon.ex"
  @canon_dir "lib/fablebook/canon"
  @parser "lib/fablebook/canon/frontmatter.ex"

  @repository "https://github.com/szTheory/logistify-brand"
  @tag_name "v1.0"
  @commit "6189eb2f013496644ece948f287d69a6695c1156"
  @token_sha "dd923fffd0ed104d664f3178d4beed106131c697d3c2601b54a7efdfa8b8a563"

  @provenance_files [
    "design/brand/tokens/logistify.tokens.json",
    "priv/static/assets/fonts/logistify/Archivo-normal-400-700.woff2",
    "priv/static/assets/fonts/logistify/RedHatMono-normal-400.woff2",
    "priv/static/assets/fonts/logistify/OFL-Archivo.txt",
    "priv/static/assets/fonts/logistify/OFL-RedHatMono.txt"
  ]

  @font_files [
    "Archivo-normal-400-700.woff2",
    "OFL-Archivo.txt",
    "OFL-RedHatMono.txt",
    "RedHatMono-normal-400.woff2"
  ]

  @design_extensions [".md", ".json", ".ttf", ".txt"]
  @font_extensions [".md", ".json", ".ttf", ".txt", ".woff2"]

  @forbidden [
    {"inline style attribute", ~r/\bstyle\s*=/},
    {"inline style keyword", ~r/\bstyle:/},
    {"inline style string key", ~r/["']style["']/},
    {"inline style atom key", ~r/:style\b/},
    {"LiveView binding", ~r/\bphx-/},
    {"Fablebook chrome property", ~r/--fb-/},
    {"Signal orange light", ~r/#F0501E/i},
    {"Signal orange dark", ~r/#FF6A3D/i}
  ]

  test "provenance pins the source identity and every listed hash" do
    provenance = provenance()

    assert provenance["format"] == "fablebook-canon-provenance/v1"
    assert provenance["source"]["repository"] == @repository
    assert provenance["source"]["tag"] == @tag_name
    assert provenance["source"]["commit"] == @commit

    files = provenance["files"]
    assert Enum.sort(Enum.map(files, & &1["path"])) == Enum.sort(@provenance_files)

    for %{"path" => path, "sha256" => expected} <- files do
      actual = path |> host_path() |> File.read!() |> sha256()
      assert actual == expected, "#{path} hash drifted"
    end
  end

  test "the host token file is byte-identical to the pinned fixture copy" do
    bytes = File.read!(repo_path(@host_token))

    assert bytes == File.read!(repo_path(@fixture_token))
    assert sha256(bytes) == @token_sha
  end

  test "the copied fonts and licenses keep their source sizes and text" do
    assert File.stat!(repo_path("#{@fonts}/logistify/Archivo-normal-400-700.woff2")).size ==
             90_096

    assert File.stat!(repo_path("#{@fonts}/logistify/RedHatMono-normal-400.woff2")).size ==
             22_392

    for name <- ["OFL-Archivo.txt", "OFL-RedHatMono.txt"] do
      assert File.read!(repo_path("#{@fonts}/logistify/#{name}")) =~ "SIL Open Font License"
    end
  end

  test "fonts/logistify holds exactly the four allowlisted files" do
    assert repo_path("#{@fonts}/logistify") |> File.ls!() |> Enum.sort() == @font_files

    assert File.exists?(repo_path("#{@fonts}/OFL-SchibstedGrotesk.txt"))
    assert File.exists?(repo_path("#{@fonts}/SchibstedGrotesk-Variable.ttf"))
  end

  test "the canon surfaces contain only allowlisted file types" do
    for file <- regular_files(repo_path("#{@host_root}/design/**/*")),
        do: assert(Path.extname(file) in @design_extensions, "#{file} is not an allowlisted type")

    for file <- regular_files(repo_path("#{@fonts}/logistify/**/*")),
        do: assert(Path.extname(file) in @font_extensions, "#{file} is not an allowlisted type")
  end

  test "the provenance and the Book description keep the name-not-cleared notice" do
    provenance = provenance()

    assert Enum.any?(provenance["notices"], &(&1 =~ ~r/not cleared/i))
    assert File.read!(repo_path(@book)) =~ "not cleared for real-world use"
  end

  test "the canon loader never references the cache or writes files" do
    files = [@canon_loader | Path.wildcard(repo_path("#{@canon_dir}/*.ex"))]

    for file <- files do
      code = File.read!(file)

      for forbidden <- [
            ".cache",
            "brand_sources",
            "File.write",
            "File.rm",
            "File.cp",
            "File.mkdir",
            "File.rename"
          ] do
        refute code =~ forbidden, "#{Path.relative_to(file, @root)} references #{forbidden}"
      end
    end
  end

  test "the parser stays at or below 500 non-comment, non-blank lines" do
    count =
      @parser
      |> repo_path()
      |> File.read!()
      |> String.split("\n")
      |> Enum.reject(&(&1 == "" or String.starts_with?(String.trim_leading(&1), "#")))
      |> length()

    assert count <= 500
  end

  test "the board keeps no inline style, binding, chrome property or Signal orange" do
    source = File.read!(repo_path(@board_module))
    surfaces = [source, rendered_template(source), board_css(File.read!(repo_path(@board_css)))]

    for surface <- surfaces, {label, pattern} <- @forbidden do
      refute Regex.match?(pattern, surface), "#{label} appears in a board surface"
    end
  end

  defp provenance do
    {:ok, provenance} = @provenance |> repo_path() |> File.read!() |> JSON.decode()
    provenance
  end

  defp rendered_template(source) do
    case Regex.run(~r/~H"""(.*?)"""/s, source, capture: :all_but_first) do
      [template] -> template
      _ -> flunk("board module has no HEEx template")
    end
  end

  defp board_css(css) do
    case :binary.match(css, ".lx-board {") do
      {start, _length} -> binary_part(css, start, byte_size(css) - start)
      :nomatch -> flunk("app.css has no .lx-board block")
    end
  end

  defp regular_files(pattern) do
    pattern
    |> Path.wildcard(match_dot: true)
    |> Enum.filter(&File.regular?/1)
  end

  defp repo_path(relative), do: Path.join(@root, relative)

  defp host_path(relative), do: Path.join([@root, @host_root, relative])

  defp sha256(bytes), do: Base.encode16(:crypto.hash(:sha256, bytes), case: :lower)
end
