defmodule Fablebook.Assets do
  @moduledoc false

  import Plug.Conn

  css_path = Path.join(__DIR__, "../../priv/static/fablebook.css")
  @external_resource css_path
  @css File.read!(css_path)

  js_path = Path.join(__DIR__, "../../priv/static/fablebook.js")
  @external_resource js_path
  @js File.read!(js_path)

  @hashes %{
    css: Base.encode16(:crypto.hash(:md5, @css), case: :lower),
    js: Base.encode16(:crypto.hash(:md5, @js), case: :lower)
  }

  @spec current_hash(:css | :js) :: String.t()
  def current_hash(kind) when kind in [:css, :js], do: @hashes[kind]

  @spec url(:css | :js, String.t()) :: String.t()
  def url(kind, base) when kind in [:css, :js] and is_binary(base),
    do: base <> "/" <> asset_name(kind) <> "-" <> current_hash(kind)

  @spec init(:css | :js) :: :css | :js
  def init(kind) when kind in [:css, :js], do: kind

  @spec call(Plug.Conn.t(), :css | :js) :: Plug.Conn.t()
  def call(conn, kind) when kind in [:css, :js] do
    {contents, content_type} = contents_and_type(kind)
    conn = skip_csrf_for_public_asset(conn, kind)

    if conn.path_params["digest"] == current_hash(kind) do
      conn
      |> put_resp_header("content-type", content_type)
      |> put_resp_header("cache-control", "public, max-age=31536000, immutable")
      |> send_resp(200, contents)
      |> halt()
    else
      conn
      |> send_resp(404, "Not Found")
      |> halt()
    end
  end

  # The shipped JS is a public, immutable bundle with no user data, but its route
  # inherits the host's browser pipeline where Plug.CSRFProtection rejects a
  # `text/javascript` GET as cross-origin script embedding. Mark the response so
  # the browser's own <script src> can load it.
  defp skip_csrf_for_public_asset(conn, :js),
    do: put_private(conn, :plug_skip_csrf_protection, true)

  defp skip_csrf_for_public_asset(conn, :css), do: conn

  defp contents_and_type(:css), do: {@css, "text/css"}
  defp contents_and_type(:js), do: {@js, "text/javascript"}
  defp asset_name(:css), do: "css"
  defp asset_name(:js), do: "js"
end
