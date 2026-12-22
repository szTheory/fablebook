defmodule OperatorHost.E2e.JsLogger do
  @moduledoc false

  @behaviour PlaywrightEx.JsLogger

  @impl true
  def log(:error, text, msg) do
    Agent.update(OperatorHost.E2e.Errors, &[{text, msg} | &1])
    PhoenixTest.Playwright.JsLogger.log(:error, text, msg)
  end

  def log(level, text, msg), do: PhoenixTest.Playwright.JsLogger.log(level, text, msg)
end
