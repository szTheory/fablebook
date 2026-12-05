defmodule Mix.Tasks.Fablebook.BundleTest do
  use ExUnit.Case, async: false
  use ExUnitProperties

  @moduletag :tmp_dir

  alias Fablebook.Bundle.Redact
  alias Fablebook.BundleFixtures.Echo
  alias Fablebook.Error
  alias Fablebook.Test.SecretSamples
  alias Mix.Tasks.Fablebook.Bundle

  @selector "bundle_fixture/journeys/badge/ready"
  @hooked "bundle_fixture_hooked/badge/marked"
  @failing "bundle_fixture_failing_hook/badge/failing"
  @echo "bundle_fixture_secrets/card/echo"
  @shared_alpha "bundle_fixture_shared/alpha/badge/ready"
  @shared_beta "bundle_fixture_shared/beta/badge/ready"
  @forms "bundle_fixture_forms/order_form/filled"
  @clip "bundle_fixture_forms/clip/playing"

  setup do
    previous = Mix.shell()
    Mix.shell(Mix.Shell.Process)

    on_exit(fn ->
      Mix.shell(previous)
      System.delete_env(Echo.env_name())
    end)
  end

  defp run(args), do: Bundle.run(args)

  defp out(%{tmp_dir: tmp_dir}, name \\ "out"), do: Path.join(tmp_dir, name)

  defp read(dir),
    do: {File.read!(Path.join(dir, "BUNDLE.md")), File.read!(Path.join(dir, "bundle.json"))}

  defp default_destination(path),
    do: Path.join([File.cwd!(), "_build/fablebook/bundles", path])

  defp cwd_literal?(secret), do: secret in ["uniquespace", "buildspace"]

  defp reference(text), do: SecretSamples.numeric_reference(text)

  describe "writing" do
    test "one compiled Scenario is written as the two bundle files", context do
      dir = out(context)
      run([@selector, "--out", dir])

      assert_received {:mix_shell, :info, ["Bundle written"]}
      assert File.ls!(dir) |> Enum.sort() == ["BUNDLE.md", "bundle.json"]

      {markdown, json} = read(dir)
      data = :json.decode(json)

      assert data["schema"] == "fablebook.bundle/1"
      assert data["capture"] == "no-browser"
      assert data["checks"]["browser"] == "not-run"

      assert data["ids"] == %{
               "book" => "bundle_fixture",
               "story" => "journeys/badge",
               "scenario" => "ready"
             }

      assert markdown =~ "no-browser"
    end

    test "a Story id containing a slash resolves from a four-segment selector", context do
      run([@selector, "--out", out(context)])
      {_markdown, json} = read(out(context))

      assert :json.decode(json)["ids"]["story"] == "journeys/badge"
    end

    test "an identical repeat is a no-op and a differing destination is refused", context do
      dir = out(context)
      run([@selector, "--out", dir])
      inode = File.stat!(Path.join(dir, "BUNDLE.md")).inode
      run([@selector, "--out", dir])

      assert File.stat!(Path.join(dir, "BUNDLE.md")).inode == inode

      other = out(context, "other")
      File.mkdir_p!(other)
      File.write!(Path.join(other, "BUNDLE.md"), "keep")
      File.write!(Path.join(other, "bundle.json"), "keep")

      assert_raise Mix.Error, ~r/Output destination/, fn ->
        run([@selector, "--out", other])
      end

      assert File.read!(Path.join(other, "BUNDLE.md")) == "keep"
    end

    test "the default destination is keyed by Book, Story and Scenario", _context do
      destination = default_destination("bundle_fixture/journeys/badge/ready")
      File.rm_rf!(destination)
      on_exit(fn -> File.rm_rf!(destination) end)

      run([@selector])

      assert File.ls!(destination) |> Enum.sort() == ["BUNDLE.md", "bundle.json"]
      inode = File.stat!(Path.join(destination, "BUNDLE.md")).inode

      run([@selector])

      assert File.stat!(Path.join(destination, "BUNDLE.md")).inode == inode
    end

    test "Scenarios sharing an id in different Stories get separate default destinations",
         _context do
      [alpha, beta] = Enum.map([@shared_alpha, @shared_beta], &default_destination/1)
      File.rm_rf!(default_destination("bundle_fixture_shared"))
      on_exit(fn -> File.rm_rf!(default_destination("bundle_fixture_shared")) end)

      run([@shared_alpha])
      run([@shared_beta])

      for {dir, label} <- [{alpha, "Alpha"}, {beta, "Beta"}] do
        {markdown, _json} = read(dir)
        assert markdown =~ label
      end

      assert_received {:mix_shell, :info, ["Bundle written"]}
      assert_received {:mix_shell, :info, ["Bundle written"]}
    end

    test "two runs with the real process environment are byte-identical", context do
      run([@selector, "--out", out(context, "first")])
      run([@selector, "--out", out(context, "second")])

      assert read(out(context, "first")) == read(out(context, "second"))
    end

    test "a run leaves no process and no registered name behind", context do
      run([@selector, "--out", out(context, "warm")])
      names = Process.registered()
      before = Process.list()

      run([@selector, "--out", out(context)])

      assert Process.registered() == names
      assert Enum.filter(Process.list() -- before, &Process.alive?/1) == []
    end
  end

  describe "arguments" do
    test "malformed argument lists are refused before any output", context do
      dir = out(context)

      for args <- [
            [],
            [@selector, "--out"],
            [@selector, "--out", ""],
            [@selector, "--out", "   "],
            [@selector, "--out", dir, "--out", dir <> "-again"],
            [@selector, "--other", dir],
            [@selector, @selector, "--out", dir]
          ] do
        assert_raise Mix.Error, ~r/bundle generation failed/, fn -> run(args) end
      end

      refute File.exists?(dir)
      refute File.exists?(dir <> "-again")
    end

    test "unknown and short selectors name the selector and write nothing", context do
      dir = out(context)

      for selector <- [
            "nope/nothing/here",
            "bundle_fixture/journeys/nothing",
            "bundle_fixture/ready",
            "x"
          ] do
        assert_raise Mix.Error, ~r/Unsupported Scenario selector/, fn ->
          run([selector, "--out", dir])
        end
      end

      refute File.exists?(dir)
    end

    test "selectors never create atoms" do
      selectors = list_of(string(:printable, max_length: 12), min_length: 1, max_length: 6)

      refuse = fn ->
        check all(segments <- selectors, max_runs: 100) do
          assert_raise Mix.Error, fn -> run([Enum.join(segments, "/")]) end
        end
      end

      refuse.()
      count = :erlang.system_info(:atom_count)
      refuse.()

      assert :erlang.system_info(:atom_count) == count
    end

    test "a Book root that is not an absolute directory below / is refused", context do
      on_exit(fn -> Application.delete_env(:fablebook, :bundle_fixture_root) end)

      for root <- ["/", "relative/root", 42] do
        Application.put_env(:fablebook, :bundle_fixture_root, root)

        assert_raise Mix.Error, ~r/Book root is invalid/, fn ->
          run([@failing, "--out", out(context)])
        end
      end

      refute File.exists?(out(context))
    end

    test "the project root never widens to a directory that contains the home directory" do
      home = Path.expand(System.user_home!())
      cwd = Path.join(home, "work/app")

      assert Bundle.project_root(cwd, Path.join(home, "work")) == Path.join(home, "work")
      assert Bundle.project_root(cwd, home) == cwd
      assert Bundle.project_root(cwd, Path.dirname(home)) == cwd
      assert Bundle.project_root(cwd, "/srv/other") == cwd
    end

    test "a destination outside the approved root is refused" do
      outside =
        Path.join(System.tmp_dir!(), "fablebook-task-test-#{System.unique_integer([:positive])}")

      on_exit(fn -> File.rm_rf!(outside) end)

      for denied <- [outside, "..", "../fablebook-task-escape"] do
        assert_raise Mix.Error, ~r/Output destination/, fn ->
          run([@selector, "--out", denied])
        end
      end

      refute File.exists?(outside)
    end

    test "a symlink in the destination chain is refused", context do
      outside =
        Path.join(System.tmp_dir!(), "fablebook-task-link-#{System.unique_integer([:positive])}")

      File.mkdir_p!(outside)
      on_exit(fn -> File.rm_rf!(outside) end)
      File.mkdir_p!(context.tmp_dir)
      link = out(context, "linked")
      assert :ok = File.ln_s(outside, link)

      assert_raise Mix.Error, ~r/Output destination/, fn ->
        run([@selector, "--out", Path.join(link, "child")])
      end

      assert File.ls!(outside) == []
    end
  end

  describe "redaction" do
    test "a Book hook reaches both files", context do
      run([@hooked, "--out", out(context)])
      {markdown, json} = read(out(context))
      marker = Redact.custom_marker()

      assert markdown =~ marker
      assert json =~ marker
      refute markdown =~ "zorblax"
      refute json =~ "zorblax"
    end

    test "a failing hook raises and writes nothing", context do
      assert_raise Mix.Error, ~r/bundle generation failed/, fn ->
        run([@failing, "--out", out(context)])
      end

      refute File.exists?(out(context))
    end

    test "static carriers of the secrets Book carry no sample", context do
      for {rule, text, secret} <- Echo.samples(), not cwd_literal?(secret) do
        System.put_env(Echo.env_name(), if(rule == :env, do: text, else: "plain"))
        dir = out(context, "carrier-#{rule}")
        run([@echo, "--out", dir])
        {markdown, json} = read(dir)

        assert markdown =~ "Echoes the configured text and tooltip."
        assert json =~ "test/support/fablebook/bundle_fixtures.ex"
        assert json =~ "[redacted:"

        for file <- [markdown, json] do
          refute String.contains?(file, secret), "#{rule} sample survived"
        end
      end
    end

    property "a secret in the environment never reaches either file", context do
      check all(
              rule <- member_of(SecretSamples.rules()),
              {text, secret} <- SecretSamples.sample(rule),
              max_runs: 100
            ) do
        System.put_env(Echo.env_name(), text)
        dir = out(context, "run-#{System.unique_integer([:positive])}")
        run([@echo, "--out", dir])

        for file <- Tuple.to_list(read(dir)) do
          refute String.contains?(file, secret), "#{rule} sample survived"
          refute String.contains?(file, reference(secret)), "#{rule} sample survived encoded"
        end
      end
    end
  end

  describe "form markup" do
    test "a form keeps its fields while its action and token value never reach either file",
         context do
      run([@forms, "--out", out(context)])
      {markdown, json} = read(out(context))

      assert markdown =~
               ~s(<form><input type="hidden" name="_csrf_token" value="[redacted:token]">) <>
                 ~s(<details open><summary>Note</summary>) <>
                 ~s(<textarea name="note" rows="2">Leave at door</textarea></details>) <>
                 ~s(<time datetime="2026-12-05">5 December</time></form>)

      for file <- [markdown, json] do
        refute file =~ "qzcsrfsecret"
        refute file =~ "qzaction"
      end
    end
  end

  describe "refusal" do
    test "a rejected tag is named without any markup content", context do
      error = assert_raise Mix.Error, fn -> run([@clip, "--out", out(context)]) end

      assert error.message ==
               "bundle generation failed: Rendered markup contains unsupported content (tag: video)"

      refute File.exists?(out(context))
    end

    test "only a plain tag name is ever appended (kills mutant rejected_tag_unchecked)" do
      for {details, suffix} <- [
            {%{reason: :tag_not_allowed, tag: "x-clip"}, " (tag: x-clip)"},
            {%{reason: :tag_not_allowed, tag: "Video"}, ""},
            {%{reason: :tag_not_allowed, tag: "video\n"}, ""},
            {%{reason: :tag_not_allowed, tag: "1video"}, ""},
            {%{reason: :tag_not_allowed, tag: ~s(video src="x")}, ""},
            {%{reason: :tag_not_allowed, tag: :video}, ""},
            {%{reason: :unbalanced, tag: "video"}, ""},
            {%{reason: :tag_not_allowed}, ""}
          ] do
        error = Error.new(:render_failed, "Rendered markup contains unsupported content", details)

        assert Bundle.failure_message(error) ==
                 "Rendered markup contains unsupported content" <> suffix
      end
    end
  end

  describe "production exclusion" do
    test "the task is registered in the test environment" do
      Mix.Task.load_all()

      assert Mix.Task.get("fablebook.bundle") == Bundle
    end

    test "the task refuses to run outside development and test", context do
      Mix.env(:prod)

      try do
        assert_raise Mix.Error, ~r/development\/test only/, fn ->
          run([@selector, "--out", out(context)])
        end
      after
        Mix.env(:test)
      end

      refute File.exists?(out(context))
    end
  end
end
