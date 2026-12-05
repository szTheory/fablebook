defmodule Fablebook.Bundle.PublishTest do
  use ExUnit.Case, async: true

  alias Fablebook.Bundle.Publish
  alias Fablebook.Error

  @moduletag :tmp_dir

  @artifacts %{markdown: "# Bundle\n", json: "{}\n"}
  @invalid "Output destination is invalid"
  @outside "Output destination is outside the approved bundle directory"
  @conflict "Output destination conflicts with an existing bundle"
  @symlink "Output destination contains a symlink"

  setup %{tmp_dir: tmp} do
    root = Path.join(tmp, "bundles")
    File.mkdir_p!(root)
    {:ok, tmp: tmp, root: root, context: %{root: root, cwd: tmp}}
  end

  defp rejected(result, message) do
    assert {:error, %Error{type: :path_rejected, message: ^message, details: details}} = result
    assert details == %{}
  end

  defp resolve!(output, context) do
    assert {:ok, destination} = Publish.resolve(output, context)
    destination
  end

  defp write(destination, context, extra \\ %{}),
    do: Publish.write(destination, @artifacts, Map.merge(context, extra))

  defp tree(path) do
    path |> Path.join("**") |> Path.wildcard(match_dot: true) |> Enum.sort()
  end

  describe "chain_start/2" do
    @cases [
      {"/a/b", "/a/b", "/a/b"},
      {"/a/b", "/a/b/c/d", "/a/b"},
      {"/a/b/c", "/a/b", "/a/b"},
      {"/a/x", "/a/y", "/a"},
      {"/a/b/", "/a/b/c/", "/a/b"},
      {"/", "/bundles", "/"},
      {"/a", "/b", "/"},
      {"/a/bc", "/a/b", "/a"}
    ]

    for {cwd, root, expected} <- @cases do
      test "#{cwd} and #{root} share #{expected}" do
        assert Publish.chain_start(unquote(cwd), unquote(root)) == unquote(expected)
      end
    end

    test "a relative argument is rejected by the guard, never expanded against the process directory" do
      assert_raise FunctionClauseError, fn -> Publish.chain_start("relative", "/a") end
      assert_raise FunctionClauseError, fn -> Publish.chain_start("/a", "relative") end
      assert_raise FunctionClauseError, fn -> Publish.chain_start("", "/a") end
    end
  end

  describe "resolve/2 containment" do
    test "accepts a relative and an absolute strict descendant", %{root: root, context: context} do
      assert resolve!("bundles/a", context) == Path.join(root, "a")
      assert resolve!(Path.join(root, "nested/a"), context) == Path.join(root, "nested/a")
    end

    test "absolute path outside the root is rejected", %{tmp: tmp, context: context} do
      rejected(Publish.resolve(Path.join(tmp, "elsewhere"), context), @outside)
    end

    test "relative escape above the root is rejected", %{context: context} do
      rejected(Publish.resolve("../outside", context), @outside)
    end

    test "a sibling that only shares the root prefix is rejected", %{context: context} do
      rejected(Publish.resolve("bundles-extra/a", context), @outside)
    end

    test "the root itself is not a destination", %{root: root, context: context} do
      rejected(Publish.resolve("bundles", context), @outside)
      rejected(Publish.resolve("bundles/", context), @outside)
      rejected(Publish.resolve(root, context), @outside)
    end

    test "leaving the root and re-entering it lexically is rejected", %{context: context} do
      rejected(Publish.resolve("bundles/../bundles/a", context), @outside)
      rejected(Publish.resolve("bundles/a/../../bundles/b", context), @outside)
    end

    test "NUL, blank and non-binary outputs are invalid", %{context: context} do
      rejected(Publish.resolve("bundles/a" <> <<0>>, context), @invalid)
      rejected(Publish.resolve("", context), @invalid)
      rejected(Publish.resolve("   ", context), @invalid)
      rejected(Publish.resolve(nil, context), @invalid)
      rejected(Publish.resolve(~c"bundles/a", context), @invalid)
    end

    test "a symlinked parent is rejected", %{tmp: tmp, root: root, context: context} do
      outside = Path.join(tmp, "outside")
      File.mkdir_p!(outside)
      File.ln_s!(outside, Path.join(root, "link"))

      rejected(Publish.resolve("bundles/link/a", context), @symlink)
    end

    test "a dangling symlink at the destination is rejected", %{
      tmp: tmp,
      root: root,
      context: context
    } do
      File.ln_s!(Path.join(tmp, "nowhere"), Path.join(root, "a"))

      rejected(Publish.resolve("bundles/a", context), @symlink)
    end

    test "a symlinked root is rejected", %{tmp: tmp} do
      real = Path.join(tmp, "real")
      linked = Path.join(tmp, "linked")
      File.mkdir_p!(real)
      File.ln_s!(real, linked)

      rejected(Publish.resolve("linked/a", %{root: linked, cwd: tmp}), @symlink)
    end

    test "a regular file in the chain is rejected", %{root: root, context: context} do
      File.write!(Path.join(root, "file"), "x")

      rejected(Publish.resolve("bundles/file/a", context), @outside)
    end

    test "a root outside the working directory resolves through the shared ancestor", %{tmp: tmp} do
      cwd = Path.join(tmp, "work")
      root = Path.join(tmp, "out/bundles")
      File.mkdir_p!(cwd)
      context = %{root: root, cwd: cwd}

      assert resolve!("../out/bundles/a", context) == Path.join(root, "a")
      assert resolve!(Path.join(root, "a"), context) == Path.join(root, "a")
      rejected(Publish.resolve("../out/bundles", context), @outside)
      rejected(Publish.resolve("../elsewhere/a", context), @outside)
    end

    test "a symlink between the shared ancestor and the root is rejected", %{tmp: tmp} do
      cwd = Path.join(tmp, "work")
      real = Path.join(tmp, "real")
      File.mkdir_p!(cwd)
      File.mkdir_p!(Path.join(real, "bundles"))
      File.ln_s!(real, Path.join(tmp, "out"))
      context = %{root: Path.join(tmp, "out/bundles"), cwd: cwd}

      rejected(Publish.resolve("../out/bundles/a", context), @symlink)
    end
  end

  describe "write/3" do
    test "publishes exactly the two files", %{root: root, context: context} do
      destination = resolve!("bundles/a", context)

      assert :ok = write(destination, context)
      assert File.read!(Path.join(destination, "BUNDLE.md")) == @artifacts.markdown
      assert File.read!(Path.join(destination, "bundle.json")) == @artifacts.json
      assert File.ls!(destination) |> Enum.sort() == ["BUNDLE.md", "bundle.json"]
      assert File.ls!(root) == ["a"]
    end

    test "creates missing parent directories inside the root", %{root: root, context: context} do
      destination = resolve!("bundles/deep/er/a", context)

      assert :ok = write(destination, context)
      assert File.regular?(Path.join(root, "deep/er/a/BUNDLE.md"))
    end

    test "a destination outside the root is rejected again at write time", %{
      tmp: tmp,
      context: context
    } do
      before = tree(tmp)

      rejected(write(Path.join(tmp, "elsewhere"), context), @outside)
      rejected(write(context.root, context), @outside)
      assert tree(tmp) == before
    end

    test "a symlink planted after resolve is caught by the chain re-run", %{
      tmp: tmp,
      root: root,
      context: context
    } do
      destination = resolve!("bundles/link/a", context)
      outside = Path.join(tmp, "outside")
      File.mkdir_p!(outside)
      File.ln_s!(outside, Path.join(root, "link"))

      rejected(write(destination, context), @symlink)
      assert File.ls!(outside) == []
    end

    test "a relative destination is rejected by the guard", %{context: context} do
      assert_raise FunctionClauseError, fn -> write("bundles/a", context) end
    end

    test "a differing existing destination is rejected and its bytes are unchanged", %{
      root: root,
      context: context
    } do
      destination = Path.join(root, "a")
      File.mkdir_p!(destination)
      File.write!(Path.join(destination, "BUNDLE.md"), "sentinel md")
      File.write!(Path.join(destination, "bundle.json"), "sentinel json")

      rejected(write(destination, context), @conflict)
      assert File.read!(Path.join(destination, "BUNDLE.md")) == "sentinel md"
      assert File.read!(Path.join(destination, "bundle.json")) == "sentinel json"
      assert File.ls!(root) == ["a"]
    end

    test "an existing directory with an extra file is a conflict", %{root: root, context: context} do
      destination = Path.join(root, "a")
      File.mkdir_p!(destination)
      File.write!(Path.join(destination, "BUNDLE.md"), @artifacts.markdown)
      File.write!(Path.join(destination, "bundle.json"), @artifacts.json)
      File.write!(Path.join(destination, "extra.txt"), "x")

      rejected(write(destination, context), @conflict)
      assert File.read!(Path.join(destination, "extra.txt")) == "x"
    end

    test "an empty existing directory is a conflict", %{root: root, context: context} do
      destination = Path.join(root, "a")
      File.mkdir_p!(destination)

      rejected(write(destination, context), @conflict)
      assert File.ls!(destination) == []
    end

    test "a symlinked artifact file is a conflict and its target is untouched", %{
      tmp: tmp,
      root: root,
      context: context
    } do
      destination = Path.join(root, "a")
      target = Path.join(tmp, "real.md")
      File.mkdir_p!(destination)
      File.write!(target, @artifacts.markdown)
      File.ln_s!(target, Path.join(destination, "BUNDLE.md"))
      File.write!(Path.join(destination, "bundle.json"), @artifacts.json)

      rejected(write(destination, context), @conflict)
      assert File.read!(target) == @artifacts.markdown
    end

    test "an existing regular file at the destination is rejected", %{
      root: root,
      context: context
    } do
      destination = Path.join(root, "a")
      File.write!(destination, "sentinel")

      assert {:error, %Error{type: :path_rejected}} = write(destination, context)
      assert File.read!(destination) == "sentinel"
    end

    test "an identical rerun is a successful no-op that leaves inodes unchanged", %{
      root: root,
      context: context
    } do
      destination = Path.join(root, "a")
      assert :ok = write(destination, context)

      inodes = fn ->
        for path <- [
              destination,
              Path.join(destination, "BUNDLE.md"),
              Path.join(destination, "bundle.json")
            ] do
          File.stat!(path).inode
        end
      end

      before = inodes.()
      assert :ok = write(destination, context)
      assert inodes.() == before
      assert File.ls!(root) == ["a"]
    end
  end

  describe "write/3 staged verify" do
    test "verify sees both staged files read back", %{root: root, context: context} do
      test = self()

      verify = fn name, bytes ->
        send(test, {:verified, name, bytes})
        :ok
      end

      assert :ok = write(Path.join(root, "a"), context, %{verify: verify})
      assert_received {:verified, "BUNDLE.md", "# Bundle\n"}
      assert_received {:verified, "bundle.json", "{}\n"}
    end

    test "a failing verify publishes nothing and leaves no stage directory", %{
      root: root,
      context: context
    } do
      failure = Error.new(:invalid_scenario, "nope", %{stage: :redact})
      verify = fn _name, _bytes -> {:error, failure} end

      assert {:error, ^failure} = write(Path.join(root, "a"), context, %{verify: verify})
      assert File.ls!(root) == []
    end

    test "a failure on the second staged file still publishes nothing", %{
      root: root,
      context: context
    } do
      verify = fn
        "bundle.json", _bytes -> {:error, :secret}
        _name, _bytes -> :ok
      end

      assert {:error, %Error{type: :invalid_scenario, details: %{stage: :verify, rule: :secret}}} =
               write(Path.join(root, "a"), context, %{verify: verify})

      assert File.ls!(root) == []
    end

    test "a raising or malformed verify fails closed", %{root: root, context: context} do
      for verify <- [fn _, _ -> raise "boom" end, fn _, _ -> :maybe end] do
        assert {:error, %Error{type: :invalid_scenario, details: %{stage: :verify}}} =
                 write(Path.join(root, "a"), context, %{verify: verify})

        assert File.ls!(root) == []
      end
    end

    test "an identical existing destination is verified too", %{root: root, context: context} do
      destination = Path.join(root, "a")
      assert :ok = write(destination, context)

      assert {:error, %Error{details: %{stage: :verify, rule: :path}}} =
               write(destination, context, %{verify: fn _, _ -> {:error, :path} end})
    end
  end

  describe "write/3 and resolve/2 edges" do
    test "an identical existing destination passes a verify that accepts it", %{
      root: root,
      context: context
    } do
      destination = Path.join(root, "a")
      assert :ok = write(destination, context)
      test = self()

      verify = fn name, _bytes ->
        send(test, {:verified, name})
        :ok
      end

      assert :ok = write(destination, context, %{verify: verify})
      assert_received {:verified, "BUNDLE.md"}
      assert_received {:verified, "bundle.json"}
    end

    test "an existing destination that differs in only one file is a conflict", %{
      root: root,
      context: context
    } do
      for {name, markdown, json} <- [
            {"markdown", "# Changed\n", @artifacts.json},
            {"json", @artifacts.markdown, "{\"changed\":true}\n"}
          ] do
        destination = Path.join(root, name)
        File.mkdir_p!(destination)
        File.write!(Path.join(destination, "BUNDLE.md"), markdown)
        File.write!(Path.join(destination, "bundle.json"), json)

        rejected(write(destination, context), @conflict)
        assert File.read!(Path.join(destination, "BUNDLE.md")) == markdown
        assert File.read!(Path.join(destination, "bundle.json")) == json
      end
    end

    test "a verify error that is neither an atom nor an error value names only the stage", %{
      root: root,
      context: context
    } do
      assert {:error, %Error{type: :invalid_scenario, details: details}} =
               write(Path.join(root, "a"), context, %{verify: fn _, _ -> {:error, "text"} end})

      assert details == %{stage: :verify}
      assert File.ls!(root) == []
    end

    test "leaving the project directory and re-entering it lexically is rejected", %{
      tmp: tmp,
      context: context
    } do
      rejected(Publish.resolve("../#{Path.basename(tmp)}/bundles/a", context), @outside)
    end

    test "a project directory that is not a directory is rejected at write time", %{tmp: tmp} do
      file = Path.join(tmp, "plain-file")
      File.write!(file, "x")
      root = Path.join(file, "bundles")

      rejected(write(Path.join(root, "a"), %{root: root, cwd: file}), @outside)
    end

    test "a directory swapped for a file during verification is caught before publishing", %{
      tmp: tmp,
      root: root,
      context: context
    } do
      parent = Path.join(root, "p")

      verify = fn
        "bundle.json", _bytes ->
          File.rename!(parent, Path.join(tmp, "moved"))
          File.write!(parent, "not a directory")
          :ok

        _name, _bytes ->
          :ok
      end

      rejected(write(Path.join(parent, "a"), context, %{verify: verify}), @outside)
      assert File.read!(parent) == "not a directory"
    end

    test "a directory swapped for a symlink during verification is caught before publishing", %{
      tmp: tmp,
      root: root,
      context: context
    } do
      outside = Path.join(tmp, "outside")
      File.mkdir_p!(outside)
      parent = Path.join(root, "p")

      verify = fn
        "bundle.json", _bytes ->
          File.rename!(parent, Path.join(tmp, "moved"))
          File.ln_s!(outside, parent)
          :ok

        _name, _bytes ->
          :ok
      end

      rejected(write(Path.join(parent, "a"), context, %{verify: verify}), @symlink)
      assert File.ls!(outside) == []
    end
  end
end
