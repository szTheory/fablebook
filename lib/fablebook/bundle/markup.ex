defmodule Fablebook.Bundle.Markup do
  @moduledoc false

  alias Fablebook.Bundle.Entities
  alias Fablebook.Error
  alias Fablebook.HTML.Tokenizer

  @max_bytes 131_072
  @max_depth 64
  @inline_style "sty" <> "le"
  @void_elements ~w(br hr img input)
  @svg_shapes ~w(path circle rect line polyline polygon)
  @url_schemes ~w(http https mailto tel)
  @always_dropped [@inline_style, "srcdoc", "id", "phx-static", "phx-sticky"]
  @generic_tags ~w(
    div main article header footer section aside nav h1 h2 h3 h4 h5 h6 p span a ul ol li dl dt dd
    table thead tbody tfoot tr th td caption figure figcaption img button label input select option
    textarea form fieldset legend details summary time small strong em b i u code pre blockquote br
    hr svg g path circle rect line polyline polygon
  )
  @generic_attributes ~w(
    class role alt title type name value for lang dir colspan rowspan scope disabled checked
    selected readonly required placeholder rows cols open datetime width height viewbox d fill
    stroke stroke-width cx cy r x y x1 y1 x2 y2 points
  )

  @type policy :: %{
          required(:tags) => [String.t()],
          required(:attributes) => [String.t()],
          optional(:attribute_prefixes) => [String.t()],
          optional(:url_attributes) => [String.t()],
          optional(:unlisted_attributes) => :reject | :drop
        }

  @spec generic_policy() :: policy()
  def generic_policy do
    %{
      tags: @generic_tags,
      attributes: @generic_attributes,
      attribute_prefixes: ["aria-", "data-"],
      url_attributes: ["href", "src"],
      unlisted_attributes: :drop
    }
  end

  @spec sanitize(term(), keyword()) :: {:ok, String.t()} | {:error, Error.t()}
  def sanitize(markup, opts \\ [])

  def sanitize(markup, opts) when is_binary(markup) and byte_size(markup) <= @max_bytes do
    policy = Keyword.get(opts, :policy, generic_policy())

    with {:ok, tokens} <- tokenize(normalize_newlines(markup)),
         {:ok, tokens} <- apply_policy(tokens, policy),
         :ok <- balanced(tokens),
         {:ok, tokens} <- transform(tokens, Keyword.get(opts, :transform)) do
      {:ok, tokens |> Tokenizer.serialize() |> String.trim()}
    end
  end

  def sanitize(markup, _opts) do
    reason = if is_binary(markup), do: :too_large, else: :invalid_input
    {:error, Error.new(:render_failed, "Rendered markup is invalid", %{reason: reason})}
  end

  defp normalize_newlines(markup) do
    markup |> String.replace("\r\n", "\n") |> String.replace("\r", "\n")
  end

  defp tokenize(markup) do
    case Tokenizer.tokenize(markup) do
      {:ok, tokens} -> {:ok, tokens}
      {:error, cause} -> unsupported(:tokenize, %{cause: cause})
    end
  end

  defp apply_policy(tokens, policy) do
    tokens
    |> reduce_ok(fn token -> admit(token, policy) end)
    |> case do
      {:ok, kept} -> {:ok, kept}
      {:error, _} = error -> error
    end
  end

  defp reduce_ok(items, fun) do
    items
    |> Enum.reduce_while({:ok, []}, fn item, {:ok, acc} ->
      case fun.(item) do
        {:ok, kept} -> {:cont, {:ok, Enum.reverse(kept, acc)}}
        {:error, _} = error -> {:halt, error}
      end
    end)
    |> case do
      {:ok, acc} -> {:ok, Enum.reverse(acc)}
      error -> error
    end
  end

  defp admit({:comment, _raw}, _policy), do: {:ok, []}

  defp admit({:text, raw}, _policy),
    do: if(blank?(raw), do: {:ok, []}, else: {:ok, [{:text, raw}]})

  defp admit({:close, name}, policy),
    do: if(name in policy.tags, do: {:ok, [{:close, name}]}, else: tag_not_allowed(name))

  defp admit({:open, name, attrs, self_closing?}, policy) do
    with true <- name in policy.tags,
         {:ok, kept} <- admit_attributes(attrs, policy) do
      {:ok, [{:open, name, kept, self_closing?}]}
    else
      false -> tag_not_allowed(name)
      {:error, _} = error -> error
    end
  end

  defp admit_attributes(attrs, policy) do
    attrs
    |> Enum.reject(fn {name, _value} -> always_dropped?(name) end)
    |> reduce_ok(&admit_attribute(&1, policy))
  end

  defp admit_attribute({name, value} = attr, policy) do
    cond do
      name in Map.get(policy, :url_attributes, []) -> {:ok, url_attribute(attr)}
      listed?(name, policy) -> {:ok, [{name, value}]}
      Map.get(policy, :unlisted_attributes, :reject) == :drop -> {:ok, []}
      true -> unsupported(:attribute_not_allowed)
    end
  end

  defp url_attribute({name, value}) when is_binary(value),
    do: if(safe_url?(value), do: [{name, value}], else: [])

  defp url_attribute(_attr), do: []

  defp listed?(name, policy) do
    name in policy.attributes or
      Enum.any?(Map.get(policy, :attribute_prefixes, []), &String.starts_with?(name, &1))
  end

  defp always_dropped?(name) do
    name in @always_dropped or String.starts_with?(name, "data-phx-") or
      String.contains?(name, "csrf") or String.contains?(name, "session") or handler?(name)
  end

  defp handler?("on" <> rest) when rest != "", do: lowercase_letters?(rest)
  defp handler?(_name), do: false

  defp lowercase_letters?(<<c, rest::binary>>) when c in ?a..?z, do: lowercase_letters?(rest)
  defp lowercase_letters?(<<>>), do: true
  defp lowercase_letters?(_rest), do: false

  defp safe_url?(value) do
    cleaned = value |> Entities.decode() |> strip_controls()

    cond do
      Entities.unknown_reference?(value) -> false
      match?(<<c, _::binary>> when c in [?/, ?#, ??, ?.], cleaned) -> true
      true -> scheme_allowed?(cleaned, <<>>)
    end
  end

  defp strip_controls(value),
    do: for(<<c <- value>>, c > 0x20 and c != 0x7F, into: <<>>, do: <<c>>)

  defp scheme_allowed?(<<>>, _scheme), do: true

  defp scheme_allowed?(<<":", _::binary>>, scheme),
    do: String.downcase(scheme, :ascii) in @url_schemes

  defp scheme_allowed?(<<c, _::binary>>, _scheme) when c in [?/, ??, ?#], do: true

  defp scheme_allowed?(<<c, rest::binary>>, scheme),
    do: scheme_allowed?(rest, <<scheme::binary, c>>)

  defp blank?(<<c, rest::binary>>) when c in [?\t, ?\n, ?\r, ?\s], do: blank?(rest)
  defp blank?(<<>>), do: true
  defp blank?(_raw), do: false

  defp balanced(tokens), do: balanced(tokens, [], 0)

  defp balanced([], [], _depth), do: :ok
  defp balanced([], _stack, _depth), do: unsupported(:unbalanced)

  defp balanced([{:open, _name, _attrs, _self_closing?} | _rest], ["textarea" | _stack], _depth),
    do: unsupported(:textarea_markup)

  defp balanced([{:open, name, _attrs, self_closing?} | rest], stack, depth) do
    cond do
      name in @void_elements or (self_closing? and name in @svg_shapes) ->
        balanced(rest, stack, depth)

      self_closing? ->
        unsupported(:unbalanced)

      depth >= @max_depth ->
        unsupported(:too_deep)

      true ->
        balanced(rest, [name | stack], depth + 1)
    end
  end

  defp balanced([{:close, name} | rest], [name | stack], depth),
    do: balanced(rest, stack, depth - 1)

  defp balanced([{:close, _name} | _rest], _stack, _depth), do: unsupported(:unbalanced)
  defp balanced([_token | rest], stack, depth), do: balanced(rest, stack, depth)

  defp transform(tokens, nil), do: {:ok, tokens}
  defp transform(tokens, fun), do: reduce_ok(tokens, &transform_token(&1, fun))

  defp transform_token({:text, raw}, fun) do
    with {:ok, text} <- fun.(raw, %{kind: :text, key: :text_node}), do: {:ok, [{:text, text}]}
  end

  defp transform_token({:open, name, attrs, self_closing?}, fun) do
    field = field_name(attrs)

    with {:ok, attrs} <- reduce_ok(attrs, &transform_attribute(&1, field, fun)) do
      {:ok, [{:open, name, attrs, self_closing?}]}
    end
  end

  defp transform_token(token, _fun), do: {:ok, [token]}

  defp transform_attribute({name, nil}, _field, _fun), do: {:ok, [{name, nil}]}

  defp transform_attribute({name, value}, field, fun) do
    with {:ok, value} <- fun.(value, %{kind: :attr, key: name, field: field}),
         do: {:ok, [{name, value}]}
  end

  defp field_name(attrs) do
    with {"name", name} <- List.keyfind(attrs, "name", 0), do: name
  end

  defp tag_not_allowed(name), do: unsupported(:tag_not_allowed, %{tag: name})

  defp unsupported(reason, extra \\ %{}) do
    {:error,
     Error.new(
       :render_failed,
       "Rendered markup contains unsupported content",
       Map.put(extra, :reason, reason)
     )}
  end
end
