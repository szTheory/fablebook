defmodule VanillaWeb.PageController do
  use VanillaWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
