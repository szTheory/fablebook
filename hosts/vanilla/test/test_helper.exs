ExUnit.start(exclude: [:browser])

if System.get_env("FABLEBOOK_E2E") == "1" do
  {:ok, _} = Agent.start_link(fn -> [] end, name: VanillaWeb.E2e.Errors)
  {:ok, _} = PhoenixTest.Playwright.Supervisor.start_link()
  Application.put_env(:phoenix_test, :base_url, VanillaWeb.Endpoint.url())
end
