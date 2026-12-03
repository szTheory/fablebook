defmodule Mix.Tasks.Fablebook.Manifest do
  @moduledoc false
  use Mix.Task

  @shortdoc "Writes or checks the local operator Manifest"

  @repository_root Path.expand("../../../../..", __DIR__)
  @manifest_directory Path.join(@repository_root, "hosts/operator/test/fixtures/manifest")

  @impl true
  def run(args) do
    with :ok <- ensure_supported_environment(),
         {:ok, action} <- parse_args(args),
         {:ok, catalog} <- Fablebook.Catalog.build(OperatorHost.Book) do
      run_action(action, catalog)
    else
      {:error, %{message: message}} -> Mix.raise("Manifest task failed: #{message}")
    end
  end

  defp ensure_supported_environment do
    if Mix.env() in [:dev, :test],
      do: :ok,
      else: failure("Manifest generation is development/test only")
  end

  defp parse_args([]), do: {:ok, :write}
  defp parse_args(["--check"]), do: {:ok, :check}
  defp parse_args(_args), do: failure("Expected no arguments or --check")

  defp run_action(:write, catalog) do
    case Fablebook.Manifest.write(@manifest_directory, catalog, @repository_root) do
      {:ok, :written} -> Mix.shell().info("Manifest written")
      {:error, error} -> Mix.raise("Manifest write failed: #{error.message}")
    end
  end

  defp run_action(:check, catalog) do
    case Fablebook.Manifest.check_current(@manifest_directory, catalog, @repository_root) do
      :ok -> Mix.shell().info("Manifest is current")
      {:error, error} -> Mix.raise("Manifest check failed: #{error.message}")
    end
  end

  defp failure(message),
    do:
      {:error,
       %Fablebook.Error{type: :invalid_attrs, message: message, details: %{kind: :manifest_task}}}
end
