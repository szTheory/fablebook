defmodule Fablebook.Canon.Tokens do
  @moduledoc false

  alias Fablebook.Bundle.JSON, as: BundleJSON
  alias Fablebook.Error

  @max_file_bytes 1_048_576
  @max_depth 32
  @max_tokens 10_000
  @max_alias_links 16

  @types ~w(color dimension duration cubicBezier fontFamily typography number boolean string)
  @group_keys ["$type", "$description", "$extensions", "$deprecated"]

  @spec load([String.t()], keyword()) ::
          {:ok, %{tokens: map(), raw: map(), digests: map()}} | {:error, Error.t()}
  def load(files, opts \\ [])

  def load(files, opts) when is_list(files) and is_list(opts) do
    with {:ok, loaded} <- read_files(files),
         {:ok, tokens, raw, digests} <- normalize_files(loaded),
         {:ok, resolved} <- resolve_all(tokens, Keyword.get(opts, :resolve_against, %{})) do
      {:ok, %{tokens: Map.take(resolved, Map.keys(tokens)), raw: raw, digests: digests}}
    end
  end

  def load(_files, _opts) do
    {:error,
     invalid("Token load expects a list of file paths", %{
       fix: "Pass a list of project-relative token file paths"
     })}
  end

  @spec normalize_color(term()) :: {:ok, map()} | {:error, Error.t()}
  def normalize_color(value), do: normalize_color(value, nil, nil)

  @spec canonical(term()) :: binary()
  def canonical(raw), do: BundleJSON.encode(raw)

  @spec resolve_aliases(map()) :: {:ok, map()} | {:error, Error.t()}
  def resolve_aliases(tokens) when is_map(tokens) do
    Enum.reduce_while(tokens, {:ok, %{}}, fn {path, token}, {:ok, acc} ->
      case resolve_entry(path, token, tokens) do
        {:ok, resolved} -> {:cont, {:ok, Map.put(acc, path, resolved)}}
        {:error, error} -> {:halt, {:error, error}}
      end
    end)
  end

  defp resolve_entry(path, token, tokens) do
    with {:ok, value, type} <- resolve_token(token, tokens, MapSet.new([path]), 0),
         :ok <- check_alias_type(token, type) do
      {:ok, resolved_token(token, value, type)}
    end
  end

  def resolve_aliases(_tokens) do
    {:error, invalid("Alias resolution expects a token map", %{fix: "Pass the loaded token map"})}
  end

  defp resolve_all(tokens, resolve_against) when is_map(resolve_against) do
    resolve_against
    |> Map.merge(tokens)
    |> resolve_aliases()
  end

  defp resolve_all(_tokens, _resolve_against) do
    {:error, invalid("resolve_against must be a token map", %{fix: "Pass the brand token map"})}
  end

  defp resolve_token(%{alias: nil} = token, _tokens, _visited, _links),
    do: {:ok, token.value, token.type}

  defp resolve_token(%{alias: alias} = token, tokens, visited, links) do
    cond do
      links >= @max_alias_links ->
        {:error, alias_error("Alias chain exceeds 16 links", token, alias)}

      MapSet.member?(visited, alias) ->
        {:error, alias_error("Alias cycle detected", token, alias)}

      true ->
        case Map.fetch(tokens, alias) do
          {:ok, target} -> resolve_token(target, tokens, MapSet.put(visited, alias), links + 1)
          :error -> {:error, alias_error("Alias target is missing", token, alias)}
        end
    end
  end

  defp resolved_token(%{alias: nil} = token, _value, _type), do: token

  defp resolved_token(token, value, type),
    do: %{token | resolved: value, type: token.type || type}

  defp check_alias_type(%{alias: nil}, _type), do: :ok
  defp check_alias_type(%{type: nil}, _type), do: :ok
  defp check_alias_type(%{type: type}, type), do: :ok

  defp check_alias_type(token, type) do
    {:error,
     invalid("Alias type does not match its target", %{
       path: token.path,
       value: token.type,
       target_type: type,
       fix: "Use the target token's type or remove the alias type"
     })}
  end

  defp alias_error(message, token, alias) do
    invalid(message, %{
      path: token.path,
      alias: alias,
      fix: "Point the alias at a token in the merged set without a cycle"
    })
  end

  defp read_files(files) do
    files
    |> Enum.reduce_while({:ok, []}, fn path, {:ok, acc} ->
      case read_file(path) do
        {:ok, bytes} -> {:cont, {:ok, [{path, bytes} | acc]}}
        {:error, error} -> {:halt, {:error, error}}
      end
    end)
    |> case do
      {:ok, loaded} -> {:ok, Enum.reverse(loaded)}
      error -> error
    end
  end

  defp read_file(path) when is_binary(path) do
    case File.lstat(path) do
      {:ok, %{type: :regular, size: size}} when size > @max_file_bytes ->
        {:error,
         invalid("Token file exceeds 1 MiB", %{
           file: path,
           fix: "Split the token file so it stays under 1 MiB"
         })}

      {:ok, %{type: :regular}} ->
        case File.read(path) do
          {:ok, bytes} ->
            {:ok, bytes}

          {:error, reason} ->
            {:error,
             invalid("Token file cannot be read", %{
               file: path,
               reason: reason,
               fix: "Check the token file path and permissions"
             })}
        end

      {:ok, _stat} ->
        {:error,
         invalid("Token path is not a regular file", %{
           file: path,
           fix: "Use a regular token file"
         })}

      {:error, :enoent} ->
        {:error,
         invalid("Token file is missing", %{file: path, fix: "Check the token file path"})}

      {:error, reason} ->
        {:error,
         invalid("Token file cannot be read", %{
           file: path,
           reason: reason,
           fix: "Check the token file path and permissions"
         })}
    end
  end

  defp read_file(_path) do
    {:error, invalid("Token file path must be a string", %{fix: "Pass paths as strings"})}
  end

  defp normalize_files(loaded) do
    loaded
    |> Enum.reduce_while({:ok, %{}, %{}, %{}}, fn {path, bytes}, {:ok, tokens, raw, digests} ->
      case normalize_file(path, bytes) do
        {:ok, file_tokens, tree} ->
          {:cont,
           {:ok, Map.merge(tokens, file_tokens), deep_merge(raw, tree),
            Map.put(digests, path, digest(bytes))}}

        {:error, error} ->
          {:halt, {:error, error}}
      end
    end)
    |> case do
      {:ok, tokens, raw, digests} -> {:ok, tokens, raw, digests}
      error -> error
    end
  end

  defp normalize_file(path, bytes) do
    with {:ok, tree} <- decode(path, bytes),
         {:ok, tokens} <- traverse(tree, path) do
      {:ok, tokens, tree}
    end
  end

  defp decode(path, bytes) do
    case JSON.decode(bytes) do
      {:ok, tree} when is_map(tree) ->
        {:ok, tree}

      _ ->
        {:error,
         invalid("Token file must decode to a JSON object", %{
           file: path,
           fix: "Wrap the tokens in a JSON object"
         })}
    end
  rescue
    _ ->
      {:error, invalid("Token file is not valid JSON", %{file: path, fix: "Fix the JSON syntax"})}
  end

  defp traverse(tree, file) do
    inherited = %{type: nil, description: nil, extensions: nil, deprecated: nil}

    case walk(tree, [], inherited, file, %{}, 0) do
      {:ok, tokens, _count} -> {:ok, tokens}
      {:error, error} -> {:error, error}
    end
  end

  defp walk(node, path, inherited, file, acc, count) when is_map(node) do
    if Map.has_key?(node, "$value") do
      token(node, path, inherited, file, acc, count)
    else
      group(node, path, inherited, file, acc, count)
    end
  end

  defp walk(_node, path, _inherited, file, _acc, _count) do
    {:error,
     invalid("Token group must be a JSON object", %{
       file: file,
       path: token_path(path),
       fix: "Use a JSON object for every group"
     })}
  end

  defp token(_node, path, _inherited, file, _acc, count) when count >= @max_tokens do
    {:error,
     invalid("Token set exceeds 10,000 tokens", %{
       file: file,
       path: token_path(path),
       fix: "Split the token set into smaller files"
     })}
  end

  defp token(node, path, inherited, file, acc, count) do
    type = Map.get(node, "$type", inherited.type)

    with :ok <- check_depth(path, file),
         :ok <- check_token_entries(node, file, path),
         :ok <- check_extensions(node["$extensions"], file, path),
         {:ok, value} <- token_value(node["$value"], type, file, path) do
      token = %{
        path: token_path(path),
        type: type,
        value: value,
        description: Map.get(node, "$description", inherited.description),
        extensions: Map.get(node, "$extensions", inherited.extensions),
        deprecated: Map.get(node, "$deprecated", inherited.deprecated),
        raw: node,
        alias: alias_of(value),
        resolved: nil
      }

      {:ok, Map.put(acc, token.path, token), count + 1}
    end
  end

  defp group(node, path, inherited, file, acc, count) do
    with :ok <- check_depth(path, file),
         :ok <- check_group_entries(node, path, file),
         :ok <- check_extensions(node["$extensions"], file, path) do
      walk_children(node, path, inherit(node, inherited), file, acc, count)
    end
  end

  defp check_token_entries(node, file, path) do
    Enum.reduce_while(node, :ok, fn
      {"$value", _value}, :ok ->
        {:cont, :ok}

      {key, _value}, :ok when key in @group_keys ->
        {:cont, :ok}

      {key, value}, :ok ->
        {:halt,
         {:error,
          invalid("Token contains an unexpected key", %{
            file: file,
            path: token_path(path ++ [key]),
            value: value,
            fix: "Use only $value, $type, $description, $extensions and $deprecated on a token"
          })}}
    end)
  end

  defp inherit(node, inherited) do
    %{
      type: Map.get(node, "$type", inherited.type),
      description: Map.get(node, "$description", inherited.description),
      extensions: Map.get(node, "$extensions", inherited.extensions),
      deprecated: Map.get(node, "$deprecated", inherited.deprecated)
    }
  end

  defp walk_children(node, path, inherited, file, acc, count) do
    node
    |> Enum.reject(fn {key, value} ->
      String.starts_with?(key, "$") or
        (key == "contrast" and is_number(value) and annotation_path?(path))
    end)
    |> Enum.reduce_while({:ok, acc, count}, fn {key, child}, {:ok, acc, count} ->
      case walk(child, path ++ [key], inherited, file, acc, count) do
        {:ok, acc, count} -> {:cont, {:ok, acc, count}}
        {:error, error} -> {:halt, {:error, error}}
      end
    end)
  end

  defp token_value(value, type, file, path) do
    if alias_of(value) do
      with :ok <- check_declared_type(type, file, path), do: {:ok, value}
    else
      normalize_value(value, type, file, path)
    end
  end

  defp check_declared_type(nil, _file, _path), do: :ok
  defp check_declared_type(type, _file, _path) when type in @types, do: :ok

  defp check_declared_type(type, file, path),
    do: {:error, unknown_type(type, file, path)}

  defp alias_of("{" <> _rest = value) when byte_size(value) >= 3 do
    inner = String.slice(value, 1, byte_size(value) - 2)

    if String.ends_with?(value, "}") and inner != "" and not String.contains?(inner, ["{", "}"]),
      do: inner
  end

  defp alias_of(_value), do: nil

  defp check_extensions(nil, _file, _path), do: :ok
  defp check_extensions(extensions, _file, _path) when is_map(extensions), do: :ok

  defp check_extensions(extensions, file, path) do
    {:error,
     invalid("$extensions must be a JSON object", %{
       file: file,
       path: token_path(path),
       value: extensions,
       fix: "Use a JSON object for $extensions"
     })}
  end

  defp check_depth(path, file) do
    if length(path) > @max_depth do
      {:error,
       invalid("Token nesting exceeds 32 levels", %{
         file: file,
         path: token_path(path),
         fix: "Flatten the token groups"
       })}
    else
      :ok
    end
  end

  defp check_group_entries(node, path, file) do
    Enum.reduce_while(node, :ok, fn
      {key, _value}, :ok when key in @group_keys ->
        {:cont, :ok}

      {"$" <> key, value}, :ok ->
        {:halt,
         {:error,
          invalid("Unknown token group key", %{
            file: file,
            path: token_path(path ++ ["$" <> key]),
            value: value,
            fix: "Use only $type, $description, $extensions and $deprecated on a group"
          })}}

      {"contrast", value}, :ok when is_number(value) ->
        if annotation_path?(path) do
          {:cont, :ok}
        else
          {:halt,
           {:error,
            invalid(
              "Numeric contrast is only allowed under color.contrast-pairs.<pair>.<scheme>",
              %{
                file: file,
                path: token_path(path ++ ["contrast"]),
                value: value,
                fix: "Move the annotation to color.contrast-pairs.<pair>.<scheme>.contrast"
              }
            )}}
        end

      {_key, value}, :ok when is_map(value) ->
        {:cont, :ok}

      {key, value}, :ok ->
        {:halt,
         {:error,
          invalid("Unexpected value in a token group", %{
            file: file,
            path: token_path(path ++ [key]),
            value: value,
            fix: "Use a JSON object for every group child"
          })}}
    end)
  end

  defp annotation_path?(path), do: match?(["color", "contrast-pairs", _, _], path)

  defp normalize_value(_value, type, file, path) when type not in @types do
    {:error, unknown_type(type, file, path)}
  end

  defp normalize_value(value, "color", file, path), do: normalize_color(value, file, path)

  defp normalize_value(value, "dimension", file, path),
    do: dimension(value, ["px", "rem"], file, path)

  defp normalize_value(value, "duration", file, path),
    do: dimension(value, ["ms", "s"], file, path)

  defp normalize_value(value, "cubicBezier", file, path) do
    if is_list(value) and length(value) == 4 and Enum.all?(value, &is_number/1) do
      {:ok, value}
    else
      wrong_value("cubicBezier", value, file, path)
    end
  end

  defp normalize_value(value, "fontFamily", _file, _path) when is_binary(value), do: {:ok, value}

  defp normalize_value(value, "fontFamily", file, path) do
    if is_list(value) and value != [] and Enum.all?(value, &is_binary/1) do
      {:ok, value}
    else
      wrong_value("fontFamily", value, file, path)
    end
  end

  defp normalize_value(value, "typography", file, path), do: typography(value, file, path)

  defp normalize_value(value, "number", _file, _path) when is_number(value), do: {:ok, value}

  defp normalize_value(value, "boolean", _file, _path) when is_boolean(value), do: {:ok, value}

  defp normalize_value(value, "string", _file, _path) when is_binary(value), do: {:ok, value}

  defp normalize_value(value, type, file, path), do: wrong_value(type, value, file, path)

  defp dimension(%{"value" => number, "unit" => unit} = value, units, file, path)
       when is_number(number) do
    if unit in units do
      {:ok, value}
    else
      wrong_value("dimension with unit in #{Enum.join(units, ", ")}", value, file, path)
    end
  end

  defp dimension(value, units, file, path) do
    wrong_value("dimension with unit in #{Enum.join(units, ", ")}", value, file, path)
  end

  defp typography(%{} = value, file, path) do
    valid? =
      font_family?(value["fontFamily"]) and dimension_map?(value["fontSize"]) and
        is_number(value["fontWeight"]) and line_height?(value["lineHeight"]) and
        optional_dimension?(value["letterSpacing"])

    if valid?, do: {:ok, value}, else: wrong_value("typography", value, file, path)
  end

  defp typography(value, file, path), do: wrong_value("typography", value, file, path)

  defp font_family?(value) when is_binary(value), do: true

  defp font_family?(value),
    do: is_list(value) and value != [] and Enum.all?(value, &is_binary/1)

  defp dimension_map?(%{"value" => number, "unit" => unit}),
    do: is_number(number) and is_binary(unit)

  defp dimension_map?(_value), do: false

  defp line_height?(value), do: is_number(value) or dimension_map?(value)

  defp optional_dimension?(nil), do: true
  defp optional_dimension?(value), do: dimension_map?(value)

  defp wrong_value(expected, value, file, path) do
    {:error,
     invalid("Token value does not match its type", %{
       file: file,
       path: token_path(path),
       value: value,
       fix: "Use a valid #{expected} value"
     })}
  end

  defp unknown_type(type, file, path) do
    invalid("Unknown token type", %{
      file: file,
      path: token_path(path),
      value: type,
      fix: "Use one of the documented DTCG value types"
    })
  end

  defp normalize_color(%{"colorSpace" => space, "components" => components} = value, file, path)
       when is_binary(space) and is_list(components) do
    with :ok <- check_components(space, components, file, path),
         {:ok, alpha} <- check_alpha(Map.get(value, "alpha"), file, path),
         {:ok, hex} <- resolve_hex(space, components, Map.get(value, "hex"), file, path) do
      {:ok,
       %{
         color_space: space,
         components: components,
         alpha: alpha,
         hex: hex,
         css: css(hex, components, alpha)
       }}
    end
  end

  defp normalize_color(hex, file, path) when is_binary(hex) do
    case hex_channels(hex) do
      {:ok, channels} ->
        components = Enum.map(channels, &Float.round(&1 / 255, 4))

        {:ok,
         %{
           color_space: "srgb",
           components: components,
           alpha: nil,
           hex: String.upcase(hex),
           css: String.upcase(hex)
         }}

      :error ->
        {:error,
         invalid("Color string must be a #RRGGBB hex", %{
           file: file,
           path: token_path(path),
           value: hex,
           fix: "Use a #RRGGBB hex string or a DTCG color object"
         })}
    end
  end

  defp normalize_color(value, file, path) do
    {:error,
     invalid("Color value must be a DTCG color object or a #RRGGBB string", %{
       file: file,
       path: token_path(path),
       value: value,
       fix: "Use {colorSpace, components} or #RRGGBB"
     })}
  end

  defp check_components(space, components, file, path) do
    valid? =
      length(components) == 3 and Enum.all?(components, &is_number/1) and
        (space != "srgb" or Enum.all?(components, &in_unit_interval?/1))

    if valid? do
      :ok
    else
      {:error,
       invalid("Color components are out of range", %{
         file: file,
         path: token_path(path),
         value: components,
         fix: "Use three numbers, each between 0 and 1 for srgb"
       })}
    end
  end

  defp in_unit_interval?(value), do: value >= 0 and value <= 1

  defp check_alpha(nil, _file, _path), do: {:ok, nil}

  defp check_alpha(alpha, _file, _path) when is_number(alpha) and alpha >= 0 and alpha <= 1,
    do: {:ok, alpha}

  defp check_alpha(alpha, file, path) do
    {:error,
     invalid("Color alpha is out of range", %{
       file: file,
       path: token_path(path),
       value: alpha,
       fix: "Use an alpha between 0 and 1"
     })}
  end

  defp resolve_hex("srgb", components, nil, _file, _path) do
    {:ok, hex_from_components(components)}
  end

  defp resolve_hex("srgb", components, hex, file, path) do
    with {:ok, channels} <- hex_channels(hex, file, path),
         :ok <- check_hex_matches(components, channels, hex, file, path) do
      {:ok, String.upcase(hex)}
    end
  end

  defp resolve_hex(_space, _components, nil, file, path) do
    {:error,
     invalid("Non-srgb color requires a hex value", %{
       file: file,
       path: token_path(path),
       fix: "Add the hex field"
     })}
  end

  defp resolve_hex(_space, _components, hex, file, path) do
    with {:ok, _channels} <- hex_channels(hex, file, path), do: {:ok, String.upcase(hex)}
  end

  defp hex_channels(hex, file, path) do
    case hex_channels(hex) do
      {:ok, channels} ->
        {:ok, channels}

      :error ->
        {:error,
         invalid("Color hex must be #RRGGBB", %{
           file: file,
           path: token_path(path),
           value: hex,
           fix: "Use a #RRGGBB hex"
         })}
    end
  end

  defp hex_channels("#" <> digits = hex) when byte_size(hex) == 7 do
    if String.match?(digits, ~r/\A[0-9A-Fa-f]{6}\z/) do
      {:ok, for(<<pair::binary-size(2) <- digits>>, do: String.to_integer(pair, 16))}
    else
      :error
    end
  end

  defp hex_channels(_hex), do: :error

  defp check_hex_matches(components, channels, hex, file, path) do
    matches? =
      components
      |> Enum.zip(channels)
      |> Enum.all?(fn {component, channel} ->
        abs(component - channel / 255) <= 1 / 255 + 1.0e-9
      end)

    if matches? do
      :ok
    else
      {:error,
       invalid("Color hex does not match its components", %{
         file: file,
         path: token_path(path),
         value: hex,
         fix: "Make the hex agree with the components within 1/255"
       })}
    end
  end

  defp hex_from_components(components) do
    digits =
      components
      |> Enum.map(fn component -> component |> Kernel.*(255) |> round() |> min(255) |> max(0) end)
      |> Enum.map_join(fn channel ->
        channel |> Integer.to_string(16) |> String.pad_leading(2, "0")
      end)

    String.upcase("#" <> digits)
  end

  defp css(hex, _components, nil), do: hex
  defp css(hex, _components, 1), do: hex
  defp css(_hex, components, alpha), do: "rgba(#{rgb(components)}, #{alpha})"

  defp rgb(components) do
    Enum.map_join(components, ", ", fn component ->
      component |> Kernel.*(255) |> round() |> min(255) |> max(0)
    end)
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

  defp token_path(nil), do: nil
  defp token_path(path), do: Enum.join(path, ".")

  defp invalid(message, details), do: Error.new(:invalid_token_set, message, details)
end
