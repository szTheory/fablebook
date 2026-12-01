defmodule Mix.Tasks.Fablebook.Bundle do
  @moduledoc false
  use Mix.Task

  @shortdoc "Writes the fixed operator Scenario bundle"
  @selector "operator/dispatcher_recovery/failed_shipment"

  @impl true
  def run(args) do
    with :ok <- ensure_supported_env(),
         {:ok, output} <- parse_args(args),
         :ok <- ensure_selector(args) do
      case OperatorHost.Bundle.generate(@selector, output) do
        {:ok, :written} -> Mix.shell().info("Bundle written")
        {:error, %{message: message}} -> Mix.raise("bundle generation failed: #{message}")
      end
    else
      {:error, %{message: message}} -> Mix.raise("bundle generation failed: #{message}")
    end
  end

  defp ensure_supported_env do
    if Mix.env() in [:dev, :test], do: :ok, else: failure("Bundle generation is development/test only")
  end

  defp parse_args([_selector, "--out", output]) when is_binary(output) do
    if String.trim(output) == "", do: failure("A nonblank --out destination is required"), else: {:ok, output}
  end

  defp parse_args(_args), do: failure("Expected one Scenario selector and one --out destination")

  defp ensure_selector([@selector, "--out", _output]), do: :ok
  defp ensure_selector(_args), do: failure("Unsupported Scenario selector")

  defp failure(message),
    do: {:error, %Fablebook.Error{type: :invalid_scenario, message: message, details: %{}}}
end
