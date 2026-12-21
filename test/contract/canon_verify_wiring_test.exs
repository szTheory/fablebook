defmodule Fablebook.Contract.CanonVerifyWiringTest do
  use ExUnit.Case, async: true

  @root Path.expand("../..", __DIR__)
  @ci Path.join(@root, ".github/workflows/ci.yml")
  @pre_push Path.join(@root, "bin/pre_push")
  @verify Path.join(@root, "bin/verify_canon")
  @invocation "run: bin/verify_canon --check-canon"

  test "the lint job runs the canon check exactly once" do
    ci = File.read!(@ci)
    lint = job_block(ci, "lint")

    assert count(ci, @invocation) == 1
    assert count(lint, @invocation) == 1
  end

  test "bin/pre_push runs the canon check" do
    assert File.read!(@pre_push) =~ "bin/verify_canon --check-canon"
  end

  test "bin/verify_canon keeps its fixed modes and fixed roots" do
    verify = File.read!(@verify)

    for mode <- ~w(--check-canon --check-source --self-test) do
      assert verify =~ ~s(["#{mode}"])
    end

    assert verify =~ ~s|@host_root Path.join(@repo_root, "hosts/operator")|
    assert verify =~ ~s|@brand_root Path.join(@host_root, "design/brand")|
  end

  test "there are exactly three workflows and ci.yml stays under the cap" do
    assert Path.wildcard(Path.join(@root, ".github/workflows/*.yml")) |> length() == 3
    assert newlines(File.read!(@ci)) <= 250
  end

  defp job_block(ci, job) do
    [_, block] = Regex.run(~r/^  #{job}:\n(.*?)(?=^  [a-z-]+:|\z)/ms, ci)
    block
  end

  defp count(text, pattern), do: text |> String.split(pattern) |> length() |> Kernel.-(1)

  defp newlines(text), do: length(:binary.matches(text, "\n"))
end
