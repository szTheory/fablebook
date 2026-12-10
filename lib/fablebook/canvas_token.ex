defmodule Fablebook.CanvasToken do
  @moduledoc false

  alias Fablebook.Error

  @salt "fablebook canvas topic"
  @max_age 300
  @query_key "fbt"
  @topic_prefix "fablebook:canvas:"
  @bucket_seconds 60
  @id_pattern ~r/\A[A-Za-z0-9_-]{22}\z/

  @spec salt() :: String.t()
  def salt, do: @salt

  @spec max_age() :: pos_integer()
  def max_age, do: @max_age

  @spec query_key() :: String.t()
  def query_key, do: @query_key

  @spec topic_prefix() :: String.t()
  def topic_prefix, do: @topic_prefix

  @spec new_id() :: String.t()
  def new_id, do: 16 |> :crypto.strong_rand_bytes() |> Base.url_encode64(padding: false)

  @spec bucket(integer()) :: integer()
  def bucket(seconds), do: seconds - Integer.mod(seconds, @bucket_seconds)

  @spec mint(term(), String.t(), keyword()) :: String.t() | :error
  def mint(nil, _id, _opts), do: :error

  def mint(context, id, opts) when is_binary(id) do
    now = Keyword.get_lazy(opts, :now, fn -> System.system_time(:second) end)
    Phoenix.Token.sign(context, @salt, id, signed_at: bucket(now))
  end

  @spec verify(term(), term()) :: {:ok, String.t()} | {:error, Error.t()}
  def verify(context, token)
      when is_binary(token) and (is_binary(context) or is_atom(context)) and
             not is_nil(context) do
    with {:ok, id} when is_binary(id) <-
           Phoenix.Token.verify(context, @salt, token, max_age: @max_age),
         true <- Regex.match?(@id_pattern, id) do
      {:ok, topic(id)}
    else
      _ -> invalid()
    end
  rescue
    _ -> invalid()
  end

  def verify(_context, _token), do: invalid()

  @spec topic(String.t()) :: String.t()
  def topic(id) when is_binary(id), do: @topic_prefix <> id

  @spec strip(String.t()) :: {String.t() | nil, String.t()}
  def strip(uri) when is_binary(uri) do
    parsed = URI.parse(uri)

    case parsed.query do
      nil ->
        {nil, uri}

      query ->
        {tokens, rest} =
          query |> String.split("&") |> Enum.split_with(&token_pair?/1)

        {token_value(tokens), URI.to_string(%{parsed | query: rejoin(rest)})}
    end
  end

  defp token_pair?(pair), do: pair == @query_key or String.starts_with?(pair, @query_key <> "=")

  defp token_value([]), do: nil
  defp token_value([pair]), do: pair |> String.split("=", parts: 2) |> Enum.at(1, "") |> decode()
  defp token_value(_many), do: ""

  defp decode(value) do
    URI.decode_www_form(value)
  rescue
    ArgumentError -> value
  end

  defp rejoin(pairs) do
    case Enum.reject(pairs, &(&1 == "")) do
      [] -> nil
      kept -> Enum.join(kept, "&")
    end
  end

  defp invalid,
    do: {:error, Error.new(:invalid_canvas_token, "This Canvas link is invalid or has expired.")}
end
