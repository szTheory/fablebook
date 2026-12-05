defmodule Fablebook.Bundle.Markup do
  @moduledoc false

  alias Fablebook.Error
  alias Fablebook.HTML.Tokenizer

  @max_bytes 131_072
  @whitespace [?\t, ?\n, ?\r, ?\s]

  @spec sanitize(term(), keyword()) :: {:ok, String.t()} | {:error, Error.t()}
  def sanitize(markup, opts \\ [])

  def sanitize(markup, opts) when is_binary(markup) and byte_size(markup) <= @max_bytes do
    policy = Keyword.fetch!(opts, :policy)

    with {:ok, tokens} <- tokenize(normalize_newlines(markup)),
         {:ok, tokens} <- apply_policy(tokens, policy),
         :ok <- balanced(tokens) do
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
    |> Enum.reduce_while({:ok, []}, fn token, {:ok, acc} ->
      case admit(token, policy) do
        {:ok, kept} -> {:cont, {:ok, kept ++ acc}}
        {:error, _} = error -> {:halt, error}
      end
    end)
    |> case do
      {:ok, acc} -> {:ok, Enum.reverse(acc)}
      error -> error
    end
  end

  defp admit({:comment, _raw}, _policy), do: {:ok, []}

  defp admit({:text, raw}, _policy) do
    if blank?(raw), do: {:ok, []}, else: {:ok, [{:text, raw}]}
  end

  defp admit({:close, name}, policy) do
    if name in policy.tags, do: {:ok, [{:close, name}]}, else: unsupported(:tag_not_allowed)
  end

  defp admit({:open, name, attrs, self_closing?}, policy) do
    with true <- name in policy.tags,
         {:ok, kept} <- admit_attributes(attrs, policy) do
      {:ok, [{:open, name, kept, self_closing?}]}
    else
      false -> unsupported(:tag_not_allowed)
      {:error, _} = error -> error
    end
  end

  defp admit_attributes(attrs, policy) do
    attrs
    |> Enum.reject(fn {name, _value} -> runtime_attribute?(name) end)
    |> Enum.reduce_while({:ok, []}, fn {name, _value} = attr, {:ok, acc} ->
      if name in policy.attributes,
        do: {:cont, {:ok, [attr | acc]}},
        else: {:halt, unsupported(:attribute_not_allowed)}
    end)
    |> case do
      {:ok, kept} -> {:ok, Enum.reverse(kept)}
      error -> error
    end
  end

  defp runtime_attribute?("id"), do: true
  defp runtime_attribute?("data-phx-" <> _), do: true

  defp runtime_attribute?(name),
    do: String.contains?(name, "csrf") or String.contains?(name, "session")

  defp blank?(raw), do: raw |> :binary.bin_to_list() |> Enum.all?(&(&1 in @whitespace))

  defp balanced(tokens) do
    tokens
    |> Enum.reduce_while([], fn
      {:open, name, _attrs, false}, stack -> {:cont, [name | stack]}
      {:close, name}, [name | stack] -> {:cont, stack}
      {:close, _name}, _stack -> {:halt, :error}
      _token, stack -> {:cont, stack}
    end)
    |> case do
      [] -> :ok
      _ -> unsupported(:unbalanced)
    end
  end

  defp unsupported(reason, extra \\ %{}) do
    {:error,
     Error.new(
       :render_failed,
       "Rendered markup contains unsupported content",
       Map.put(extra, :reason, reason)
     )}
  end
end
