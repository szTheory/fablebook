# Fablebook usage rules

- Fablebook is unreleased. This version reserves the name; the hand-wired install and authoring path in the README is pre-release and may change.
- Mount Fablebook only inside the router's `if Application.compile_env(:my_app, :dev_routes)` block. A mount that a prod build can reach fails to compile.
- Call `fablebook` only inside a Phoenix router, after `import Fablebook.Router`. It takes a path and a Book module plus the options `canvas_pipeline`, `canvas_root_layout` and `csp_nonce_assign_key`.
- Fablebook emits its own nonce'd stylesheet link and classic script from `<mount>/assets/css-:digest` and `<mount>/assets/js-:digest`; do not add your own Fablebook `<link>` or `<script>`.
- Merge `window.FablebookHooks` into your `LiveSocket` hooks; never copy the three hooks into your app.

```javascript
hooks: {...colocatedHooks, ...(window.FablebookHooks || {})},
```
- Never call the router macro from controllers, LiveViews or other modules.
- Define a Book as a module with `__fablebook_book__/0` (pre-release, may change).
- Keep Stories in a `storybook/` directory that is on `elixirc_paths` only in dev and test.
- Add `:fablebook` to `compilers` only in dev and test, and keep `:phoenix_live_view`.
- Select a Scenario as `<book>/<story>/<scenario>` and bundle it with `mix fablebook.bundle`.
- Write Subjects as plain function components. A component that calls `assign` or `assign_new` fails to bundle with `:render_failed`.
