ExUnit.start(exclude: [:browser])

if System.get_env("FABLEBOOK_E2E") == "1" do
  {:ok, _} = Agent.start_link(fn -> [] end, name: OperatorHost.E2e.Errors)
  {:ok, _} = PhoenixTest.Playwright.Supervisor.start_link()
  Application.put_env(:phoenix_test, :base_url, System.fetch_env!("FABLEBOOK_OPERATOR_E2E_URL"))
end
