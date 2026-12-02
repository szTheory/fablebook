defmodule OperatorHost.CatalogReloadTest do
  use ExUnit.Case, async: false

  import Phoenix.ChannelTest
  import Phoenix.ConnTest, only: [build_conn: 0, get: 2, html_response: 2]

  @endpoint OperatorHost.Endpoint
  @book "/admin/dev/fablebook/book/operator"
  @journey @book <> "/journey/dispatcher_recovery?scenario=failed_shipment"
  @added OperatorHost.Book.ReloadExample
  @source """
  defmodule OperatorHost.Book.ReloadExample do
    use Fablebook.Story

    @scenario title: "Reloaded example", desc: "Available after compiling the Story"
    def added, do: %{title: "Reloaded example"}
  end
  """

  @tag timeout: 240_000
  @tag :tmp_dir
  test "a held Book refreshes once after a validated Story addition", %{tmp_dir: tmp} do
    if System.get_env("FABLEBOOK_RELOAD_FIXTURE") == File.cwd!() do
      exercise_reload()
    else
      run_in_copy(tmp)
    end
  end

  defp run_in_copy(tmp) do
    root = Path.expand("../../..", __DIR__)
    host = Path.expand("..", __DIR__)
    copy = Path.join(tmp, "hosts/operator")
    lane = if System.get_env("FABLEBOOK_FLOOR") == "1", do: "floor", else: "core"
    lane_root = Path.join(tmp, "_build/operator_host/#{lane}")
    File.mkdir_p!(copy)
    File.mkdir_p!(lane_root)

    try do
      for entry <- ~w(.tool-versions mix.exs mix.lock mix.floor.lock lib) do
        File.cp_r!(Path.join(root, entry), Path.join(tmp, entry))
      end

      for entry <- ~w(mix.exs mix.lock lib config priv storybook) do
        File.cp_r!(Path.join(host, entry), Path.join(copy, entry))
      end

      File.mkdir_p!(Path.join(copy, "test"))
      for file <- ~w(test_helper.exs catalog_reload_test.exs) do
        File.cp!(Path.join(__DIR__, file), Path.join([copy, "test", file]))
      end

      File.ln_s!(Mix.Project.deps_path(), Path.join(lane_root, "deps"))
      {output, status} =
        System.cmd(System.find_executable("mix"), ["test", "test/catalog_reload_test.exs", "--warnings-as-errors"],
          cd: copy,
          env: [{"FABLEBOOK_RELOAD_FIXTURE", copy}, {"MIX_BUILD_PATH", nil},
                {"FABLEBOOK_TAP_REPORT", nil}, {"MIX_ENV", "test"}],
          stderr_to_stdout: true
        )

      assert status == 0, output
    after
      File.rm_rf!(tmp)
    end
  end

  defp exercise_reload do
    floor? = System.get_env("FABLEBOOK_FLOOR") == "1"
    assert to_string(Application.spec(:phoenix, :vsn)) == "1.8.17"
    assert to_string(Application.spec(:phoenix_live_view, :vsn)) ==
             if(floor?, do: "1.2.9", else: "1.2.14")
    assert Path.basename(Mix.Project.config()[:lockfile]) ==
             if(floor?, do: "mix.floor.lock", else: "mix.lock")
    refute @endpoint.config(:server)
    host = Process.whereis(OperatorHost.Supervisor)
    assert is_pid(host)
    conn = get(build_conn(), @book)
    body = html_response(conn, 200)
    [root] = Regex.run(~r/<[^>]+\bdata-phx-main\b[^>]*>/, body)
    topic = "lv:" <> attr(root, "id")
    url = "http://www.example.com" <> @book
    {:ok, socket} = connect(Phoenix.LiveView.Socket, %{},
      connect_info: %{session: Plug.Conn.get_session(conn)})
    payload = %{"session" => attr(root, "data-phx-session"),
      "static" => attr(root, "data-phx-static"), "url" => url,
      "params" => %{"_mounts" => 0}}
    {:ok, %{rendered: rendered}, client} = join(socket, topic, payload)
    assert inspect(rendered, limit: :infinity) =~ "A failed shipment"
    pid = client.channel_pid
    monitor = Process.monitor(pid)
    ref = push(client, "live_patch", %{"url" => "http://www.example.com" <> @journey})
    assert_reply ref, :ok
    File.write!("storybook/reload_example.ex", @source)
    owner = self()
    for compiler <- [:elixir, :app] do
      Mix.Task.Compiler.after_compiler(compiler, fn {status, _} = result ->
        send(owner, {:compiler, compiler, status})
        result
      end)
    end
    assert :ok = Phoenix.CodeReloader.reload(@endpoint)
    assert_receive {:compiler, :elixir, :ok}
    assert_receive {:compiler, :app, :ok}
    app_file = Path.join(Mix.Project.compile_path(), "operator_host.app")
    {:ok, [{:application, :operator_host, spec}]} = :file.consult(String.to_charlist(app_file))
    assert @added in spec[:modules]
    assert Process.whereis(OperatorHost.Supervisor) == host
    refute_received {:DOWN, ^monitor, :process, ^pid, _}
    assert_push "diff", diff, 500
    assert inspect(diff, limit: :infinity) =~ "Reloaded example"
    refute_push "diff", _, 50
  end

  defp attr(tag, name) do
    [_, value] = Regex.run(~r/\s#{name}="([^"]+)"/, tag)
    value
  end
end
