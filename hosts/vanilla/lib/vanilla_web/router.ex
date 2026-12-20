defmodule VanillaWeb.Router do
  use VanillaWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {VanillaWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  pipeline :browser_csp do
    plug VanillaWeb.Plugs.BrowserCsp
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/", VanillaWeb do
    pipe_through :browser

    get "/", PageController, :home
  end

  # Other scopes may use custom stacks.
  # scope "/api", VanillaWeb do
  #   pipe_through :api
  # end

  # Enable LiveDashboard in development
  if Application.compile_env(:vanilla, :dev_routes) do
    # If you want to use the LiveDashboard in production, you should put
    # it behind authentication and allow only admins to access it.
    # If your application does not have an admins-only section yet,
    # you can use Plug.BasicAuth to set up some basic authentication
    # as long as you are also using SSL (which you should anyway).
    import Phoenix.LiveDashboard.Router
    import Fablebook.Router

    scope "/dev" do
      pipe_through :browser

      fablebook "/fablebook", VanillaWeb.Storybook, canvas_pipeline: :browser_csp
      live_dashboard "/dashboard", metrics: VanillaWeb.Telemetry
    end
  end
end
