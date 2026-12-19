defmodule VanillaWeb.Plugs.BrowserCsp do
  @moduledoc false

  @behaviour Plug

  import Plug.Conn

  @impl Plug
  def init(opts), do: opts

  @impl Plug
  def call(conn, _opts) do
    if System.get_env("FABLEBOOK_E2E") == "1" do
      nonce = Base.url_encode64(:crypto.strong_rand_bytes(18), padding: false)

      conn
      |> assign(:csp_nonce, nonce)
      |> put_resp_header("content-security-policy", policy(nonce))
    else
      conn
    end
  end

  defp policy(nonce) do
    "default-src 'none'; base-uri 'self'; form-action 'self'; " <>
      "script-src 'self' 'nonce-#{nonce}'; style-src 'self' 'nonce-#{nonce}'; " <>
      "img-src 'self' data:; font-src 'self' data:; " <>
      "connect-src 'self' ws://localhost:* ws://127.0.0.1:*; " <>
      "frame-src 'self'; frame-ancestors 'self'; object-src 'none'"
  end
end
