defmodule VanillaWeb.CanvasCspTest do
  @moduledoc """
  FIDEL-03 (CSP shape): the canvas carries the nonce policy only when the
  `FABLEBOOK_E2E` gate is on, the inline theme script carries the same nonce,
  and the UI catalog page keeps Phoenix's stock header.
  """
  use VanillaWeb.ConnCase

  import Phoenix.LiveViewTest

  @book_path "/dev/fablebook"

  setup do
    previous = System.get_env("FABLEBOOK_E2E")

    on_exit(fn ->
      if previous,
        do: System.put_env("FABLEBOOK_E2E", previous),
        else: System.delete_env("FABLEBOOK_E2E")
    end)

    :ok
  end

  defp workbench_iframe_src(conn) do
    {:ok, _view, html} = live(conn, @book_path)

    html
    |> LazyHTML.from_fragment()
    |> LazyHTML.query("iframe#book-canvas")
    |> LazyHTML.attribute("src")
    |> List.first()
  end

  defp inline_script_nonce(html) do
    html
    |> LazyHTML.from_fragment()
    |> LazyHTML.query("script[nonce]")
    |> LazyHTML.attribute("nonce")
    |> List.first()
  end

  defp header_nonce(csp) do
    case Regex.run(~r/'nonce-([^']+)'/, csp) do
      [_, nonce] -> nonce
      _ -> nil
    end
  end

  test "gate off: the canvas keeps the stock header and renders no inline nonce", %{conn: conn} do
    System.delete_env("FABLEBOOK_E2E")
    conn = get(build_conn(), workbench_iframe_src(conn))

    assert html_response(conn, 200) =~ ~s(<meta name="csrf-token")
    assert [csp] = get_resp_header(conn, "content-security-policy")
    assert csp =~ "base-uri 'self';"
    assert csp =~ "frame-ancestors 'self';"
    refute csp =~ "nonce-"
    assert inline_script_nonce(html_response(conn, 200)) == nil
  end

  test "gate on: the canvas carries the nonce policy and the inline script matches", %{
    conn: conn
  } do
    src = workbench_iframe_src(conn)
    System.put_env("FABLEBOOK_E2E", "1")

    conn = get(build_conn(), src)

    assert [csp] = get_resp_header(conn, "content-security-policy")
    assert csp =~ "base-uri 'self'"
    assert csp =~ "form-action 'self'"
    assert csp =~ "frame-ancestors 'self'"
    refute csp =~ "'unsafe-inline'"

    nonce = header_nonce(csp)
    assert is_binary(nonce) and nonce != ""
    assert inline_script_nonce(html_response(conn, 200)) == nonce
  end

  test "gate on: the UI catalog page keeps the stock header", %{conn: _conn} do
    System.put_env("FABLEBOOK_E2E", "1")

    conn = get(build_conn(), @book_path)

    assert [csp] = get_resp_header(conn, "content-security-policy")
    refute csp =~ "nonce-"
  end
end
