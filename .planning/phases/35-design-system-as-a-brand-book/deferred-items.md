## Deferred Items

- Two operator host test files are not `mix format` clean under the host formatter
  status: open
  **What:** `hosts/operator/test/catalog_ui_test.exs` and `hosts/operator/test/operator_browser_test.exs` had unformatted lines before plan 35-04. The root `mix format --check-formatted` does not cover them.
- A look book plate with no tabbable control takes a Tab stop that cannot be seen
  status: resolved
  **Resolution:** The Canvas marks its own frame when the frame is the tab stop, and the chrome draws the focus ring from that mark (review 35 fix pass; `operator_browser_test.exs`, "a plate with no control shows a focus ring as its own tab stop").
  **What:** Four of the five operator plates hold no control in the tab order. Chromium still stops on each frame, shows no focus ring and does not scroll to it. No CSS selector on the parent page matches that state. The Canvas would have to draw the ring or the frame would have to leave the tab order.
- The loading board draws a second square under each row's checkbox column in narrow frames
  status: open
  **What:** In `hosts/operator/storybook/dispatch_board.ex` the seventh skeleton cell lacks the class that hides its column below a 900px board, so it wraps. Visible in the Loading board plate at 768px and below. Not changed in Phase 35, which keeps the operator board unchanged.

## After owner acceptance (2026-12-29, from 35-VERIFICATION.md)

- The 20rem specimen column clips a long 56px sample from another canon; the operator Book is unaffected.
- Gamut leader lines cross labels, and a long color name is cut at 320px, for canons with equal or all-narrow shares; the comment in `palette.ex` overstates the guarantee.
- No browser check pins the two-column type layout (INT-20261229-05).
