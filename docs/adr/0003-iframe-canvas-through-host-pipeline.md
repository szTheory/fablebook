# 0003. The canvas is always an iframe rendered through the host's pipeline and root layout

**Status:** Accepted · Amended 2026-12-09 (INT-20261209-04) · **Cites:** INT-20261028-01, INT-20261028-04, INT-20261209-04

## Context
The biggest group of phoenix_storybook complaints comes from rendering inline in a shared DOM:
- fonts, preflight and Tailwind v4 layer conflicts: #494, #615, #652, #699, #419, #426, #289, #178, #17;
- hook re-registration: #284, #268, #287, #657;
- serif overrides.

Colocated hooks and colocated CSS (LiveView 1.1/1.2) work only when the host's `app.js` and `app.css` are loaded.

## Decision
- The router macro defines a **canvas** `live_session` with no `root_layout` override, so it inherits the host pipeline's root layout. That brings the host's `app.css`, `app.js`, colocated hooks, LiveSocket, CSRF, CSP and fonts.
- The workbench embeds the canvas in a same-origin iframe. Phoenix 1.8's default `frame-ancestors 'self'` already permits this.
- The grid ("All scenarios") renders one lazy iframe per Scenario tile; "One scenario" uses the same render path in its own iframe. See Amendments.
- Fablebook injects no JS into the canvas except the opt-in probe.
- Options: `canvas_pipeline` and `canvas_root_layout` overrides, for hosts whose root layout carries analytics or other side effects.

## Rejected
- Inline rendering with a CSS prefix: this is the incumbent's original mistake.
- A separate endpoint (the LiveDebugger model): it loses the host's CSS and hooks, and with them fidelity.
- An inline opt-in mode in 1.0: YAGNI.

## Consequences
- When the host app breaks, the canvas breaks too. The canvas therefore shows a diagnostic: missing `window.liveSocket`, `frame-ancestors`, X-Frame-Options.
- Classes used only in stories never reach production CSS. Stories use the app's real classes, and Fablebook provides placement CSS through a nonce'd `<style>`.

## Reversal trigger
A grid of 40 scenarios exceeds the render budget in ADR 0015, even with stacked rendering and lazy loading.

## Amendments (Canvas containment, 2026-12-09)
- Per-tile `loading="lazy"` iframes are the default for Area, Screen and fullscreen Placement (Q8, INT-20261209-04). The grid tile and the single view share one render path.
- One stacked document is allowed only for Primitive and Pattern, and only after a spike passes these cases: duplicate ids, a hook, a portal, a modal, `min-h-screen` and a LiveComponent crash in `handle_event`.
- Past about 12 live tiles, the grid uses static-render tiles.
- `canvas_pipeline` names an additional pipeline piped through the canvas routes only, because the canvas inherits the enclosing scope's pipeline and Phoenix rejects a repeated `pipe_through`. `canvas_root_layout` sets the canvas session root layout.
- The iframe carries no attribute-based confinement claim, because same-origin content can undo it (Q23). The real controls are no eval, the signed topic, the dev-only mount, CSP nonces and `frame-ancestors 'self'`.
- The reversal trigger above is unchanged and also covers this amendment.
- Fablebook's placement CSS now arrives as a nonce'd, digest-addressed stylesheet link served by `Fablebook.Assets`, not as an inline style element. This supersedes the Consequences sentence "Fablebook provides placement CSS through a nonce'd `<style>`".
