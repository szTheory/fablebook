## Deferred Items

- Two operator host test files are not `mix format` clean under the host formatter
  status: open
  **What:** `hosts/operator/test/catalog_ui_test.exs` and `hosts/operator/test/operator_browser_test.exs` had unformatted lines before plan 35-04. The root `mix format --check-formatted` does not cover them.
