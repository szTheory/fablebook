defmodule VanillaWeb.Plugs.E2eJourneyPreview do
  @moduledoc false

  @behaviour Plug

  import Plug.Conn

  @impl Plug
  def init(opts), do: opts

  @impl Plug
  def call(conn, _opts) do
    if System.get_env("FABLEBOOK_E2E") == "1" do
      put_session(conn, "journey_previews", %{
        "header" => %{
          description: "A header walks from a title-only state to a subtitle.",
          steps: [
            %{
              title:
                "Start with a title that is deliberately long enough to wrap across the Journey step heading",
              description: "The title-only header.",
              scenario_id: "title_only"
            },
            %{
              title:
                "Add a subtitle that is deliberately long enough to wrap across the Journey step heading",
              description: "The header with a subtitle.",
              scenario_id: "with_subtitle"
            }
          ]
        }
      })
    else
      conn
    end
  end
end

defmodule VanillaWeb.Book.JourneyPreview do
  @moduledoc false

  @doc false
  def session(conn) do
    %{
      "book" => VanillaWeb.Storybook,
      "asset_base" => "/dev/fablebook/assets",
      "csp_nonce_assign_key" => :csp_nonce,
      "csp_nonce" => conn.assigns[:csp_nonce],
      "journey_previews" => Plug.Conn.get_session(conn, "journey_previews") || %{}
    }
  end
end
