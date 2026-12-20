defmodule Fablebook.Canon.Tokens do
  @moduledoc false

  alias Fablebook.Error

  @max_file_bytes 1_048_576
  @max_depth 32
  @max_tokens 10_000

  @types ~w(color dimension duration cubicBezier fontFamily typography number boolean string)

  @spec load([String.t()], keyword()) ::
          {:ok, %{tokens: map(), raw: map(), digests: map()}} | {:error, Error.t()}
  def load(files, opts \\ [])

  def load(files, opts) when is_list(files) and is_list(opts) do
    with {:ok, loaded} <- read_files(files),
         {:ok, tokens, raw, digests} <- normalize_files(loaded) do
      {:ok, %{tokens: tokens, raw: raw, digests: digests}}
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
    case File.read(path) do
      {:ok, bytes} when byte_size(bytes) <= @max_file_bytes ->
        {:ok, bytes}

      {:ok, _bytes} ->
        {:error,
         invalid("Token file exceeds 1 MiB", %{
           file: path,
           fix: "Split the token file so it stays under 1 MiB"
         })}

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
    case walk(tree, [], nil, file, %{}, 0) do
      {:ok, tokens, _count} -> {:ok, tokens}
      {:error, error} -> {:error, error}
    end
  end

  defp walk(node, path, inherited_type, file, acc, count) when is_map(node) do
    if Map.has_key?(node, "$value") do
      token(node, path, inherited_type, file, acc, count)
    else
      group(node, path, inherited_type, file, acc, count)
    end
  end

  defp walk(_node, path, _inherited_type, file, _acc, _count) do
    {:error,
     invalid("Token group must be a JSON object", %{
       file: file,
       path: token_path(path),
       fix: "Use a JSON object for every group"
     })}
  end

  defp token(_node, path, _inherited_type, file, _acc, count) when count >= @max_tokens do
    {:error,
     invalid("Token set exceeds 10,000 tokens", %{
       file: file,
       path: token_path(path),
       fix: "Split the token set into smaller files"
     })}
  end

  defp token(node, path, inherited_type, file, acc, count) do
    type = Map.get(node, "$type", inherited_type)

    with {:ok, value} <- normalize_value(node["$value"], type, file, path) do
      token = %{
        path: token_path(path),
        type: type,
        value: value,
        description: node["$description"],
        extensions: node["$extensions"],
        deprecated: node["$deprecated"],
        raw: node
      }

      {:ok, Map.put(acc, token.path, token), count + 1}
    end
  end

  defp group(node, path, inherited_type, file, acc, count) do
    with :ok <- check_depth(path, file),
         :ok <- check_group_entries(node, path, file) do
      walk_children(node, path, Map.get(node, "$type", inherited_type), file, acc, count)
    end
  end

  defp walk_children(node, path, type, file, acc, count) do
    node
    |> Enum.reject(fn {key, value} ->
      String.starts_with?(key, "$") or
        (key == "contrast" and is_number(value) and annotation_path?(path))
    end)
    |> Enum.reduce_while({:ok, acc, count}, fn {key, child}, {:ok, acc, count} ->
      case walk(child, path ++ [key], type, file, acc, count) do
        {:ok, acc, count} -> {:cont, {:ok, acc, count}}
        {:error, error} -> {:halt, {:error, error}}
      end
    end)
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
      {"$" <> _key, _value}, :ok ->
        {:cont, :ok}

      {"contrast", value}, :ok when is_number(value) ->
        if annotation_path?(path) do
          {:cont, :ok}
        else
          {:halt,
           {:error,
            invalid("Numeric contrast is only allowed under color.contrast-pairs.<pair>.<scheme>",
              file: file,
              path: token_path(path ++ ["contrast"]),
              value: value,
              fix: "Move the annotation to color.contrast-pairs.<pair>.<scheme>.contrast"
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
    {:error,
     invalid("Unknown token type", %{
       file: file,
       path: token_path(path),
       value: type,
       fix: "Use one of the documented DTCG value types"
     })}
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
