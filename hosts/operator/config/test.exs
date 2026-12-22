import Config

config :operator_host, OperatorHost.Endpoint,
  secret_key_base: String.duplicate("fablebook-operator-test-key-", 4)

if System.get_env("FABLEBOOK_E2E") == "1" do
  config :phoenix_test,
    otp_app: :operator_host,
    playwright: [
      assets_dir: "../vanilla/assets",
      timeout: 10_000,
      browser_launch_timeout: 60_000,
      browser_pools: [[id: :default_pool, size: 1]],
      js_logger: OperatorHost.E2e.JsLogger
    ]
end
