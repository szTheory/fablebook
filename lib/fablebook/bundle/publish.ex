defmodule Fablebook.Bundle.Publish do
  @moduledoc false

  alias Fablebook.Error

  @files ["BUNDLE.md", "bundle.json"]
  @invalid "Output destination is invalid"
  @outside "Output destination is outside the approved bundle directory"
  @conflict "Output destination conflicts with an existing bundle"
  @unsafe "Output destination already exists and is unsafe"
  @symlink "Output destination contains a symlink"

  defguardp absolute?(path)
            when is_binary(path) and byte_size(path) > 0 and binary_part(path, 0, 1) == "/"

  @spec chain_start(Path.t(), Path.t()) :: Path.t()
  def chain_start(cwd, root) when absolute?(cwd) and absolute?(root) do
    cwd_parts = cwd |> Path.expand() |> Path.split()
    root_parts = root |> Path.expand() |> Path.split()

    cwd_parts
    |> Enum.zip(root_parts)
    |> Enum.take_while(fn {left, right} -> left == right end)
    |> Enum.map(&elem(&1, 0))
    |> case do
      [] -> "/"
      parts -> Path.join(parts)
    end
  end

  @spec resolve(term(), %{root: Path.t(), cwd: Path.t()}) ::
          {:ok, Path.t()} | {:error, Error.t()}
  def resolve(output, %{root: root, cwd: cwd}) when is_binary(output) do
    if String.trim(output) == "" or String.contains?(output, <<0>>) do
      error(:path_rejected, @invalid)
    else
      root = Path.expand(root)
      project = chain_start(cwd, root)
      destination = Path.expand(output, cwd)

      with true <- strict_descendant?(destination, root),
           true <- lexical_path_safe?(output, cwd, project, root),
           :ok <- inspect_path_chain(project, destination) do
        {:ok, destination}
      else
        :symlink -> error(:path_rejected, @symlink)
        _ -> error(:path_rejected, @outside)
      end
    end
  rescue
    _exception -> error(:path_rejected, @invalid)
  end

  def resolve(_output, _context), do: error(:path_rejected, @invalid)

  @spec write(Path.t(), %{markdown: binary(), json: binary()}, map()) ::
          :ok | {:error, Error.t()}
  def write(destination, %{markdown: _, json: _} = artifacts, %{root: root, cwd: cwd} = options)
      when absolute?(destination) do
    root = Path.expand(root)
    project = chain_start(cwd, root)
    verify = Map.get(options, :verify)

    with true <- strict_descendant?(destination, root),
         :ok <- inspect_path_chain(project, destination) do
      publish(project, destination, artifacts, verify)
    else
      :symlink -> error(:path_rejected, @symlink)
      _ -> error(:path_rejected, @outside)
    end
  rescue
    _exception -> error(:path_rejected, "Bundle publication failed")
  end

  defp publish(project, destination, artifacts, verify) do
    case existing_destination(destination, artifacts) do
      :identical ->
        verify_artifacts(artifacts, verify)

      :missing ->
        with {:ok, parent} <- ensure_parent_directories(project, destination),
             :ok <- chain_ok(project, destination),
             {:ok, stage} <- create_stage(parent) do
          try do
            with :ok <- write_stage(stage, artifacts),
                 :ok <- verify_stage(stage, verify),
                 :ok <- chain_ok(project, destination) do
              publish_stage(stage, destination, artifacts)
            end
          after
            cleanup_stage(stage)
          end
        end

      {:error, _} = error ->
        error
    end
  end

  defp chain_ok(project, destination) do
    case inspect_path_chain(project, destination) do
      :ok -> :ok
      :symlink -> error(:path_rejected, @symlink)
      _ -> error(:path_rejected, @outside)
    end
  end

  defp verify_artifacts(_artifacts, nil), do: :ok

  defp verify_artifacts(%{markdown: markdown, json: json}, verify) do
    [{"BUNDLE.md", markdown}, {"bundle.json", json}]
    |> Enum.reduce_while(:ok, fn {name, bytes}, :ok ->
      case run_verify(verify, name, bytes) do
        :ok -> {:cont, :ok}
        error -> {:halt, error}
      end
    end)
  end

  defp verify_stage(_stage, nil), do: :ok

  defp verify_stage(stage, verify) do
    Enum.reduce_while(@files, :ok, fn name, :ok ->
      with {:ok, bytes} <- File.read(Path.join(stage, name)),
           :ok <- run_verify(verify, name, bytes) do
        {:cont, :ok}
      else
        {:error, %Error{}} = error -> {:halt, error}
        _ -> {:halt, error(:path_rejected, "Could not verify the staged bundle")}
      end
    end)
  end

  defp run_verify(verify, name, bytes) do
    case verify.(name, bytes) do
      :ok -> :ok
      {:error, %Error{}} = error -> error
      {:error, rule} when is_atom(rule) -> verification_failed(%{stage: :verify, rule: rule})
      _other -> verification_failed(%{stage: :verify})
    end
  rescue
    _exception -> verification_failed(%{stage: :verify})
  end

  defp verification_failed(details),
    do: {:error, Error.new(:invalid_scenario, "Bundle verification failed", details)}

  defp lexical_path_safe?(output, cwd, project, root) do
    {current, parts} = lexical_start(output, cwd)
    initial = {current, within?(current, project), within?(current, root)}

    parts
    |> Enum.reduce_while(initial, &lexical_step(&1, &2, project, root))
    |> case do
      :error -> false
      {_path, _project_seen, _root_seen} -> true
    end
  end

  defp lexical_start(output, cwd) do
    case Path.type(output) do
      :absolute ->
        [first | rest] = Path.split(output)
        {first, rest}

      :relative ->
        {cwd, Path.split(output)}
    end
  end

  defp lexical_step(part, {path, project_seen, root_seen}, project, root) do
    next = advance(path, part)
    project_seen = project_seen or within?(next, project)
    root_seen = root_seen or within?(next, root)

    if escaped?(project_seen, next, project) or escaped?(root_seen, next, root) do
      {:halt, :error}
    else
      {:cont, {next, project_seen, root_seen}}
    end
  end

  defp advance(path, part) when part in ["", "."], do: path
  defp advance(path, ".."), do: Path.dirname(path)
  defp advance(path, part), do: Path.join(path, part)

  defp escaped?(seen, path, root), do: seen and not within?(path, root)

  defp inspect_path_chain(project, destination) do
    case directory?(project) do
      :ok ->
        components = destination |> Path.relative_to(project) |> String.split("/", trim: true)
        inspect_components(project, components)

      :error ->
        :error
    end
  end

  defp inspect_components(_current, []), do: :ok

  defp inspect_components(current, [component | rest]) do
    path = Path.join(current, component)

    case File.lstat(path) do
      {:ok, %{type: :directory}} -> inspect_components(path, rest)
      {:ok, %{type: :symlink}} -> :symlink
      {:error, :enoent} -> :ok
      _ -> :error
    end
  end

  defp ensure_parent_directories(project, destination) do
    parent = Path.dirname(destination)
    components = parent |> Path.relative_to(project) |> String.split("/", trim: true)

    case directory?(project) do
      :ok -> create_chain(project, components, parent)
      :error -> error(:path_rejected, "Output root is not a safe directory")
    end
  end

  defp create_chain(project, components, parent) do
    case Enum.reduce_while(components, {:ok, project}, &next_directory/2) do
      {:ok, _last} -> {:ok, parent}
      :error -> error(:path_rejected, "Output parent is not a safe directory")
    end
  end

  defp next_directory(component, {:ok, current}) do
    next = Path.join(current, component)

    case ensure_directory(next) do
      :ok -> {:cont, {:ok, next}}
      :error -> {:halt, :error}
    end
  end

  defp ensure_directory(path) do
    case File.lstat(path) do
      {:ok, %{type: :directory}} -> :ok
      {:error, :enoent} -> make_directory(path)
      _ -> :error
    end
  end

  defp make_directory(path) do
    case File.mkdir(path) do
      result when result in [:ok, {:error, :eexist}] -> directory?(path)
      _ -> :error
    end
  end

  defp directory?(path) do
    case File.lstat(path) do
      {:ok, %{type: :directory}} -> :ok
      _ -> :error
    end
  end

  defp existing_destination(destination, artifacts) do
    case File.lstat(destination) do
      {:error, :enoent} -> :missing
      {:ok, %{type: :directory}} -> compare_existing(destination, artifacts)
      _ -> error(:path_rejected, @unsafe)
    end
  end

  defp compare_existing(destination, artifacts) do
    with {:ok, files} <- File.ls(destination),
         true <- Enum.sort(files) == @files,
         :ok <- regular_file(Path.join(destination, "BUNDLE.md")),
         :ok <- regular_file(Path.join(destination, "bundle.json")),
         {:ok, markdown} <- File.read(Path.join(destination, "BUNDLE.md")),
         {:ok, json} <- File.read(Path.join(destination, "bundle.json")),
         true <- markdown == artifacts.markdown and json == artifacts.json do
      :identical
    else
      _ -> error(:path_rejected, @conflict)
    end
  end

  defp regular_file(path) do
    case File.lstat(path) do
      {:ok, %{type: :regular}} -> :ok
      _ -> :error
    end
  end

  defp create_stage(parent) do
    name = ".fablebook-bundle-stage-#{System.pid()}-#{System.unique_integer([:positive])}"
    path = Path.join(parent, name)

    case File.mkdir(path) do
      :ok -> {:ok, path}
      _ -> error(:path_rejected, "Could not create bundle staging directory")
    end
  end

  defp write_stage(stage, artifacts) do
    with {:ok, %{type: :directory}} <- File.lstat(stage),
         :ok <-
           File.write(Path.join(stage, "BUNDLE.md"), artifacts.markdown, [:binary, :exclusive]),
         :ok <- File.write(Path.join(stage, "bundle.json"), artifacts.json, [:binary, :exclusive]),
         :ok <- regular_file(Path.join(stage, "BUNDLE.md")),
         :ok <- regular_file(Path.join(stage, "bundle.json")) do
      :ok
    else
      _ -> error(:path_rejected, "Could not stage the complete bundle")
    end
  end

  defp publish_stage(stage, destination, artifacts) do
    with {:error, :enoent} <- File.lstat(destination),
         :ok <- File.rename(stage, destination) do
      :ok
    else
      _ -> collided(destination, artifacts)
    end
  end

  defp collided(destination, artifacts) do
    case existing_destination(destination, artifacts) do
      :identical -> :ok
      _ -> error(:path_rejected, "Bundle publication collided with an existing destination")
    end
  end

  defp cleanup_stage(stage) do
    case File.lstat(stage) do
      {:ok, _} -> File.rm_rf(stage)
      _ -> :ok
    end
  end

  defp strict_descendant?(path, root), do: path != root and within?(path, root)

  defp within?(path, root),
    do: path == root or String.starts_with?(path, String.trim_trailing(root, "/") <> "/")

  defp error(type, message), do: {:error, Error.new(type, message, %{})}
end
