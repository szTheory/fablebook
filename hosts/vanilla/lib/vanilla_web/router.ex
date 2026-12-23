defmodule VanillaWeb.Book.Session do
  @moduledoc false

  @doc false
  def session(conn) do
    %{
      "book" => VanillaWeb.Storybook,
      "asset_base" => "/dev/fablebook/assets",
      "csp_nonce_assign_key" => :csp_nonce,
      "csp_nonce" => conn.assigns[:csp_nonce]
    }
  end
end

if Mix.env() == :test do
  defmodule VanillaWeb.LongNamesRouter do
    @moduledoc false

    use VanillaWeb, :router

    import Fablebook.Router

    pipeline :browser do
      plug :accepts, ["html"]
      plug :fetch_session
      plug :fetch_live_flash
      plug :put_root_layout, html: {VanillaWeb.Layouts, :root}
      plug :protect_from_forgery
      plug :put_secure_browser_headers
    end

    scope "/dev" do
      pipe_through :browser

      fablebook "/fablebook-long", VanillaWeb.LongNamesBook

      live_session :long_names_book, session: {VanillaWeb.Book.LongNamesSession, :session, []} do
        live "/fablebook-long/book", Fablebook.BookLive, :unavailable
        live "/fablebook-long/book/:book_id", Fablebook.BookLive, :book
        live "/fablebook-long/book/:book_id/journey/:story_id", Fablebook.BookLive, :journey

        live "/fablebook-long/book/:book_id/journeys/:journey_id",
             Fablebook.BookLive,
             :journey_detail

        live "/fablebook-long/book/:book_id/screen/:component_id", Fablebook.BookLive, :screen
        live "/fablebook-long/book/*rest", Fablebook.BookLive, :unavailable
      end
    end
  end
end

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

      live_session :vanilla_workbench, session: {VanillaWeb.Book.Session, :session, []} do
        live "/fablebook/book", Fablebook.BookLive, :unavailable
        live "/fablebook/book/:book_id", Fablebook.BookLive, :book
        live "/fablebook/book/:book_id/journey/:story_id", Fablebook.BookLive, :journey

        live "/fablebook/book/:book_id/journeys/:journey_id",
             Fablebook.BookLive,
             :journey_detail

        live "/fablebook/book/:book_id/screen/:component_id", Fablebook.BookLive, :screen
        live "/fablebook/book/*rest", Fablebook.BookLive, :unavailable
      end

      live_dashboard "/dashboard", metrics: VanillaWeb.Telemetry
    end

    if Mix.env() == :test do
      forward "/", VanillaWeb.LongNamesRouter
    end
  end
end
