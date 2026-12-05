defmodule Fablebook.Bundle.Redact do
  @moduledoc false

  alias Fablebook.Bundle.{Bounded, Entities}
  alias Fablebook.Error

  @markers %{
    path: "[redacted:path]",
    env: "[redacted:env]",
    "url-credentials": "[redacted:url-credentials]",
    secret: "[redacted:secret]",
    token: "[redacted:token]",
    custom: "[redacted:custom]"
  }

  @kinds [:text, :attr, :citation, :contract, :detail]
  @url_attributes ["href", "src"]
  @secret_env_names ~w(KEY SECRET TOKEN PASSWORD PASSWD CREDENTIAL AUTH COOKIE SESSION PRIVATE)
  @identity_env_names ~w(USER LOGNAME HOSTNAME)
  # Identity values match whole words only, and common account names are skipped,
  # so `USER=root` on a CI runner never rewrites ordinary words such as "root".
  @common_identities ~w(root admin user users test demo guest ubuntu runner docker build node localhost)
  @token_fields ~w(csrf token)
  @secret_fields ~w(secret password passwd)
  @max_passes 4
  @hook_timeout 10_000
  @withheld "Error details were withheld because redaction failed"
  @unsupported "Rendered markup contains unsupported content"
  @failed "Bundle generation failed"

  @os_roots ~w(
    usr etc var tmp home Users private opt root mnt Volumes proc sys bin sbin lib srv nix snap
    Library Applications
  )
  @skip ~S"(?!\[redacted:[a-z-]{1,16}\](?:[\s\x22\x27,;&<>]|\z))"
  @sensitive_params ~w(
    token access_token id_token refresh_token api_key apikey key secret client_secret password
    passwd pwd sig signature auth authorization session sessionid
  )
  @secret_keys ~w{
    password passwd cookie private[_-]?key api[_-]?key access[_-]?key [_-]token
    secret(?:[_-]?(?:access[_-]?)?key(?:[_-]?base)?)?
  }
  @key_prefix ~S"(?<![A-Za-z0-9])[A-Za-z0-9_-]{0,32}"
  @assignment ~S"[\x22\x27]?\s*[:=]\s*[\x22\x27]?"
  @value ~S"[^\s\x22\x27,;<>&]+"

  @rule_defs [
    {:path, :all, "i", ~S"file://[^\s\x22\x27<>)\]]*"},
    {:path, :all, "", ~S"(?<![A-Za-z0-9])[A-Za-z]:\\[^\s\x22\x27<>]*"},
    {:path, :all, "", ~S"(?<![A-Za-z0-9])[A-Za-z]:/(?!/)[^\s\x22\x27<>]*"},
    {:path, :all, "", ~S"\\\\[^\s\\\x22\x27<>/]+\\[^\s\x22\x27<>]*"},
    {:path, :os_root, "",
     ~S"(?<![A-Za-z0-9/.])(?<!href=\x22)(?<!href=\x27)(?<!src=\x22)(?<!src=\x27)/(?:" <>
       Enum.join(@os_roots, "|") <> ~S")/[^\s\x22\x27<>/]+[^\s\x22\x27<>]*"},
    {:"url-credentials", :all, "", ~S"(?<=://)[^\s/@:\x22\x27<>]+:[^\s/@\x22\x27<>]+(?=@)"},
    {:"url-credentials", :keep, "i",
     "((?<=[?&;])(?:" <>
       Enum.join(@sensitive_params, "|") <>
       ")=)" <> @skip <> ~S"[^\s&#\x22\x27<>]+"},
    {:token, :all, "", ~S"(?<![A-Za-z0-9_-])(?:AKIA|ASIA|ABIA|ACCA)[A-Z0-9]{16}(?![A-Za-z0-9])"},
    {:token, :all, "", ~S"(?<![A-Za-z0-9_-])gh[pousr]_[A-Za-z0-9]{36,255}"},
    {:token, :all, "", ~S"(?<![A-Za-z0-9_-])github_pat_[A-Za-z0-9_]{22,255}"},
    {:token, :all, "",
     ~S"(?<![A-Za-z0-9_-])eyJ[A-Za-z0-9_-]{8,2048}\.eyJ[A-Za-z0-9_-]{8,2048}\.[A-Za-z0-9_-]{0,2048}"},
    {:token, :all, "", ~S"(?<![A-Za-z0-9_-])xox[abprs]-[A-Za-z0-9-]{10,200}"},
    {:token, :all, "", ~S"(?<![A-Za-z0-9_-])[sr]k_(?:live|test)_[A-Za-z0-9]{16,200}"},
    {:token, :all, "", ~S"(?<![A-Za-z0-9_-])AIza[0-9A-Za-z_-]{35}"},
    {:token, :all, "", ~S"(?<![A-Za-z0-9_-])npm_[A-Za-z0-9]{36}"},
    {:token, :keep, "i",
     ~S"((?<![A-Za-z0-9_])Bearer\s+)(?=[A-Za-z._~+/=-]{0,512}[0-9])" <>
       @skip <> ~S"[A-Za-z0-9._~+/=-]{8,512}"},
    {:token, :keep, "i",
     ~S"((?:_csrf_token|phx-session|phx-static|phx-sticky)\s*[=:]\s*[\x22\x27]?)" <>
       @skip <> ~S"[^\s\x22\x27<>&,;]+"},
    {:secret, :keep, "i",
     "(" <>
       @key_prefix <>
       "authorization" <>
       @assignment <> ~S"(?:(?:basic|bearer|digest|negotiate|token)\s+)?+)" <> @skip <> @value},
    {:secret, :keep, "i",
     "(" <>
       @key_prefix <>
       "(?:" <>
       Enum.join(@secret_keys, "|") <>
       ")" <>
       @assignment <>
       ")" <>
       @skip <> @value},
    {:secret, :keep, "i",
     ~S"((?<![A-Za-z0-9_-])token" <>
       @assignment <> ~S")(?=[A-Za-z._~+/=-]{0,512}[0-9])" <> @skip <> @value},
    {:secret, :all, "",
     ~S"-----BEGIN [A-Z ]{1,40}-----(?:(?s:.{0,8192}?)-----END [A-Z ]{1,40}-----|[^<>\x22\x27]*)"},
    {:secret, :ipv4, "",
     ~S"(?<![0-9A-Za-z.])(?:[0-9]{1,3}\.){3}[0-9]{1,3}(?![0-9A-Za-z]|\.[0-9])"}
  ]
  @rule_order [:path, :env, :"url-credentials", :token, :secret]
  @ipv4_allowed ["127.0.0.1", "0.0.0.0"]

  @type ctx :: %{
          rules: [map()],
          url_rules: [map()],
          hook: nil | {module(), atom()},
          timeout: pos_integer()
        }

  @spec custom_marker() :: String.t()
  def custom_marker, do: Map.fetch!(@markers, :custom)

  @spec new(keyword()) :: ctx()
  def new(opts \\ []) do
    env = Keyword.get(opts, :env, %{})
    literals = literals(Keyword.get(opts, :cwd), Keyword.get(opts, :build_path))
    rules = Enum.map(@rule_order, &build_rule(&1, env, literals))

    %{
      rules: rules,
      url_rules: Enum.map(rules, &without_os_roots/1),
      hook: hook!(Keyword.get(opts, :hook)),
      timeout: Keyword.get(opts, :timeout, @hook_timeout)
    }
  end

  @spec string(ctx(), binary()) :: binary()
  def string(ctx, value) when is_binary(value), do: settle(ctx.rules, value, @max_passes)

  @spec detect(ctx(), binary()) :: [atom()]
  def detect(ctx, value) when is_binary(value) do
    {_value, hits} =
      Enum.reduce(ctx.rules, {value, []}, fn rule, {acc, hits} ->
        case apply_rule(rule, acc) do
          ^acc -> {acc, hits}
          changed -> {changed, [rule.id | hits]}
        end
      end)

    Enum.reverse(hits)
  end

  @spec leaf(ctx(), binary(), %{kind: atom(), key: term()}) ::
          {:ok, binary()} | {:error, Error.t()}
  def leaf(ctx, value, %{kind: kind, key: key}) when is_binary(value) and kind in @kinds do
    rules = rules(ctx, kind, key)
    redacted = settle(rules, value, @max_passes)

    case ctx.hook do
      nil -> {:ok, redacted}
      {module, function} -> run_hook(rules, module, function, redacted, %{kind: kind, key: key})
    end
  end

  @spec data(ctx(), term(), atom(), [term()]) :: {:ok, term()} | {:error, Error.t()}
  def data(ctx, term, kind, path) when kind in @kinds and is_list(path) do
    walk(ctx, term, Enum.reverse(path), &leaf(ctx, &1, %{kind: kind, key: &2}))
  end

  @spec transform(ctx()) :: (binary(), map() -> {:ok, binary()} | {:error, Error.t()})
  def transform(ctx) do
    fn value, meta ->
      if Entities.unknown_reference?(value),
        do: {:error, Error.new(:render_failed, @unsupported, %{reason: :unknown_entity})},
        else: markup_leaf(ctx, value, meta)
    end
  end

  @spec verify(ctx(), [binary()]) :: :ok | {:error, atom()}
  def verify(ctx, strings) do
    Enum.find_value(strings, :ok, fn string ->
      case first_hit(ctx, string) do
        nil -> nil
        rule -> {:error, rule}
      end
    end)
  end

  @spec verify_artifact(ctx(), String.t(), binary()) :: :ok | {:error, atom()}
  def verify_artifact(ctx, name, bytes) when is_binary(name) and is_binary(bytes) do
    if String.ends_with?(name, ".json") do
      verify_json(ctx, bytes)
    else
      verify(ctx, [bytes])
    end
  end

  @spec error(ctx(), Error.t()) :: Error.t()
  def error(ctx, %Error{} = error) do
    if error == hook_error(), do: error, else: bounded_error(ctx, error)
  end

  @spec guarded(ctx(), (-> result), pos_integer()) :: result | {:error, Error.t()}
        when result: term()
  def guarded(%{hook: nil}, fun, _timeout), do: fun.()

  def guarded(_ctx, fun, timeout) do
    case Bounded.run(fun, timeout) do
      {:ok, result} -> result
      {:error, :timeout} -> {:error, hook_error()}
      {:error, {:exit, _reason}} -> {:error, Error.new(:render_failed, @failed)}
    end
  end

  defp markup_leaf(ctx, value, %{kind: kind} = meta) do
    decoded = Entities.decode(value)

    with {:ok, redacted} <- leaf(ctx, field_value(decoded, meta), meta) do
      {:ok, if(redacted == decoded, do: value, else: Entities.escape(redacted, kind))}
    end
  end

  defp bounded_error(ctx, error) do
    case guarded(ctx, fn -> redact_error(ctx, error) end, ctx.timeout) do
      {:error, %Error{} = failure} -> failure
      %Error{} = redacted -> redacted
    end
  end

  defp redact_error(ctx, %Error{message: message, details: details} = error) do
    redact = fn value, key -> leaf(ctx, value, %{kind: :detail, key: key}) end

    with {:ok, message} <- redact.(message, :message),
         {:ok, details} <- walk(ctx, details, [], redact) do
      %{error | message: message, details: details}
    else
      {:error, _error} -> withheld(error)
    end
  end

  defp withheld(error), do: %{error | message: @withheld, details: %{stage: :redact}}

  defp rules(ctx, :attr, key) when key in @url_attributes, do: ctx.url_rules
  defp rules(ctx, _kind, _key), do: ctx.rules

  defp without_os_roots(rule),
    do: %{rule | steps: Enum.reject(rule.steps, &match?({:regex, :os_root, _, _}, &1))}

  defp field_value(value, %{kind: :attr, key: "value", field: field}) when is_binary(field) do
    name = field |> Entities.decode() |> String.downcase()

    cond do
      Enum.any?(@token_fields, &String.contains?(name, &1)) -> Map.fetch!(@markers, :token)
      Enum.any?(@secret_fields, &String.contains?(name, &1)) -> Map.fetch!(@markers, :secret)
      true -> value
    end
  end

  defp field_value(value, _meta), do: value

  defp settle(_rules, value, 0), do: value

  defp settle(rules, value, passes) do
    case Enum.reduce(rules, value, &apply_rule/2) do
      ^value -> value
      changed -> settle(rules, changed, passes - 1)
    end
  end

  defp apply_rule(%{steps: steps}, value), do: Enum.reduce(steps, value, &step/2)

  defp step({:literal, patterns, marker}, value),
    do: :binary.replace(value, patterns, marker, [:global])

  defp step({:regex, kind, regex, marker}, value) when kind in [:all, :os_root],
    do: Regex.replace(regex, value, marker)

  defp step({:regex, :keep, regex, marker}, value),
    do: Regex.replace(regex, value, "\\1" <> marker)

  defp step({:regex, :ipv4, regex, marker}, value) do
    Regex.replace(regex, value, fn address ->
      if allowed_address?(address), do: address, else: marker
    end)
  end

  defp allowed_address?(address) do
    address in @ipv4_allowed or
      address |> String.split(".") |> Enum.any?(&(String.to_integer(&1) > 255))
  end

  defp build_rule(id, env, literals) do
    marker = Map.fetch!(@markers, id)

    regex_steps =
      for {^id, kind, flags, source} <- @rule_defs,
          do: {:regex, kind, Regex.compile!(source, flags), marker}

    %{id: id, steps: literal_steps(id, env, literals, marker) ++ regex_steps}
  end

  defp literal_steps(:path, _env, [], _marker), do: []
  defp literal_steps(:path, _env, literals, marker), do: [{:literal, literals, marker}]

  defp literal_steps(:env, env, _literals, marker) do
    {identities, secrets} = env |> env_values() |> Enum.split_with(&(elem(&1, 0) == :identity))

    literal_step(Enum.map(secrets, &elem(&1, 1)), marker) ++
      identity_step(Enum.map(identities, &elem(&1, 1)), marker)
  end

  defp literal_steps(_id, _env, _literals, _marker), do: []

  defp literals(cwd, build_path) do
    [cwd, build_path]
    |> Enum.filter(&(is_binary(&1) and byte_size(&1) > 1 and Path.type(&1) == :absolute))
    |> Enum.uniq()
  end

  defp literal_step([], _marker), do: []
  defp literal_step(values, marker), do: [{:literal, values, marker}]

  defp identity_step([], _marker), do: []

  defp identity_step(values, marker) do
    words = Enum.map_join(values, "|", &Regex.escape/1)
    [{:regex, :all, Regex.compile!("(?<![A-Za-z0-9])(?:" <> words <> ")(?![A-Za-z0-9])"), marker}]
  end

  defp env_values(env) do
    marker_text = @markers |> Map.values() |> Enum.join()

    env
    |> Enum.flat_map(fn {name, value} -> env_class(name, value) end)
    |> Enum.reject(fn {_class, value} -> String.contains?(marker_text, value) end)
    |> Enum.uniq()
    |> Enum.sort_by(fn {_class, value} -> byte_size(value) end, :desc)
  end

  defp env_class(name, value) when is_binary(name) and is_binary(value) do
    upcase = String.upcase(name)

    cond do
      upcase in @identity_env_names -> identity(value)
      Enum.any?(@secret_env_names, &String.contains?(upcase, &1)) -> secret(value)
      true -> []
    end
  end

  defp env_class(_name, _value), do: []

  defp identity(value) do
    if byte_size(value) >= 4 and String.downcase(value) not in @common_identities,
      do: [{:identity, value}],
      else: []
  end

  defp secret(value), do: if(byte_size(value) >= 8, do: [{:secret, value}], else: [])

  defp hook!(nil), do: nil
  defp hook!({module, function} = hook) when is_atom(module) and is_atom(function), do: hook
  defp hook!(other), do: raise(ArgumentError, "invalid redact hook: #{inspect(other)}")

  defp run_hook(rules, module, function, value, meta) do
    with {:module, ^module} <- Code.ensure_loaded(module),
         true <- function_exported?(module, function, 2),
         {:ok, replacement} <- unwrap(apply(module, function, [value, meta])) do
      {:ok, settle(rules, replacement, @max_passes)}
    else
      _ -> {:error, hook_error()}
    end
  rescue
    _exception -> {:error, hook_error()}
  catch
    _kind, _reason -> {:error, hook_error()}
  end

  defp unwrap(value) when is_binary(value), do: {:ok, value}
  defp unwrap({:ok, value}) when is_binary(value), do: {:ok, value}
  defp unwrap(_other), do: :error

  defp hook_error,
    do: Error.new(:invalid_scenario, "The redact hook failed", %{stage: :redact_hook})

  defp first_hit(ctx, string) do
    case detect(ctx, string) do
      [rule | _] -> rule
      [] -> decoded_hit(ctx, string)
    end
  end

  defp decoded_hit(ctx, string) do
    if Entities.unknown_reference?(string),
      do: :entity,
      else: ctx |> detect(Entities.decode(string)) |> List.first()
  end

  defp verify_json(ctx, bytes) do
    bytes |> :json.decode() |> json_strings([]) |> then(&verify(ctx, &1))
  rescue
    _exception -> {:error, :invalid_json}
  end

  defp json_strings(value, acc) when is_binary(value), do: [value | acc]
  defp json_strings(list, acc) when is_list(list), do: Enum.reduce(list, acc, &json_strings/2)

  defp json_strings(map, acc) when is_map(map) do
    Enum.reduce(map, acc, fn {key, value}, acc -> json_strings(value, json_strings(key, acc)) end)
  end

  defp json_strings(_other, acc), do: acc

  defp walk(_ctx, term, path, leaf) when is_binary(term), do: leaf.(term, Enum.reverse(path))

  defp walk(ctx, list, path, leaf) when is_list(list) do
    list
    |> Enum.reduce_while({:ok, []}, fn item, {:ok, acc} ->
      case walk(ctx, item, path, leaf) do
        {:ok, item} -> {:cont, {:ok, [item | acc]}}
        error -> {:halt, error}
      end
    end)
    |> then(fn
      {:ok, items} -> {:ok, Enum.reverse(items)}
      error -> error
    end)
  end

  defp walk(ctx, map, path, leaf) when is_map(map) and not is_struct(map) do
    Enum.reduce_while(map, {:ok, %{}}, fn {key, value}, {:ok, acc} ->
      redacted_key = redact_key(ctx, key)

      with false <- Map.has_key?(acc, redacted_key),
           {:ok, value} <- walk(ctx, value, [redacted_key | path], leaf) do
        {:cont, {:ok, Map.put(acc, redacted_key, value)}}
      else
        true ->
          {:halt,
           {:error, Error.new(:invalid_scenario, "Redacted keys collide", %{stage: :redact})}}

        error ->
          {:halt, error}
      end
    end)
  end

  defp walk(_ctx, other, _path, _leaf), do: {:ok, other}

  defp redact_key(ctx, key) when is_binary(key), do: string(ctx, key)
  defp redact_key(_ctx, key), do: key
end
