defmodule Fablebook.Assets do
  @moduledoc false

  import Plug.Conn

  css_path = Path.join(__DIR__, "../../priv/static/fablebook.css")
  @external_resource css_path
  @css File.read!(css_path)

  @hashes %{css: Base.encode16(:crypto.hash(:md5, @css), case: :lower)}

  @spec current_hash(:css) :: String.t()
  def current_hash(kind) when kind in [:css], do: @hashes[kind]

  @spec url(:css, String.t()) :: String.t()
  def url(kind, base) when kind in [:css] and is_binary(base),
    do: base <> "/" <> asset_name(kind) <> "-" <> current_hash(kind)

  @spec init(:css) :: :css
  def init(kind) when kind in [:css], do: kind

  @spec call(Plug.Conn.t(), :css) :: Plug.Conn.t()
  def call(conn, kind) when kind in [:css] do
    {contents, content_type} = contents_and_type(kind)

    if conn.path_params["digest"] == current_hash(kind) do
      conn
      |> put_resp_header("content-type", content_type)
      |> put_resp_header("cache-control", "public, max-age=31536000, immutable")
      |> put_private(:plug_skip_csrf_protection, true)
      |> send_resp(200, contents)
      |> halt()
    else
      conn
      |> send_resp(404, "Not Found")
      |> halt()
    end
  end

  defp contents_and_type(:css), do: {@css, "text/css"}
  defp asset_name(:css), do: "css"
end
