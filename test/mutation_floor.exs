defmodule Fablebook.MutationFloor do
  def verify_report!(path, source, floor, status) do
    report = read_report!(path, source)
    summary = Map.fetch!(report, "summary")
    mutations = Map.fetch!(report, "mutations")
    total = Map.fetch!(summary, "total")
    score = Map.fetch!(summary, "mutation_score_low")

    verify_complete_report!(summary, total, mutations, source)
    verify_source_scope!(mutations, source)
    verify_score!(score, mutations, source, floor)
    verify_exit_status!(status, source)

    IO.puts("#{source}: complete mutation score #{score}% (floor #{floor}%)")
  end

  defp read_report!(path, source) do
    unless File.regular?(path),
      do: raise("Muex did not write a complete report for #{source}")

    path |> File.read!() |> JSON.decode!()
  end

  defp verify_complete_report!(summary, total, mutations, source) do
    cond do
      Map.get(summary, "partial", false) ->
        raise "Muex report is partial for #{source}"

      total < 1 or total != length(mutations) ->
        raise "Muex did not cover any complete mutations for #{source}"

      true ->
        :ok
    end
  end

  defp verify_source_scope!(mutations, source) do
    unless Enum.all?(mutations, &mutation_targets_source?(&1, source)),
      do: raise("Muex report contains a mutation outside #{source}")
  end

  defp mutation_targets_source?(mutation, source) do
    case get_in(mutation, ["location", "file"]) do
      path when is_binary(path) -> Path.basename(path) == Path.basename(source)
      _ -> false
    end
  end

  defp verify_score!(score, mutations, source, floor) do
    if is_number(score) and score >= floor do
      :ok
    else
      print_surviving_mutations(mutations)
      raise "#{source} mutation score #{inspect(score)} is below its #{floor}% floor"
    end
  end

  defp print_surviving_mutations(mutations) do
    mutations
    |> Enum.filter(&(&1["status"] == "survived"))
    |> Enum.each(fn mutation ->
      location = mutation["location"] || %{}

      IO.puts(
        "Survived mutant: #{location["file"]}:#{location["line"]} " <>
          "#{mutation["description"]}"
      )
    end)
  end

  defp verify_exit_status!(0, _source), do: :ok

  defp verify_exit_status!(status, source),
    do: raise("Muex failed for #{source} with exit status #{status}")
end

floors = [
  {"Fablebook.Controls.Cast", "lib/fablebook/controls/cast.ex", 80},
  {"Fablebook.URLState", "lib/fablebook/url_state.ex", 80},
  {"Fablebook.HTML.Tokenizer", "lib/fablebook/html/tokenizer.ex", 100},
  {"Fablebook.Bundle.Markup", "lib/fablebook/bundle/markup.ex", 100},
  {"Fablebook.Bundle.Redact", "lib/fablebook/bundle/redact.ex", 100},
  {"Fablebook.Bundle.Publish", "lib/fablebook/bundle/publish.ex", 82}
]

root = File.cwd!()

temp_dir =
  Path.join(System.tmp_dir!(), "fablebook-mutation-floor-#{System.unique_integer([:positive])}")

File.mkdir_p!(temp_dir)

try do
  Enum.each(floors, fn {module, source, floor} ->
    source_path = Path.join(root, source)

    unless File.regular?(source_path) do
      raise "mutation target is missing: #{source} (#{module})"
    end

    report_path = Path.join(temp_dir, "#{Path.basename(source, ".ex")}.json")

    {output, status} =
      System.cmd(
        "mix",
        [
          "muex",
          "--files",
          source,
          "--fail-at",
          Integer.to_string(floor),
          "--format",
          "json",
          "--output",
          report_path
        ],
        env: [{"CI", ""}],
        stderr_to_stdout: true
      )

    IO.write(output)
    Fablebook.MutationFloor.verify_report!(report_path, source, floor, status)
  end)
after
  File.rm_rf!(temp_dir)
end
