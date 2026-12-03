defmodule Fablebook.TestingFixture.Component do
  use Phoenix.Component

  attr :label, :string, required: true
  slot :footer, required: true

  def render(assigns) do
    ~H"""
    <article data-fixture-component>
      <h2>{@label}</h2>
      <footer :for={footer <- @footer}>{render_slot(footer)}</footer>
    </article>
    """
  end
end

defmodule Fablebook.TestingFixture.Book do
  def __fablebook_book__ do
    %{
      id: "scenario_fixture",
      title: "Scenario fixture",
      description: "Independent generated-test and mount fixture.",
      path: "/admin/dev/fablebook",
      story_modules: [Fablebook.TestingFixture.Book.Fixture]
    }
  end
end

defmodule Fablebook.TestingFixture.Book.Fixture do
  use Phoenix.Component

  use Fablebook.Story,
    subject: &Fablebook.TestingFixture.Component.render/1,
    tier: :pattern

  @scenario title: "Attrs and slots",
            desc: "A compiled attrs and slots Scenario.",
            persona: "fixture-persona"
  def attrs_slots do
    %{
      attrs: %{label: "Authored attrs and slots"},
      slots: %{footer: [%{content: "Authored footer content"}]}
    }
  end

  @scenario title: "Compiled HEEx", desc: "A compiled HEEx Scenario.", job: "fixture-job"
  def compiled(assigns) do
    ~H"<article data-authored-form='heex'><h2>Compiled HEEx content</h2><p>Authored HEEx assigns</p></article>"
  end
end

defmodule Fablebook.TestingFixture.Endpoint do
  use Phoenix.Endpoint, otp_app: :operator_host

  @session_options [
    store: :cookie,
    key: "_fablebook_testing_fixture_key",
    signing_salt: "fablebook-testing-fixture-session",
    same_site: "Lax"
  ]

  socket("/live", Phoenix.LiveView.Socket, websocket: [connect_info: [session: @session_options]])
end

