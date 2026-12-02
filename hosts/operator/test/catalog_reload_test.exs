defmodule OperatorHost.Book.ReloadProbeSubject do
  use Phoenix.Component

  attr(:label, :string, default: "Reload probe")
  def render(assigns), do: ~H"<span>{@label}</span>"
end

defmodule OperatorHost.Book.WithheldReloadSubject do
  use Phoenix.Component

  attr(:label, :string, default: "Withheld reload probe")
  def render(assigns), do: ~H"<span>{@label}</span>"
end

defmodule OperatorHost.CatalogReloadTest do
  use ExUnit.Case, async: false
  import Phoenix.ConnTest
  import Phoenix.LiveViewTest

  @endpoint OperatorHost.Endpoint
  @book_path "/admin/dev/fablebook"
  @fixture Path.expand("../storybook/phase10_reload_probe.ex", __DIR__)
  @kind_fixture Path.expand("../storybook/phase10_subject_probe.ex", __DIR__)
  @order_a_fixture Path.expand("../storybook/phase10_a_order_probe.ex", __DIR__)
  @order_z_fixture Path.expand("../storybook/phase10_z_order_probe.ex", __DIR__)
  @withheld_fixture Path.expand("../storybook/phase10_withheld_probe.ex", __DIR__)
  @story_link "/admin/dev/fablebook/book/operator/journey/journeys%2Fphase10_reload_probe"
  @unavailable "This screen is unavailable in this Book. Choose an available Scenario from the sidebar."

  test "an open Book discovers, selects, and removes a real compiled Story" do
    assert OperatorHost.Endpoint.config(:code_reloader)
    refute OperatorHost.Endpoint.config(:server)

    {:ok, view, html} = build_conn() |> get(@book_path) |> live()

    live_pid = view.pid

    assert is_pid(live_pid)
    assert html =~ "Logistify operator console"

    File.write!(@fixture, story_source("Added while the Book was open", "Initial reload probe."))

    try do
      {_, build_count} =
        trace_builds(view, fn ->
          assert_successful_reload!()
          render(view)
        end)

      assert build_count == 1
      assert Process.alive?(live_pid)
      assert render(view) =~ "Added while the Book was open"
      assert render(view) =~ "href=\"#{@story_link}\""

      {:ok, membership} = Fablebook.Catalog.membership(OperatorHost.Book)

      {_, build_count} =
        trace_builds(view, fn ->
          :ok =
            Phoenix.PubSub.broadcast(
              OperatorHost.PubSub,
              Fablebook.Catalog.topic(OperatorHost.Book),
              {:fablebook_catalog_reloaded, OperatorHost.Book, membership}
            )

          render(view)
        end)

      assert build_count == 0

      {_, build_count} =
        trace_builds(view, fn ->
          render_patch(view, @story_link)
          assert_patched(view, @story_link)
          render(view)
        end)

      assert build_count == 0
      selected = render(view)
      assert selected =~ "Added while the Book was open"
      assert selected =~ "Initial reload probe."
      assert Process.alive?(live_pid)

      File.write!(@withheld_fixture, """
      defmodule OperatorHost.Book.WithheldReloadProbe do
        use Fablebook.Story,
          subject: &OperatorHost.Book.WithheldReloadSubject.render/1,
          tier: :primitive

        @scenario title: "Withheld completion", desc: "This candidate has no accepted signal."
        def withheld, do: %{id: "withheld"}
      end
      """)

      {withheld_result, build_count} =
        trace_builds(view, fn ->
          result = compile_host_result!(false)
          render(view)
          result
        end)

      assert successful_compile?(withheld_result)
      assert build_count == 0
      refute render(view) =~ "Withheld completion"

      File.rm!(@withheld_fixture)

      {_, build_count} =
        trace_builds(view, fn ->
          assert_successful_reload!()
          render(view)
        end)

      assert build_count == 0

      {_, build_count} =
        trace_builds(view, fn ->
          assert_successful_reload!()
          render(view)
        end)

      assert build_count == 0
      assert render(view) =~ "Added while the Book was open"

      File.write!(
        @fixture,
        "defmodule OperatorHost.Book.Phase10ReloadProbe do\n  use Fablebook.Story, subject: &OperatorHost.Book.ReloadProbeSubject.render/1, tier: :primitive\n  def added( do: )\nend\n"
      )

      {syntax_response, build_count} = trace_builds(view, fn -> reload_host!() end)

      assert syntax_response.status == 500
      assert syntax_response.resp_body =~ "phase10_reload_probe.ex"
      assert syntax_response.resp_body =~ "syntax error"
      assert build_count == 0
      assert render(view) =~ "Added while the Book was open"

      File.write!(@fixture, story_source("Rejected candidate", ""))
      {validation_response, build_count} = trace_builds(view, fn -> reload_host!() end)

      assert validation_response.status == 500
      assert validation_response.resp_body =~ "phase10_reload_probe.ex"
      assert validation_response.resp_body =~ "invalid Fablebook Story declaration value"
      assert validation_response.resp_body =~ "add a nonempty desc"

      assert build_count == 0
      assert render(view) =~ "Added while the Book was open"

      File.write!(
        @fixture,
        story_source("Corrected while the Book was open", "Corrected reload probe.")
      )

      {_, build_count} =
        trace_builds(view, fn ->
          assert_successful_reload!()
          render(view)
        end)

      assert build_count == 1
      assert render(view) =~ "Corrected while the Book was open"

      {_, build_count} =
        trace_builds(view, fn ->
          render_patch(view, @story_link)
          assert_patched(view, @story_link)
          render(view)
        end)

      assert build_count == 0
      assert render(view) =~ "Corrected reload probe."
      assert Process.alive?(live_pid)

      File.rm!(@fixture)

      {_, build_count} =
        trace_builds(view, fn ->
          assert_successful_reload!()
          render(view)
        end)

      assert build_count == 1
      assert Process.alive?(live_pid)
      removed = render(view)
      assert removed =~ @unavailable
      assert removed =~ "Dispatcher recovery"
      assert removed =~ "Logistify operator console"
      refute_patched(view)
      refute_redirected(view)
    after
      if File.exists?(@fixture) or File.exists?(@withheld_fixture) do
        File.rm(@fixture)
        File.rm(@withheld_fixture)
        compile_host!()
      end
    end
  end

  test "the last host compiler rejects duplicate component ownership before refresh" do
    compilers = Mix.Project.config()[:compilers]
    assert_order(compilers, [:elixir, :app, :fablebook])

    reloadable = OperatorHost.Endpoint.config(:reloadable_compilers)
    assert_order(reloadable, [:elixir, :app, :fablebook])

    {:ok, view, initial_html} = build_conn() |> get(@book_path) |> live()
    live_pid = view.pid

    File.write!(
      @fixture,
      story_source(
        "Duplicate ownership",
        "This Story claims the existing operator component.",
        "&Fablebook.Render.operator_content/1"
      )
    )

    try do
      {result, build_count} = trace_builds(view, fn -> compile_host_result!() end)

      assert {:error, diagnostics} = result
      assert build_count == 0
      assert Process.alive?(live_pid)
      assert render(view) =~ "Logistify operator console"
      refute render(view) =~ "Duplicate ownership"

      owner_diagnostics =
        Enum.filter(diagnostics, fn diagnostic ->
          diagnostic.compiler_name == :fablebook and
            String.contains?(diagnostic.message, "Fablebook.Render") and
            String.contains?(diagnostic.message, "operator_content")
        end)

      assert length(owner_diagnostics) == 2, inspect(diagnostics)

      assert Enum.any?(owner_diagnostics, fn diagnostic ->
               diagnostic.file =~ "operator_book.ex" and diagnostic.position == 20
             end)

      assert Enum.any?(owner_diagnostics, fn diagnostic ->
               diagnostic.file =~ "phase10_reload_probe.ex" and diagnostic.position == 2
             end)

      assert initial_html =~ "Logistify operator console"
    after
      File.rm(@fixture)
      compile_host!()
    end
  end

  test "the host compiler enforces the Story subject kind and tier rules" do
    invalid_declarations = [
      {
        "screen LiveComponents are rejected",
        "OperatorHost.SubjectMatrix.Subjects.AreaLiveComponent",
        :screen,
        ", controls: %{label: %{type: :text}}",
        "LiveComponent subjects are allowed only through Area"
      },
      {
        "LiveComponents require controls",
        "OperatorHost.SubjectMatrix.Subjects.AreaLiveComponent",
        :area,
        "",
        "missing declared controls"
      },
      {
        "unknown live subject kinds are rejected",
        "OperatorHost.SubjectMatrix.Subjects.RenamedLiveKind",
        :area,
        ", controls: %{label: %{type: :text}}",
        "has no presentational component function"
      },
      {
        "unmarked function modules are rejected",
        "&OperatorHost.SubjectMatrix.Subjects.Unmarked.render/1",
        :primitive,
        "",
        "not declared with Phoenix.Component"
      },
      {
        "LiveViews require a reasoned waiver",
        "OperatorHost.SubjectMatrix.Subjects.ScreenLiveView",
        :screen,
        "",
        "require a Story-scoped Waiver"
      }
    ]

    try do
      Enum.each(invalid_declarations, fn {label, subject, tier, options, correction} ->
        File.write!(@kind_fixture, kind_story_source(subject, tier, options))

        assert {:error, diagnostics} = compile_host_result!(false), label

        diagnostic = Enum.find(diagnostics, &(&1.compiler_name == :fablebook))
        assert diagnostic
        assert diagnostic.file =~ "phase10_subject_probe.ex"
        assert diagnostic.position == 2
        assert diagnostic.message =~ correction
      end)

      File.write!(
        @kind_fixture,
        kind_story_source(
          "OperatorHost.SubjectMatrix.Subjects.AreaLiveComponent",
          :area,
          ", controls: %{label: %{type: :text}}"
        )
      )

      assert successful_compile?(compile_host_result!(false))
    after
      if File.exists?(@kind_fixture) do
        File.rm!(@kind_fixture)
        compile_host!()
      end
    end
  end

  test "duplicate-owner diagnostics stay stable when Mix compiles source files in reverse order" do
    subject = "&Fablebook.Render.operator_content/1"
    alpha = "OperatorHost.Book.Journeys.AlphaOrderProbe"
    beta = "OperatorHost.Book.Journeys.BetaOrderProbe"

    try do
      File.write!(@order_a_fixture, story_source("Alpha", "Alpha order probe.", subject, alpha))
      File.write!(@order_z_fixture, story_source("Beta", "Beta order probe.", subject, beta))

      assert {:error, first_diagnostics} = compile_host_result!(false)
      first_owners = duplicate_owner_diagnostics(first_diagnostics)

      assert diagnostic_owners(first_owners) == [
               "OperatorHost.Book.DispatcherRecovery",
               alpha,
               beta
             ]

      assert diagnostic_for(first_owners, alpha).file =~ "phase10_a_order_probe.ex"
      assert diagnostic_for(first_owners, beta).file =~ "phase10_z_order_probe.ex"

      File.write!(@order_a_fixture, story_source("Beta", "Beta order probe.", subject, beta))
      File.write!(@order_z_fixture, story_source("Alpha", "Alpha order probe.", subject, alpha))

      assert {:error, second_diagnostics} = compile_host_result!(false)
      second_owners = duplicate_owner_diagnostics(second_diagnostics)

      assert diagnostic_owners(second_owners) == diagnostic_owners(first_owners)
      assert diagnostic_for(second_owners, alpha).file =~ "phase10_z_order_probe.ex"
      assert diagnostic_for(second_owners, beta).file =~ "phase10_a_order_probe.ex"
    after
      File.rm(@order_a_fixture)
      File.rm(@order_z_fixture)
      compile_host!()
    end
  end

  test "a disposable Mix project rejects duplicate owners in both source orders" do
    fixture_dir =
      Path.join(
        System.tmp_dir!(),
        "fablebook-compiler-fixture-#{System.unique_integer([:positive])}"
      )

    File.mkdir_p!(Path.join(fixture_dir, "lib"))
    File.mkdir_p!(Path.join(fixture_dir, "storybook"))

    try do
      write_disposable_compiler_project!(fixture_dir)
      write_disposable_story!(fixture_dir, "a_story.ex", "Alpha")
      write_disposable_story!(fixture_dir, "z_story.ex", "Beta")

      {first_output, first_status} = compile_disposable_project(fixture_dir)

      assert first_status != 0, first_output
      assert first_output =~ "Generated phase10_compiler_fixture app"

      write_disposable_story!(fixture_dir, "a_story.ex", "Beta")
      write_disposable_story!(fixture_dir, "z_story.ex", "Alpha")

      {second_output, second_status} = compile_disposable_project(fixture_dir)

      assert second_status != 0, second_output
      assert second_output =~ "Generated phase10_compiler_fixture app"
    after
      File.rm_rf!(fixture_dir)
    end
  end

  test "post-slug Story route collisions report both source declarations" do
    slugged = "OperatorHost.Book.Journeys.FooBar"
    underscored = "OperatorHost.Book.Journeys.Foo_bar"

    try do
      File.write!(
        @order_a_fixture,
        story_source(
          "Slugged route",
          "This Story uses a camel-cased module name.",
          "&OperatorHost.Book.ReloadProbeSubject.render/1",
          slugged
        )
      )

      File.write!(
        @order_z_fixture,
        story_source(
          "Underscored route",
          "This Story uses an underscored module name.",
          "&OperatorHost.Book.WithheldReloadSubject.render/1",
          underscored
        )
      )

      assert {:error, diagnostics} = compile_host_result!(false)

      route_diagnostics =
        Enum.filter(diagnostics, fn diagnostic ->
          diagnostic.compiler_name == :fablebook and
            String.contains?(diagnostic.message, "Story route ID")
        end)

      assert length(route_diagnostics) == 2
      assert Enum.all?(route_diagnostics, &String.contains?(&1.message, "journeys/foo_bar"))
      assert Enum.all?(route_diagnostics, &(&1.position == 2))
      assert Enum.any?(route_diagnostics, &String.contains?(&1.file, "phase10_a_order_probe.ex"))
      assert Enum.any?(route_diagnostics, &String.contains?(&1.file, "phase10_z_order_probe.ex"))
      assert Enum.all?(route_diagnostics, &String.contains?(&1.message, "Other declaration(s)"))
    after
      File.rm(@order_a_fixture)
      File.rm(@order_z_fixture)
      compile_host!()
    end
  end

  defp story_source(
         title,
         description,
         subject \\ "&OperatorHost.Book.ReloadProbeSubject.render/1",
         module \\ "OperatorHost.Book.Journeys.Phase10ReloadProbe"
       ) do
    """
    defmodule #{module} do
      use Fablebook.Story, subject: #{subject}, tier: :screen

      @scenario title: #{inspect(title)},
                desc: #{inspect(description)},
                persona: "operator",
                job: "JOB-RELOAD"
      def added, do: %{id: "reload_probe"}
    end
    """
  end

  defp kind_story_source(subject, tier, options) do
    """
    defmodule OperatorHost.Book.Journeys.Phase10SubjectProbe do
      use Fablebook.Story,
        subject: #{subject},
        tier: #{inspect(tier)}#{options}

      @scenario desc: "Subject kind probe.", persona: "operator", job: "JOB-SUBJECT-PROBE"
      def show, do: %{attrs: %{}}
    end
    """
  end

  defp write_disposable_compiler_project!(fixture_dir) do
    repo_root = Path.expand("../..", File.cwd!())
    deps_path = Mix.Project.deps_path()
    build_path = Path.join(fixture_dir, "_build")
    selected_lock = Path.expand(Mix.Project.config()[:lockfile], File.cwd!())

    File.cp!(selected_lock, Path.join(fixture_dir, "mix.lock"))

    File.write!(Path.join(fixture_dir, "mix.exs"), """
    defmodule Phase10CompilerFixture.MixProject do
      use Mix.Project

      def project do
        [
          app: :phase10_compiler_fixture,
          version: "0.1.0",
          elixir: "~> 1.18",
          compilers: Mix.compilers() ++ [:fablebook],
          elixirc_paths: ["lib", "storybook"],
          deps_path: #{inspect(deps_path)},
          build_path: #{inspect(build_path)},
          deps: [{:fablebook, path: #{inspect(repo_root)}}]
        ]
      end

      def application, do: []
    end
    """)

    File.write!(Path.join(fixture_dir, "lib/fixture.ex"), """
    defmodule Phase10CompilerFixture.Subject do
      use Phoenix.Component
      def render(assigns), do: ~H"<span>Fixture</span>"
    end

    defmodule Phase10CompilerFixture.Book do
      def __fablebook_book__ do
        %{
          id: "fixture",
          title: "Compiler fixture",
          description: "A disposable Book for Mix compiler tests.",
          path: "/fixture",
          otp_app: :phase10_compiler_fixture,
          namespace: __MODULE__,
          story_modules: :discover
        }
      end
    end
    """)
  end

  defp write_disposable_story!(fixture_dir, file, name) do
    File.write!(Path.join(fixture_dir, "storybook/#{file}"), """
    defmodule Phase10CompilerFixture.Book.Journeys.#{name} do
      use Fablebook.Story,
        subject: &Phase10CompilerFixture.Subject.render/1,
        tier: :primitive

      @scenario desc: "#{name} duplicate-owner fixture."
      def show, do: %{attrs: %{}}
    end
    """)
  end

  defp compile_disposable_project(fixture_dir) do
    System.cmd("mix", ["compile", "--force"],
      cd: fixture_dir,
      env: [{"MIX_ENV", "test"}],
      stderr_to_stdout: true
    )
  end

  defp duplicate_owner_diagnostics(diagnostics) do
    Enum.filter(diagnostics, fn diagnostic ->
      diagnostic.compiler_name == :fablebook and
        String.contains?(diagnostic.message, "operator_content")
    end)
  end

  defp diagnostic_owners(diagnostics) do
    Enum.map(diagnostics, fn diagnostic ->
      [_, owner] = Regex.run(~r/^Story (.+?) claims component subject/, diagnostic.message)
      owner
    end)
  end

  defp diagnostic_for(diagnostics, owner) do
    Enum.find(diagnostics, &String.starts_with?(&1.message, "Story #{owner} claims"))
  end

  defp compile_host! do
    case compile_host_result!() do
      {status, _diagnostics} when status in [:ok, :noop] -> status
      status when status in [:ok, :noop] -> status
      {:error, diagnostics} -> flunk("host compilation failed: #{inspect(diagnostics)}")
      other -> flunk("unexpected host compilation result: #{inspect(other)}")
    end
  end

  defp reload_host! do
    build_conn() |> get(@book_path)
  end

  defp assert_successful_reload! do
    response = reload_host!()
    assert response.status == 200
    response
  end

  defp compile_host_result!(prepare? \\ true) do
    if prepare? do
      :ok = OperatorHost.BookReload.prepare(OperatorHost.Endpoint, OperatorHost.Book)
    end

    compilers = Mix.Project.config()[:compilers] || Mix.compilers()

    Enum.each(compilers, fn compiler ->
      Mix.Task.reenable("compile.#{compiler}")
    end)

    Mix.Task.reenable("compile.all")
    Mix.Task.reenable("compile")
    Mix.Task.run("compile", ["--return-errors"])
  end

  defp successful_compile?({status, _diagnostics}) when status in [:ok, :noop], do: true
  defp successful_compile?(status) when status in [:ok, :noop], do: true
  defp successful_compile?(_result), do: false

  defp assert_order(compilers, ordered) do
    indices = Enum.map(ordered, &Enum.find_index(compilers, fn compiler -> compiler == &1 end))

    assert Enum.all?(indices, &is_integer/1)
    assert indices == Enum.sort(indices)
  end

  defp trace_builds(view, callback) do
    pattern = {Fablebook.Catalog, :build, 1}
    :erlang.trace_pattern(pattern, true, [])
    :erlang.trace(view.pid, true, [:call])

    try do
      result = callback.()
      :erlang.trace(view.pid, false, [:call])
      delivered = :erlang.trace_delivered(view.pid)
      {result, await_trace_delivery(view.pid, delivered, 0)}
    after
      :erlang.trace(view.pid, false, [:call])
      :erlang.trace_pattern(pattern, false, [])
      flush_trace_messages(view.pid)
    end
  end

  defp await_trace_delivery(pid, delivered, count) do
    receive do
      {:trace, ^pid, :call, {Fablebook.Catalog, :build, [_book]}} ->
        await_trace_delivery(pid, delivered, count + 1)

      {:trace_delivered, ^pid, ^delivered} ->
        count

      {:trace, ^pid, _event, _details} ->
        await_trace_delivery(pid, delivered, count)
    after
      1000 ->
        flunk("Catalog build trace did not finish")
    end
  end

  defp flush_trace_messages(pid) do
    receive do
      {:trace, ^pid, _event, _details} -> flush_trace_messages(pid)
      {:trace_delivered, ^pid, _reference} -> flush_trace_messages(pid)
    after
      0 -> :ok
    end
  end
end
