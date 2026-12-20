# 0005. Workbench chrome is packaged like LiveDashboard

**Status:** Accepted · **Cites:** INT-20261028-01, INT-20261028-02

## Context
Owner DNA (mailglass_admin, oban_powertools) and LiveDashboard prove the pattern. phoenix_storybook problems this avoids:
- it could not nest under `/dev`;
- it required a separate `storybook.css`/`storybook.js` and a Tailwind build;
- it ignored CSP (#149).

## Decision
- **Mounting:**
  - `import Fablebook.Router` and `fablebook "/fablebook", MyAppWeb.Storybook`. The installer default is `/dev/fablebook` inside `dev_routes` (the Book module).
  - The prefix comes from `Phoenix.Router.scoped_path/2`, so nesting under any scope works.
  - Options are validated by NimbleOptions.
  - Implemented options: `canvas_pipeline`, `canvas_root_layout`, `csp_nonce_assign_key`.
  - Deferred and not implemented: `on_mount`, `live_session_name`, `as`.
- **Chrome assets:**
  - Authored sources live at `assets/css/fablebook.css` and `assets/js/fablebook.js`. `bin/build_chrome_assets` copies them byte-for-byte to the committed `priv/static/fablebook.css` and `priv/static/fablebook.js`, with no minification and no build tool. Only the `priv/static` copies ship; the authored sources do not.
  - The committed copies are embedded at compile time (`@external_resource` + `File.read!`), served from MD5-hashed, digest-addressed path URLs with `immutable` caching, and every Fablebook-authored inline tag carries a nonce. MD5 is a cache-busting digest, not an integrity control.
  - A contract test fails when a committed copy drifts from its authored source; the drift check is the guard, not a build step.
- **Phoenix JS:** `phoenix.js` and `phoenix_live_view.js` are read from the host's deps via `Application.app_dir`, so client and server versions always match and the tarball stays small.
- **Processes:** zero. There is no application callback and no supervisor (owner rule: no `name: __MODULE__` singletons).

## Rejected
- Requiring host asset pipeline changes.
- daisyUI in the chrome (see ADR 0013).

## Reversal trigger
None expected.
