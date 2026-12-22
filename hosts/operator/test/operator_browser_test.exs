defmodule OperatorHost.OperatorBrowserTest do
  @moduledoc """
  Phase 29: the operator-host browser leg. A fresh full page load of the UI
  catalog proves the Foundations view renders and the browser reports no
  console or page errors.
  """
  use PhoenixTest.Playwright.Case, async: false

  import PhoenixTest

  @moduletag browser: :chromium

  @foundations "/admin/dev/fablebook/book/operator?view=foundations"

  setup do
    Agent.update(OperatorHost.E2e.Errors, fn _ -> [] end)
    :ok
  end

  test "the Foundations view renders on a fresh full page load", %{conn: conn} do
    conn = visit(conn, @foundations)
    assert_has(conn, "h1", text: "Foundations")
    assert js(conn, "() => true")
    assert Agent.get(OperatorHost.E2e.Errors, & &1) == []
  end

  defp js(conn, expression, opts \\ []) do
    {:ok, value} =
      PlaywrightEx.Frame.evaluate(
        conn.frame_id,
        Keyword.merge([expression: expression, is_function: true, timeout: 10_000], opts)
      )

    value
  end
end