defmodule OperatorHost.ScenarioFixtureTest do
  use ExUnit.Case, async: false

  import Phoenix.ConnTest
  import Phoenix.LiveViewTest
  require Fablebook.Testing

  alias Fablebook.{Error, Testing}

  @endpoint Fablebook.TestingFixture.Endpoint
  @authoritative_records %{
    persona: %{"fixture-persona" => %{id: "fixture-persona", name: "Fixture persona"}},
    job: %{"fixture-job" => %{id: "fixture-job", title: "Fixture job"}}
  }

  Fablebook.Testing.generate_tests(Fablebook.TestingFixture.Book,
    authoritative_records: %{
      persona: %{"fixture-persona" => %{id: "fixture-persona", name: "Fixture persona"}},
      job: %{"fixture-job" => %{id: "fixture-job", title: "Fixture job"}}
    }
  )

  setup do
    previous = Application.get_env(:operator_host, Fablebook.TestingFixture.Endpoint)

    Application.put_env(:operator_host, Fablebook.TestingFixture.Endpoint,
      secret_key_base: String.duplicate("testing-fixture-endpoint-key-", 4),
      server: false,
      pubsub_server: OperatorHost.PubSub,
      live_view: [signing_salt: "testing-fixture-live-view"]
    )

    on_exit(fn ->
      if previous do
        Application.put_env(:operator_host, Fablebook.TestingFixture.Endpoint, previous)
      else
        Application.delete_env(:operator_host, Fablebook.TestingFixture.Endpoint)
      end
    end)

    start_supervised!({Fablebook.TestingFixture.Endpoint, server: false})
    :ok
  end

  test "the authoritative fixture registers both exact generated cases and passes with zero Waivers" do
    generated =
      __MODULE__.__ex_unit__().tests
      |> Enum.filter(&Map.has_key?(&1.tags, :scenario_id))

    assert Enum.map(generated, fn test ->
             {test.tags.book_id, test.tags.story_id, test.tags.scenario_id, test.tags.source_file}
           end) == [
             {"scenario_fixture", "fixture", "attrs_slots", "test/scenario_fixture_test.exs"},
             {"scenario_fixture", "fixture", "compiled", "test/scenario_fixture_test.exs"}
           ]

    for scenario_id <- ["attrs_slots", "compiled"] do
      result =
        Testing.check_scenario(
          {Fablebook.TestingFixture.Book, "fixture", scenario_id},
          %{authoritative_records: @authoritative_records}
        )

      assert result.verdict == :pass
      assert result.waiver_count == 0
      assert Enum.all?(result.findings, &(&1.status in [:pass, :not_applicable]))
    end
  end

  test "both authored forms mount through the independent endpoint" do
    assert {:ok, %Phoenix.LiveViewTest.View{} = attrs_view, attrs_html} =
             Testing.mount_scenario(build_conn(), {
               Fablebook.TestingFixture.Book,
               "fixture",
               "attrs_slots"
             })

    assert attrs_html =~ ~s(data-fablebook-scenario="attrs_slots")
    assert attrs_html =~ ~s(data-render-mode="attrs_slots")
    assert attrs_html =~ "Authored attrs and slots"
    assert attrs_html =~ "Authored footer content"
    assert render(attrs_view) =~ "Authored footer content"

    assert {:ok, %Phoenix.LiveViewTest.View{}, heex_html} =
             Testing.mount_scenario(build_conn(), {
               Fablebook.TestingFixture.Book,
               "fixture",
               "compiled"
             })

    assert heex_html =~ ~s(data-fablebook-scenario="compiled")
    assert heex_html =~ ~s(data-render-mode="heex")
    assert heex_html =~ "Compiled HEEx content"
    assert heex_html =~ "Authored HEEx assigns"
  end

  test "separate connections keep independent Scenario selections and forged IDs are rejected" do
    {:ok, attrs_view, attrs_html} =
      Testing.mount_scenario(build_conn(), {
        Fablebook.TestingFixture.Book,
        "fixture",
        "attrs_slots"
      })

    {:ok, heex_view, heex_html} =
      Testing.mount_scenario(build_conn(), {
        Fablebook.TestingFixture.Book,
        "fixture",
        "compiled"
      })

    refute attrs_view.pid == heex_view.pid
    assert attrs_html =~ "Authored attrs and slots"
    refute attrs_html =~ "Compiled HEEx content"
    assert heex_html =~ "Compiled HEEx content"
    refute heex_html =~ "Authored attrs and slots"
    assert render(attrs_view) =~ "Authored attrs and slots"

    assert {:error, %Error{type: :scenario_not_found}} =
             Testing.mount_scenario(build_conn(), {
               Fablebook.TestingFixture.Book,
               "fixture",
               "forged"
             })

    assert {:ok, _view, rejected_html} =
             live_isolated(build_conn(), Fablebook.Testing.ScenarioLive,
               session: %{
                 "book_module" => Fablebook.TestingFixture.Book,
                 "book_id" => "scenario_fixture",
                 "story_id" => "fixture",
                 "scenario_id" => "forged"
               }
             )

    assert rejected_html =~ ~s(data-scenario-evidence="unavailable")
    assert rejected_html =~ "no available render evidence"
  end

  test "the mount macro preserves the raw isolated LiveView redirect result" do
    selection = {Fablebook.TestingFixture.Book, "fixture", "attrs_slots"}
    session = Fablebook.Testing.__scenario_session__(selection) |> elem(1)

    helper_result = Testing.mount_scenario(redirecting_conn(), selection)

    direct_result =
      redirecting_conn()
      |> live_isolated(Fablebook.Testing.ScenarioLive, session: session)

    assert {:error, {:redirect, %{to: "/fixture-mount-redirect"}}} = helper_result
    assert helper_result == direct_result
  end

  defp redirecting_conn do
    build_conn()
    |> Plug.Conn.register_before_send(fn conn ->
      conn
      |> Plug.Conn.put_resp_header("location", "/fixture-mount-redirect")
      |> Plug.Conn.resp(:found, "")
    end)
  end
end
