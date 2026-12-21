defmodule Fablebook.Canon do
  @moduledoc """
  Loads a Book's brand and product canon into one resolved struct.

  `load/1` is the only caller-facing filesystem entry point for the canon. It
  reads the checked-in brand and product roots and the sibling `provenance.json`,
  then returns the merged entries and tokens, the resolved scheme and contrast
  report, the verified provenance, and a digest map for catalog reloads. It
  never writes a file, never reads the ignored source cache, and starts no
  process.
  """

  alias Fablebook.Canon.{Contrast, Entry, Frontmatter, Layers, Provenance, Scheme, Tokens}
  alias Fablebook.Error

  @enforce_keys [:entries, :tokens, :scheme, :contrast, :provenance, :digests]
  defstruct [:entries, :tokens, :scheme, :contrast, :provenance, :digests]

  @type t :: %__MODULE__{
          entries: [struct()],
          tokens: %{String.t() => map()},
          scheme: map(),
          contrast: map(),
          provenance: map(),
          digests: %{String.t() => binary()}
        }

  @max_file_bytes 1_048_576
  @message "Canon is invalid"

  @spec load(map()) :: {:ok, t()} | {:error, Error.t()}
  def load(%{brand: brand, product: product}) when is_binary(brand) and is_binary(product) do
    cwd = File.cwd!()

    with {:ok, brand_root} <- resolve_root(cwd, brand),
         {:ok, product_root} <- resolve_root(cwd, product),
         design_root = common_parent(brand_root, product_root),
         :ok <-
           Scheme.reject_resolvers([
             Path.join(brand_root, "tokens"),
             Path.join(product_root, "tokens"),
             design_root
           ]),
         {:ok, brand_files} <- markdown_files(brand_root),
         {:ok, product_files} <- markdown_files(product_root),
         {:ok, brand_entries, brand_entry_digests} <- load_entries(brand_files, "brand", cwd),
         {:ok, product_entries, product_entry_digests} <-
           load_entries(product_files, "product", cwd),
         :ok <- Entry.validate_set(brand_entries),
         :ok <- Entry.validate_set(product_entries),
         {:ok, brand_token_files} <- token_files(brand_root),
         {:ok, product_token_files} <- token_files(product_root),
         {:ok, brand_loaded} <- Tokens.load(brand_token_files, []),
         {:ok, product_loaded} <-
           Tokens.load(product_token_files, resolve_against: brand_loaded.tokens),
         {:ok, product_waivers, waiver_digest} <- load_waivers(product_root),
         merged_tokens = Map.merge(brand_loaded.tokens, product_loaded.tokens),
         merged_raw = deep_merge(brand_loaded.raw, product_loaded.raw),
         scheme_path = Path.join([brand_root, "tokens", "scheme.json"]),
         {:ok, scheme} <- Scheme.load(scheme_path, merged_tokens),
         {:ok, contrast} <- Contrast.check(%{tokens: merged_tokens, raw: merged_raw}),
         {:ok, merged} <-
           Layers.merge(
             %{entries: brand_entries, tokens: brand_loaded.tokens, waivers: %{}},
             %{entries: product_entries, tokens: product_loaded.tokens, waivers: product_waivers}
           ),
         :ok <- Entry.validate_set(merged.entries),
         host_root = Path.dirname(design_root),
         provenance_path = Path.join(design_root, "provenance.json"),
         {:ok, provenance} <- Provenance.load(provenance_path, host_root),
         {:ok, scheme_digest} <- file_digest(scheme_path),
         {:ok, provenance_digest} <- file_digest(provenance_path) do
      digests =
        brand_entry_digests
        |> Map.merge(product_entry_digests)
        |> Map.merge(relative_digests(brand_loaded.digests, cwd))
        |> Map.merge(relative_digests(product_loaded.digests, cwd))
        |> Map.put(Path.relative_to(scheme_path, cwd), scheme_digest)
        |> Map.put(Path.relative_to(provenance_path, cwd), provenance_digest)
        |> put_waiver_digest(waiver_digest, cwd)

      {:ok,
       %__MODULE__{
         entries: merged.entries,
         tokens: merged.tokens,
         scheme: scheme,
         contrast: contrast,
         provenance: provenance,
         digests: digests
       }}
    end
  end

  def load(_declaration) do
    {:error,
     Error.new(:canon_invalid, @message, %{
       fix: ~s(Declare canon: [brand: "design/brand", product: "design/product"])
     })}
  end

  defp resolve_root(cwd, path) do
    with :ok <- safe_declared_path(path),
         {:ok, absolute} <- expand_under(cwd, path),
         :ok <- inspect_dirs(cwd, Path.split(Path.relative_to(absolute, cwd))) do
      {:ok, absolute}
    else
      {:error, %Error{} = error} -> {:error, error}
    end
  end

  defp expand_under(cwd, path) do
    absolute = Path.expand(path, cwd)
    prefix = if String.ends_with?(cwd, "/"), do: cwd, else: cwd <> "/"

    if String.starts_with?(absolute, prefix),
      do: {:ok, absolute},
      else: {:error, path_rejected(path)}
  end

  defp safe_declared_path(path) do
    cond do
      String.trim(path) == "" -> {:error, path_rejected(path)}
      :binary.match(path, <<0>>) != :nomatch -> {:error, path_rejected(path)}
      Path.type(path) != :relative -> {:error, path_rejected(path)}
      String.starts_with?(path, "~") -> {:error, path_rejected(path)}
      Enum.any?(Path.split(path), &(&1 in ["", ".", ".."])) -> {:error, path_rejected(path)}
      true -> :ok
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
        {:error, invalid("Canon root component is not a directory", %{file: path})}

      {:error, :enoent} ->
        {:error,
         invalid("Canon root is missing", %{file: path, fix: "Create the declared canon root"})}

      {:error, reason} ->
        {:error, invalid("Canon root cannot be inspected", %{file: path, reason: reason})}
    end
  end

  defp markdown_files(root), do: walk(root)

  defp walk(dir) do
    case File.ls(dir) do
      {:ok, names} ->
        names
        |> Enum.sort()
        |> Enum.reduce_while({:ok, []}, &collect_entry(&1, dir, &2))

      {:error, reason} ->
        {:error, invalid("Canon directory cannot be read", %{file: dir, reason: reason})}
    end
  end

  defp collect_entry(name, dir, {:ok, acc}) do
    case walk_entry(Path.join(dir, name), name) do
      {:ok, files} -> {:cont, {:ok, acc ++ files}}
      {:error, error} -> {:halt, {:error, error}}
    end
  end

  defp walk_entry(path, name) do
    case File.lstat(path) do
      {:ok, %{type: :directory}} ->
        walk(path)

      {:ok, %{type: :symlink}} ->
        {:error, path_rejected(path)}

      {:ok, %{type: :regular}} ->
        {:ok, if(String.ends_with?(name, ".md"), do: [path], else: [])}

      {:ok, _stat} ->
        {:error, invalid("Canon entry is not a regular file", %{file: path})}

      {:error, reason} ->
        {:error, invalid("Canon entry cannot be inspected", %{file: path, reason: reason})}
    end
  end

  defp load_entries(files, layer, cwd) do
    files
    |> Enum.reduce_while({:ok, [], %{}}, fn path, {:ok, entries, digests} ->
      case load_entry(path, layer, cwd) do
        {:ok, entry, digest} ->
          relative = Path.relative_to(path, cwd)
          {:cont, {:ok, [entry | entries], Map.put(digests, relative, digest)}}

        {:error, error} ->
          {:halt, {:error, error}}
      end
    end)
    |> case do
      {:ok, entries, digests} -> {:ok, Enum.reverse(entries), digests}
      error -> error
    end
  end

  defp load_entry(path, layer, cwd) do
    relative = Path.relative_to(path, cwd)

    with {:ok, bytes} <- read_regular(path),
         {:ok, parsed} <- Frontmatter.parse(bytes, relative),
         {:ok, entry} <- Entry.from_frontmatter(parsed, relative) do
      {:ok, %{entry | layer: layer}, digest(bytes)}
    end
  end

  defp token_files(root) do
    dir = Path.join(root, "tokens")

    case File.ls(dir) do
      {:ok, names} ->
        names
        |> Enum.filter(&String.ends_with?(&1, ".tokens.json"))
        |> Enum.sort()
        |> Enum.map(&Path.join(dir, &1))
        |> regular_files()

      {:error, :enoent} ->
        {:ok, []}

      {:error, reason} ->
        {:error, invalid("Canon token directory cannot be read", %{file: dir, reason: reason})}
    end
  end

  defp regular_files(files) do
    Enum.reduce_while(files, {:ok, []}, fn path, {:ok, acc} ->
      case File.lstat(path) do
        {:ok, %{type: :regular}} ->
          {:cont, {:ok, [path | acc]}}

        {:ok, %{type: :symlink}} ->
          {:halt, {:error, path_rejected(path)}}

        {:ok, _stat} ->
          {:halt, {:error, invalid("Token path is not a regular file", %{file: path})}}

        {:error, reason} ->
          {:halt,
           {:error, invalid("Token file cannot be inspected", %{file: path, reason: reason})}}
      end
    end)
    |> case do
      {:ok, files} -> {:ok, Enum.reverse(files)}
      error -> error
    end
  end

  defp load_waivers(product_root) do
    path = Path.join(product_root, "waivers.json")

    case File.read(path) do
      {:ok, bytes} ->
        case parse_waivers(path, bytes) do
          {:ok, waivers} -> {:ok, waivers, {path, digest(bytes)}}
          error -> error
        end

      {:error, :enoent} ->
        {:ok, %{}, nil}

      {:error, reason} ->
        {:error, invalid("Waiver file cannot be read", %{file: path, reason: reason})}
    end
  end

  defp put_waiver_digest(digests, nil, _cwd), do: digests

  defp put_waiver_digest(digests, {path, digest}, cwd),
    do: Map.put(digests, Path.relative_to(path, cwd), digest)

  defp parse_waivers(path, bytes) do
    case JSON.decode(bytes) do
      {:ok, %{"format" => "fablebook-canon-waivers/v1", "tokens" => tokens}}
      when is_list(tokens) ->
        reduce_waivers(tokens, path)

      _ ->
        {:error,
         invalid("Waiver file must declare fablebook-canon-waivers/v1", %{
           file: path,
           fix: "Set format and a tokens list"
         })}
    end
  rescue
    _ ->
      {:error,
       invalid("Waiver file is not valid JSON", %{file: path, fix: "Fix the JSON syntax"})}
  end

  defp reduce_waivers(tokens, path) do
    Enum.reduce_while(tokens, {:ok, %{}}, fn entry, {:ok, acc} ->
      case waiver_entry(entry, path) do
        {:ok, {token_path, reason}} -> {:cont, {:ok, Map.put(acc, token_path, reason)}}
        {:error, error} -> {:halt, {:error, error}}
      end
    end)
  end

  defp waiver_entry(%{"path" => token_path, "reason" => reason}, path)
       when is_binary(token_path) and is_binary(reason) do
    if String.trim(reason) == "" do
      {:error,
       invalid("Token waiver reason must be nonempty", %{
         file: path,
         path: token_path,
         fix: "Write a nonempty reason"
       })}
    else
      {:ok, {token_path, reason}}
    end
  end

  defp waiver_entry(_entry, path) do
    {:error,
     invalid("Token waiver entry is invalid", %{
       file: path,
       fix: "Use a path and reason for every token waiver"
     })}
  end

  defp read_regular(path) do
    case File.lstat(path) do
      {:ok, %{type: :regular, size: size}} when size > 0 and size <= @max_file_bytes ->
        case File.read(path) do
          {:ok, bytes} ->
            {:ok, bytes}

          {:error, reason} ->
            {:error, invalid("Canon file cannot be read", %{file: path, reason: reason})}
        end

      {:ok, %{type: :regular}} ->
        {:error, invalid("Canon file is empty", %{file: path})}

      {:ok, _stat} ->
        {:error, invalid("Canon path is not a regular file", %{file: path})}

      {:error, :enoent} ->
        {:error, invalid("Canon file is missing", %{file: path})}

      {:error, reason} ->
        {:error, invalid("Canon file cannot be read", %{file: path, reason: reason})}
    end
  end

  defp common_parent(left, right) do
    left
    |> Path.split()
    |> Enum.zip(Path.split(right))
    |> Enum.take_while(fn {a, b} -> a == b end)
    |> Enum.map(&elem(&1, 0))
    |> Path.join()
  end

  defp file_digest(path) do
    case File.read(path) do
      {:ok, bytes} ->
        {:ok, digest(bytes)}

      {:error, reason} ->
        {:error, invalid("Canon file cannot be read", %{file: path, reason: reason})}
    end
  end

  defp relative_digests(digests, cwd) do
    Map.new(digests, fn {path, digest} -> {Path.relative_to(path, cwd), digest} end)
  end

  defp deep_merge(left, right) do
    Map.merge(left, right, fn _key, left_value, right_value ->
      if is_map(left_value) and is_map(right_value) do
        deep_merge(left_value, right_value)
      else
        right_value
      end
    end)
  end

  defp digest(bytes), do: Base.encode16(:crypto.hash(:sha256, bytes), case: :lower)

  defp path_rejected(path) do
    Error.new(:path_rejected, "Canon path is outside the host root", %{
      path: path,
      fix: "Use a relative canon path without '.', '..', NUL, a leading slash or a leading tilde"
    })
  end

  defp invalid(message, details), do: Error.new(:canon_invalid, message, details)
end
