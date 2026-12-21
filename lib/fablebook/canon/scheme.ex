defmodule Fablebook.Canon.Scheme do
  @moduledoc false

  alias Fablebook.Error

  @format "fablebook-scheme/v1"
  @groups ["color", "font", "motion", "radius", "space", "type"]

  @group_types %{
    "color" => ["color"],
    "font" => ["fontFamily"],
    "type" => ["typography"],
    "space" => ["dimension"],
    "radius" => ["dimension"],
    "motion" => ["duration", "cubicBezier"]
  }

  @spec load(String.t(), map()) :: {:ok, map()} | {:error, Error.t()}
  def load(path, tokens) when is_binary(path) and is_map(tokens) do
    with :ok <- reject_resolver(path),
         {:ok, decoded} <- read(path),
         :ok <- check_format(decoded, path),
         :ok <- check_default(decoded, path),
         {:ok, schemes} <- check_schemes(decoded["schemes"], path),
         {:ok, resolved} <- resolve_roles(schemes, path, tokens) do
      {:ok, %{format: @format, default: decoded["default"], schemes: resolved}}
    end
  end

  def load(_path, _tokens) do
    {:error,
     invalid("Scheme load expects a path and the loaded tokens", %{
       fix: "Call Scheme.load/2 with the scheme path and the token map"
     })}
  end

  @spec resolve(map(), String.t()) :: {:ok, map()} | {:error, Error.t()}
  def resolve(%{schemes: schemes}, name) when is_binary(name) do
    case Map.fetch(schemes, name) do
      {:ok, roles} ->
        {:ok, roles}

      :error ->
        {:error, invalid("Unknown scheme", %{scheme: name, fix: "Use one of: dark, light"})}
    end
  end

  def resolve(_scheme, _name) do
    {:error,
     invalid("Scheme resolve expects a loaded scheme and a name", %{fix: "Pass a scheme name"})}
  end

  @spec reject_resolvers([String.t()]) :: :ok | {:error, Error.t()}
  def reject_resolvers(dirs) when is_list(dirs) do
    Enum.find_value(dirs, :ok, fn dir ->
      case Path.wildcard(Path.join(dir, "*.resolver.json")) do
        [] -> nil
        [resolver | _rest] -> resolver_error(resolver)
      end
    end)
  end

  def reject_resolvers(_dirs) do
    {:error,
     invalid("Resolver check expects a list of directories", %{fix: "Pass the token roots"})}
  end

  defp reject_resolver(path), do: reject_resolvers([Path.dirname(path)])

  defp resolver_error(resolver) do
    {:error,
     invalid("A DTCG resolver is present but strict resolver support is deferred", %{
       file: resolver,
       fix: "Strict DTCG resolver support is deferred; use scheme.json"
     })}
  end

  defp read(path) do
    with {:ok, bytes} <- File.read(path),
         {:ok, decoded} when is_map(decoded) <- decode(path, bytes) do
      {:ok, decoded}
    else
      {:error, %Error{} = error} ->
        {:error, error}

      {:error, :enoent} ->
        {:error,
         invalid("Scheme file is missing", %{
           file: path,
           fix: "Add design/brand/tokens/scheme.json"
         })}

      _ ->
        {:error,
         invalid("Scheme file is not a JSON object", %{
           file: path,
           fix: "Use a fablebook-scheme/v1 JSON object"
         })}
    end
  end

  defp decode(path, bytes) do
    case JSON.decode(bytes) do
      {:ok, decoded} ->
        {:ok, decoded}

      _ ->
        {:error,
         invalid("Scheme file is not valid JSON", %{file: path, fix: "Fix the JSON syntax"})}
    end
  rescue
    _ ->
      {:error,
       invalid("Scheme file is not valid JSON", %{file: path, fix: "Fix the JSON syntax"})}
  end

  defp check_format(%{"format" => @format}, _path), do: :ok

  defp check_format(_decoded, path) do
    {:error,
     invalid("Scheme manifest must declare format #{@format}", %{
       file: path,
       fix: "Set format to #{@format}"
     })}
  end

  defp check_default(%{"default" => default}, _path) when default in ["dark", "light"], do: :ok

  defp check_default(%{"default" => default}, path) when is_binary(default) do
    {:error,
     invalid("Scheme default must name a declared scheme", %{
       file: path,
       value: default,
       fix: "Set default to light or dark"
     })}
  end

  defp check_default(_decoded, path) do
    {:error,
     invalid("Scheme manifest must declare a string default", %{
       file: path,
       fix: "Set default to light or dark"
     })}
  end

  defp check_schemes(schemes, path) when is_map(schemes) do
    names = schemes |> Map.keys() |> Enum.sort()

    with :ok <- check_names(names, path),
         :ok <- check_group_sets(schemes, path) do
      {:ok, schemes}
    end
  end

  defp check_schemes(_schemes, path) do
    {:error,
     invalid("Scheme manifest must declare a schemes object", %{
       file: path,
       fix: "Declare schemes.light and schemes.dark"
     })}
  end

  defp check_names(["dark", "light"], _path), do: :ok

  defp check_names(_names, path) do
    {:error,
     invalid("Scheme manifest must declare exactly the light and dark schemes", %{
       file: path,
       fix: "Declare schemes.light and schemes.dark and no other scheme"
     })}
  end

  defp check_group_sets(schemes, path) do
    group_sets =
      Enum.map(schemes, fn {_name, groups} ->
        if is_map(groups), do: groups |> Map.keys() |> Enum.sort(), else: :invalid
      end)

    cond do
      :invalid in group_sets ->
        {:error,
         invalid("Each scheme must be a group map", %{
           file: path,
           fix: "Use a JSON object for each scheme"
         })}

      hd(group_sets) != @groups ->
        {:error,
         invalid("Scheme must declare the six documented groups", %{
           file: path,
           value: hd(group_sets),
           fix: "Declare color, font, type, space, radius and motion in both schemes"
         })}

      length(Enum.uniq(group_sets)) == 1 ->
        check_role_sets(schemes, path)

      true ->
        {:error,
         invalid("Scheme groups differ between light and dark", %{
           file: path,
           fix: "Declare the same group keys in both schemes"
         })}
    end
  end

  defp check_role_sets(schemes, path) do
    [{first_name, first_groups} | rest] = Enum.sort_by(schemes, &elem(&1, 0))

    Enum.reduce_while(first_groups, :ok, fn {group, roles}, :ok ->
      case check_group_roles(first_name, group, roles, rest, path) do
        :ok -> {:cont, :ok}
        {:error, error} -> {:halt, {:error, error}}
      end
    end)
  end

  defp check_group_roles(_first_name, group, roles, rest, path) when is_map(roles) do
    expected = roles |> Map.keys() |> Enum.sort()

    case differing_scheme(rest, group, expected) do
      nil ->
        :ok

      name ->
        {:error,
         invalid("Scheme role keys differ", %{
           file: path,
           scheme: name,
           group: group,
           fix: "Declare the same role keys in both schemes"
         })}
    end
  end

  defp check_group_roles(first_name, group, _roles, _rest, path) do
    {:error,
     invalid("Scheme group must be a role map", %{
       file: path,
       scheme: first_name,
       group: group,
       fix: "Use a JSON object for each group"
     })}
  end

  defp differing_scheme(rest, group, expected) do
    Enum.find_value(rest, fn {name, groups} ->
      if roles_for(groups, group) != expected, do: name
    end)
  end

  defp roles_for(groups, group) when is_map(groups) do
    case Map.get(groups, group) do
      roles when is_map(roles) -> roles |> Map.keys() |> Enum.sort()
      _ -> :missing
    end
  end

  defp roles_for(_groups, _group), do: :missing

  defp resolve_roles(schemes, path, tokens) do
    Enum.reduce_while(schemes, {:ok, %{}}, fn {name, groups}, {:ok, acc} ->
      case resolve_scheme(groups, name, path, tokens) do
        {:ok, resolved} -> {:cont, {:ok, Map.put(acc, name, resolved)}}
        {:error, error} -> {:halt, {:error, error}}
      end
    end)
  end

  defp resolve_scheme(groups, name, path, tokens) do
    Enum.reduce_while(groups, {:ok, %{}}, fn {group, roles}, {:ok, acc} ->
      with {:ok, allowed_types} <- group_types(group, name, path),
           {:ok, resolved} <- resolve_group(roles, allowed_types, group, name, path, tokens) do
        {:cont, {:ok, Map.put(acc, group, resolved)}}
      else
        {:error, error} -> {:halt, {:error, error}}
      end
    end)
  end

  defp group_types(group, _name, _path) when is_map_key(@group_types, group) do
    {:ok, Map.fetch!(@group_types, group)}
  end

  defp group_types(group, name, path) do
    {:error,
     invalid("Unknown scheme group", %{
       file: path,
       scheme: name,
       group: group,
       fix: "Use one of: color, font, motion, radius, space, type"
     })}
  end

  defp resolve_group(roles, allowed_types, group, name, path, tokens) do
    Enum.reduce_while(roles, {:ok, %{}}, fn {role, token_path}, {:ok, acc} ->
      with true <- is_binary(token_path),
           {:ok, token} <- fetch_token(tokens, token_path, group, role, name, path),
           :ok <- check_type(token, allowed_types, token_path, group, role, name, path) do
        {:cont, {:ok, Map.put(acc, role, %{path: token_path, value: resolved_value(token)})}}
      else
        false ->
          {:halt,
           {:error,
            invalid("Scheme role must name a token path", %{
              file: path,
              scheme: name,
              group: group,
              role: role,
              fix: "Use a dotted token path string"
            })}}

        {:error, error} ->
          {:halt, {:error, error}}
      end
    end)
  end

  defp fetch_token(tokens, token_path, group, role, name, path) do
    case Map.fetch(tokens, token_path) do
      {:ok, token} ->
        {:ok, token}

      :error ->
        {:error,
         invalid("Scheme role points at a missing token", %{
           file: path,
           scheme: name,
           group: group,
           role: role,
           path: token_path,
           fix: "Add the token or fix the role path"
         })}
    end
  end

  defp check_type(%{type: type}, allowed_types, token_path, group, role, name, path) do
    if type in allowed_types do
      :ok
    else
      {:error,
       invalid("Scheme role token has the wrong type", %{
         file: path,
         scheme: name,
         group: group,
         role: role,
         path: token_path,
         value: type,
         fix: "Use a token of type #{Enum.join(allowed_types, " or ")}"
       })}
    end
  end

  defp resolved_value(%{resolved: value}) when not is_nil(value), do: value
  defp resolved_value(%{value: value}), do: value

  defp invalid(message, details), do: Error.new(:canon_invalid, message, details)
end
