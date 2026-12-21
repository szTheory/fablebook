defmodule Fablebook.Canon.Provenance do
  @moduledoc false

  alias Fablebook.Error

  @format "fablebook-canon-provenance/v1"
  @notice "not cleared"
  @max_file_bytes 1_048_576

  @spec load(String.t(), String.t()) :: {:ok, map()} | {:error, Error.t()}
  def load(path, base) when is_binary(path) and is_binary(base) do
    with {:ok, bytes} <- read_regular(path),
         {:ok, decoded} <- decode(path, bytes),
         {:ok, provenance} <- validate(decoded, path),
         :ok <- verify(provenance, base) do
      {:ok, provenance}
    end
  end

  def load(_path, _base) do
    {:error,
     invalid("Provenance load expects a path and the host root", %{
       fix: "Pass provenance.json and the host root"
     })}
  end

  @spec verify(map(), String.t()) :: :ok | {:error, Error.t()}
  def verify(%{"files" => files}, base) when is_list(files) and is_binary(base) do
    Enum.reduce_while(files, :ok, fn
      %{"path" => relative, "sha256" => expected}, :ok ->
        case verify_file(base, relative, expected) do
          :ok -> {:cont, :ok}
          {:error, error} -> {:halt, {:error, error}}
        end

      _entry, :ok ->
        {:halt,
         {:error, invalid("Provenance file entry is invalid", %{fix: "Use a path and sha256"})}}
    end)
  end

  def verify(_provenance, _base) do
    {:error,
     invalid("Provenance verify expects a loaded provenance and the host root", %{
       fix: "Pass the loaded provenance and a host-root base"
     })}
  end

  defp verify_file(base, relative, expected) do
    with :ok <- safe_relative(relative),
         :ok <- inspect_file(base, relative),
         {:ok, bytes} <- File.read(Path.join([base | Path.split(relative)])) do
      actual = digest(bytes)

      if actual == expected do
        :ok
      else
        {:error,
         invalid("Provenance hash does not match the file", %{
           file: relative,
           expected: expected,
           actual: actual,
           fix: "Recompute the hash from the checked-in file"
         })}
      end
    else
      {:error, %Error{} = error} ->
        {:error, error}

      {:error, reason} ->
        {:error, invalid("Provenance file cannot be read", %{file: relative, reason: reason})}
    end
  end

  defp read_regular(path) do
    case File.lstat(path) do
      {:ok, %{type: :regular, size: size}} when size > 0 and size <= @max_file_bytes ->
        case File.read(path) do
          {:ok, bytes} ->
            {:ok, bytes}

          {:error, reason} ->
            {:error, invalid("Provenance file cannot be read", %{file: path, reason: reason})}
        end

      {:ok, %{type: :regular}} ->
        {:error,
         invalid("Provenance file is empty", %{file: path, fix: "Write the provenance JSON"})}

      {:ok, _stat} ->
        {:error,
         invalid("Provenance path is not a regular file", %{
           file: path,
           fix: "Use a regular provenance.json"
         })}

      {:error, :enoent} ->
        {:error,
         invalid("Provenance file is missing", %{file: path, fix: "Add design/provenance.json"})}

      {:error, reason} ->
        {:error, invalid("Provenance file cannot be read", %{file: path, reason: reason})}
    end
  end

  defp decode(path, bytes) do
    case JSON.decode(bytes) do
      {:ok, decoded} when is_map(decoded) ->
        {:ok, decoded}

      _ ->
        {:error,
         invalid("Provenance file must decode to a JSON object", %{
           file: path,
           fix: "Use a fablebook-canon-provenance/v1 object"
         })}
    end
  rescue
    _ ->
      {:error,
       invalid("Provenance file is not valid JSON", %{file: path, fix: "Fix the JSON syntax"})}
  end

  defp validate(
         %{
           "format" => @format,
           "source" => source,
           "files" => files,
           "entries" => entries,
           "notices" => notices
         } = provenance,
         path
       ) do
    with :ok <- validate_source(source, path),
         :ok <- validate_files(files, path),
         :ok <- validate_entries(entries, path),
         :ok <- validate_notices(notices, path) do
      {:ok, provenance}
    end
  end

  defp validate(_decoded, path) do
    {:error,
     invalid("Provenance is missing required keys", %{
       file: path,
       fix: "Declare format, source, files, entries and notices"
     })}
  end

  defp validate_source(%{"repository" => repository, "tag" => tag, "commit" => commit}, path)
       when is_binary(repository) and is_binary(tag) and is_binary(commit) do
    cond do
      String.trim(repository) == "" ->
        {:error,
         invalid("Provenance source repository is empty", %{
           file: path,
           fix: "Name the source repository"
         })}

      String.trim(tag) == "" ->
        {:error,
         invalid("Provenance source tag is empty", %{file: path, fix: "Pin the source tag"})}

      not Regex.match?(~r/\A[0-9a-f]{40}\z/, commit) ->
        {:error,
         invalid("Provenance commit must be a 40-character lowercase hex SHA", %{
           file: path,
           value: commit,
           fix: "Pin the source commit as 40 lowercase hex characters"
         })}

      true ->
        :ok
    end
  end

  defp validate_source(_source, path) do
    {:error,
     invalid("Provenance source is invalid", %{
       file: path,
       fix: "Declare source.repository, source.tag and source.commit"
     })}
  end

  defp validate_files(files, path) when is_list(files) and files != [] do
    Enum.reduce_while(files, :ok, fn
      %{"path" => relative, "sha256" => sha}, :ok ->
        with :ok <- safe_relative(relative),
             :ok <- check_hash(sha, relative, path) do
          {:cont, :ok}
        else
          {:error, error} -> {:halt, {:error, error}}
        end

      _entry, :ok ->
        {:halt,
         {:error,
          invalid("Provenance file entry is invalid", %{
            file: path,
            fix: "Use a path and sha256 for every file"
          })}}
    end)
  end

  defp validate_files(_files, path) do
    {:error,
     invalid("Provenance files must be a nonempty list", %{
       file: path,
       fix: "List at least one file with a hash"
     })}
  end

  defp validate_entries(entries, _path) when is_list(entries) do
    Enum.reduce_while(entries, :ok, fn entry, :ok ->
      case safe_relative(entry) do
        :ok -> {:cont, :ok}
        {:error, error} -> {:halt, {:error, error}}
      end
    end)
  end

  defp validate_entries(_entries, path) do
    {:error, invalid("Provenance entries must be a list of relative paths", %{file: path})}
  end

  defp validate_notices(notices, path) when is_list(notices) and notices != [] do
    if Enum.any?(notices, fn notice ->
         is_binary(notice) and String.contains?(String.downcase(notice), @notice)
       end) do
      :ok
    else
      {:error,
       invalid("Provenance notices must include the name-not-cleared notice", %{
         file: path,
         fix: "Add a notice saying the name is not cleared for real-world use"
       })}
    end
  end

  defp validate_notices(_notices, path) do
    {:error, invalid("Provenance notices must be a nonempty list", %{file: path})}
  end

  defp check_hash(sha, relative, path) do
    if is_binary(sha) and Regex.match?(~r/\A[0-9a-f]{64}\z/, sha) do
      :ok
    else
      {:error,
       invalid("Provenance hash must be 64 lowercase hex characters", %{
         file: path,
         path: relative,
         value: sha,
         fix: "Use a lowercase SHA-256 hex digest"
       })}
    end
  end

  defp safe_relative(path) when is_binary(path) do
    cond do
      path == "" ->
        {:error, path_rejected(path)}

      :binary.match(path, <<0>>) != :nomatch ->
        {:error, path_rejected(path)}

      Path.type(path) != :relative ->
        {:error, path_rejected(path)}

      String.starts_with?(path, "~") ->
        {:error, path_rejected(path)}

      Enum.any?(Path.split(path), &(&1 in ["", ".", ".."])) ->
        {:error, path_rejected(path)}

      true ->
        :ok
    end
  end

  defp safe_relative(_path), do: {:error, path_rejected(nil)}

  defp inspect_file(base, relative) do
    {dirs, [_file]} = relative |> Path.split() |> Enum.split(-1)

    with :ok <- inspect_dirs(base, dirs) do
      inspect_regular(Path.join([base | Path.split(relative)]))
    end
  end

  defp inspect_dirs(_current, []), do: :ok

  defp inspect_dirs(current, [component | rest]) do
    path = Path.join(current, component)

    case File.lstat(path) do
      {:ok, %{type: :symlink}} ->
        {:error, path_rejected(path)}

      {:ok, %{type: :directory}} ->
        inspect_dirs(path, rest)

      {:ok, _stat} ->
        {:error, invalid("Provenance path component is not a directory", %{file: path})}

      {:error, :enoent} ->
        {:error, invalid("Provenance file is missing", %{file: path})}

      {:error, reason} ->
        {:error, invalid("Provenance path cannot be inspected", %{file: path, reason: reason})}
    end
  end

  defp inspect_regular(path) do
    case File.lstat(path) do
      {:ok, %{type: :regular}} ->
        :ok

      {:ok, %{type: :symlink}} ->
        {:error, path_rejected(path)}

      {:ok, _stat} ->
        {:error, invalid("Provenance path is not a regular file", %{file: path})}

      {:error, :enoent} ->
        {:error, invalid("Provenance file is missing", %{file: path})}

      {:error, reason} ->
        {:error, invalid("Provenance file cannot be inspected", %{file: path, reason: reason})}
    end
  end

  defp digest(bytes), do: Base.encode16(:crypto.hash(:sha256, bytes), case: :lower)

  defp path_rejected(path) do
    Error.new(:path_rejected, "Provenance path is outside the host root", %{
      path: path,
      fix:
        "Use a host-root-relative path without '.', '..', NUL, a leading slash or a leading tilde"
    })
  end

  defp invalid(message, details), do: Error.new(:canon_invalid, message, details)
end
