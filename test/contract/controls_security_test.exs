defmodule Fablebook.Contract.ControlsSecurityTest do
  use ExUnit.Case, async: false

  alias Credo.SourceFile
  alias Credo.Test.CheckRunner
  alias Fablebook.Credo.BannedCalls

  Code.ensure_loaded?(BannedCalls) ||
    Code.require_file(Path.expand("../../credo/checks/banned_calls.ex", __DIR__))

  @root Path.expand("../..", __DIR__)
  @config_path Path.join(@root, ".credo.exs")
  @registration ~S({Fablebook.Credo.BannedCalls, [files: %{included: ["lib/", "mix.exs"]}]})

  test "the strict Credo configuration actively registers the security ban" do
    assert configured_ban?(@config_path)
  end

  test "known atom, evaluation, and compilation front doors are reported by the checker" do
    ensure_credo_started()

    for {name, expression} <- [
          {"input-derived atom", "String.to_atom(input)"},
          {"runtime evaluation", "Code.eval_string(input)"},
          {"runtime code compilation", "Code.compile_string(input)"},
          {"runtime template compilation", "EEx.compile_string(input)"}
        ] do
      source =
        "defmodule Fablebook.Contract.SecurityProbe do\n  def run(input), do: #{expression}\nend\n"

      issues =
        source
        |> SourceFile.parse("controls_security_probe.ex")
        |> CheckRunner.run_check(BannedCalls)

      assert issues != [], "the checker missed the #{name} regression"
    end
  end

  test "removing the configured ban makes its isolated contract selector fail" do
    source = File.read!(@config_path)
    assert source |> String.split(@registration) |> length() == 2
    mutated = String.replace(source, @registration, "", global: false)

    temp_dir =
      Path.join(
        System.tmp_dir!(),
        "fablebook-controls-security-contract-#{System.unique_integer([:positive])}"
      )

    File.mkdir_p!(temp_dir)
    config_path = Path.join(temp_dir, ".credo.exs")
    selector_path = Path.join(temp_dir, "selector.exs")
    File.write!(config_path, mutated)
    File.write!(selector_path, selector_source())

    try do
      {output, status} =
        System.cmd("elixir", [selector_path, config_path], cd: @root, stderr_to_stdout: true)

      assert status == 1,
             "removing the ban registration should fail the selector; output: #{output}"

      assert output =~ "security ban must be registered"
    after
      File.rm_rf!(temp_dir)
    end
  end

  defp configured_ban?(path) do
    {config, _binding} = Code.eval_file(path)

    Enum.any?(config.configs, fn config ->
      Enum.any?(config.checks.extra, fn
        {BannedCalls, _params} -> true
        _ -> false
      end)
    end)
  end

  defp ensure_credo_started do
    unless Process.whereis(Credo.Supervisor),
      do: {:ok, _} = Application.ensure_all_started(:credo)
  end

  defp selector_source do
    """
    ExUnit.start(autorun: false)

    defmodule Fablebook.Contract.ControlsSecurityRegistrationProbe do
      use ExUnit.Case

      test "security ban must be registered" do
        {config, _binding} = Code.eval_file(System.argv() |> List.last())

        active? = Enum.any?(config.configs, fn config ->
          Enum.any?(config.checks.extra, fn
            {Fablebook.Credo.BannedCalls, _params} -> true
            _ -> false
          end)
        end)

        assert active?
      end
    end

    result = ExUnit.run()
    System.halt(if result.failures == 0, do: 0, else: 1)
    """
  end
end
