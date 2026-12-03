defmodule Fablebook.CanaryToolchainTest do
  use ExUnit.Case, async: true

  @tag :core
  test "the canary accepts setup-beam's version format and rejects a mismatch" do
    versions =
      ".tool-versions"
      |> File.read!()
      |> String.split("\n", trim: true)
      |> Map.new(fn line ->
        [name, version] = String.split(line)
        {name, version}
      end)

    elixir = Map.fetch!(versions, "elixir")
    otp = Map.fetch!(versions, "erlang")

    for toolchain <- ["#{elixir}|#{otp}", "v#{elixir}|OTP-#{otp}"] do
      {output, exit_code} = canary_toolchain_check(toolchain)

      assert exit_code == 0, output
      assert output =~ "Verified Elixir"
    end

    {output, exit_code} = canary_toolchain_check("v0.0.0|OTP-0.0.0")
    assert exit_code != 0
    assert output =~ "setup-beam selected"
  end

  defp canary_toolchain_check(toolchain) do
    System.cmd(
      "env",
      [
        "FABLEBOOK_CANARY_TOOLCHAIN=#{toolchain}",
        "bin/verify_component_info_canary",
        "--check-toolchain"
      ],
      stderr_to_stdout: true
    )
  end
end
