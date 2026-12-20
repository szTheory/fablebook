import Config

# We don't run a server during test. If one is required,
# you can enable the server option below.
e2e? = System.get_env("FABLEBOOK_E2E") == "1"

config :vanilla, VanillaWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: 4002],
  secret_key_base: "OvitLqIxE3EZuIIoLhySCEVX2bQV+1MLNNoCaXcPDQfz/leAh53CFVB7RO6w1M88",
  server: e2e?

if e2e? do
  config :phoenix_test,
    otp_app: :vanilla,
    playwright: [
      assets_dir: "./assets",
      timeout: 10_000,
      browser_launch_timeout: 60_000,
      browser_pools: [[id: :default_pool, size: 1]],
      js_logger: VanillaWeb.E2e.JsLogger
    ]
end

# Print only warnings and errors during test
config :logger, level: :warning

# Initialize plugs at runtime for faster test compilation
config :phoenix, :plug_init_mode, :runtime

# Enable helpful, but potentially expensive runtime checks
config :phoenix_live_view,
  enable_expensive_runtime_checks: true

# Sort query params output of verified routes for robust url comparisons
config :phoenix,
  sort_verified_routes_query_params: true

config :vanilla, dev_routes: true
