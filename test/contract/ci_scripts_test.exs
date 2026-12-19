defmodule Fablebook.Contract.CiScriptsTest do
  use ExUnit.Case, async: true

  @script Path.expand("../../bin/verify_ci_hosts", __DIR__)
  @ci_yml Path.expand("../../.github/workflows/ci.yml", __DIR__)

  @expected %{
    "core" => %{1 => 0, 2 => 1, 3 => 7, 4 => 0},
    "floor" => %{1 => 0, 2 => 0, 3 => 5, 4 => 0}
  }

  @no_host_checks [
    {"core", 1},
    {"core", 4},
    {"floor", 1},
    {"floor", 2},
    {"floor", 4}
  ]

  test "every moved script is invoked exactly once in ci.yml" do
    ci = File.read!(@ci_yml)

    for invocation <- [
          "run: bin/verify_hex_audit",
          "run: bin/plt_key",
          "run: bin/run_mutation_floors",
          "run: bin/verify_ci_hosts core",
          "run: bin/verify_ci_hosts floor"
        ] do
      assert count(ci, invocation) == 1, "expected exactly one #{invocation}"
    end

    refute ci =~ "FABLEBOOK_CI_HOSTS_DRY_RUN"
  end

  test "core and floor matrices are the four partitions the dispatcher pins" do
    ci = File.read!(@ci_yml)

    assert partition_matrix(ci, "core") == [1, 2, 3, 4]
    assert partition_matrix(ci, "floor") == [1, 2, 3, 4]

    for job <- ~w(lint dialyzer security nightly ci-gate ci-health) do
      refute job_block(ci, job) =~ "partition:"
    end
  end

  test "each matrix leg dispatches the expected number of host commands" do
    for {lane, partitions} <- @expected,
        {partition, expected} <- partitions do
      {output, 0} = dispatch(lane, Integer.to_string(partition))
      assert command_count(output) == expected
    end
  end

  test "no-op legs print the exact no-host-checks line" do
    for {lane, partition} <- @no_host_checks do
      {output, 0} = dispatch(lane, Integer.to_string(partition))
      assert output =~ "no host checks for #{lane} partition #{partition}"
    end
  end

  test "core 2 runs the vanilla host check" do
    {output, 0} = dispatch("core", "2")
    assert output =~ "+ bin/verify_vanilla_host"
  end

  test "core 3 and floor 3 run the recorded commands in order" do
    {core, 0} = dispatch("core", "3")

    assert commands(core) == [
             "+ bin/fetch_brand_sources --self-test",
             "+ bin/verify_logistify_source --self-test",
             "+ bin/fetch_brand_sources",
             "+ bin/verify_logistify_source --check-pinned",
             "+ cd hosts/operator && env MIX_ENV=dev mix deps.get --check-locked",
             "+ cd hosts/operator && env MIX_ENV=dev mix hex.audit",
             "+ bin/verify_operator_host"
           ]

    {floor, 0} = dispatch("floor", "3")

    assert commands(floor) == [
             "+ bin/fetch_brand_sources",
             "+ bin/verify_logistify_source --check-pinned",
             "+ cd hosts/operator && env -u FABLEBOOK_FLOOR MIX_ENV=dev mix deps.get --check-locked",
             "+ cd hosts/operator && env MIX_ENV=test mix deps.get --check-locked",
             "+ bin/verify_operator_host"
           ]
  end

  test "unknown partitions and lanes fail with exit 2" do
    for partition <- ~w(99 abc 03 0) do
      {output, 2} = dispatch("core", partition)
      assert output =~ "no host check dispatch for core partition #{partition}"
      assert output =~ "usage: MIX_TEST_PARTITION={1,2,3,4}"
    end

    {output, 2} = dispatch("nope", "1")
    assert output =~ "usage: MIX_TEST_PARTITION={1,2,3,4}"
  end

  test "an unset partition fails" do
    {output, status} =
      System.cmd("bash", [@script, "core"],
        env: [{"MIX_TEST_PARTITION", nil}],
        stderr_to_stdout: true
      )

    assert status != 0
    assert output =~ "MIX_TEST_PARTITION must name the matrix partition"
  end

  test "dry run requires exactly 1" do
    for value <- ~w(0 false yes) do
      {output, 2} = dispatch("core", "1", dry_run: value)
      assert output =~ "FABLEBOOK_CI_HOSTS_DRY_RUN must be 1 or unset"
    end
  end

  test "dry run refuses under CI and GITHUB_ACTIONS" do
    {output, 2} = dispatch("core", "1", ci: "true")
    assert output =~ "refusing FABLEBOOK_CI_HOSTS_DRY_RUN=1 under CI"

    {output, 2} = dispatch("core", "1", github_actions: "true")
    assert output =~ "refusing FABLEBOOK_CI_HOSTS_DRY_RUN=1 under CI"
  end

  defp dispatch(lane, partition, opts \\ []) do
    env = [
      {"MIX_TEST_PARTITION", partition},
      {"FABLEBOOK_CI_HOSTS_DRY_RUN", Keyword.get(opts, :dry_run, "1")},
      {"CI", Keyword.get(opts, :ci)},
      {"GITHUB_ACTIONS", Keyword.get(opts, :github_actions)}
    ]

    System.cmd(@script, [lane], env: env, stderr_to_stdout: true)
  end

  defp commands(output) do
    output
    |> String.split("\n")
    |> Enum.filter(&String.starts_with?(&1, "+ "))
  end

  defp command_count(output), do: length(commands(output))

  defp count(text, pattern) do
    text |> String.split(pattern) |> length() |> Kernel.-(1)
  end

  defp partition_matrix(ci, job) do
    [_, partitions] =
      Regex.run(~r/^        partition: \[([0-9, ]+)\]$/m, job_block(ci, job))

    partitions
    |> String.split(",")
    |> Enum.map(&(&1 |> String.trim() |> String.to_integer()))
  end

  defp job_block(ci, job) do
    [_, block] = Regex.run(~r/^  #{job}:\n(.*?)(?=^  [a-z-]+:|\z)/ms, ci)
    block
  end
end
