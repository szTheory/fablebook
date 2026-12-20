# Next milestone recommendation after v0.17

Selected by the owner in [INT-20261219-04](../intent/sources/2026-12-19-04-select-v018-chrome-asset-delivery.md). Evidence comes from four read-only lenses run 2026-12-19 (implementation reality, product sequencing, verification/CI, adversarial). Claims marked *inferred* were not executed.

## Recommendation

**v0.18 Chrome Asset Delivery**, global Phases 25 and 26. Fablebook has no shipped browser assets: the workbench chrome CSS exists only in `hosts/operator/priv/static/assets/app.css`, `hosts/vanilla` defines none of it, and the three hooks exist only as hand copies. Build the delivery layer ADR 0005, ADR 0013 and CLAUDE.md already decide, then prove it on a fresh host.

## Evidence

**The asset gap is real and visible.**
- `priv/` contains only Dialyzer PLTs; there is no `priv/static` and no root `assets/`. No library code reads a packaged asset (`implementation lens`, verified).
- `lib/fablebook/book_live.ex` renders chrome classes (`.ui-catalog`, `.catalog-sidebar`, `.scenario-link`, …) that are defined only in `hosts/operator/priv/static/assets/app.css:99-422`. That file is hand-authored plain CSS (no `@layer`, no `--tw-`, no Tailwind output).
- `hosts/vanilla/assets/css/app.css` (105 lines) defines none of those classes, so the fresh host's UI catalog is unstyled.
- The library emits `phx-hook="FablebookCanvas"` (`book_live.ex:942`), `FablebookCopyScenario` (`:888`) and `FablebookJourneySteps` (`:1021`). `hosts/vanilla/assets/js/app.js` registers only `FablebookCanvas`; `hosts/operator/priv/static/assets/app.js` hand-writes all three, and its canvas hook lacks Phase 24's navigation interception.

**The decisions already exist; the code does not.**
- ADR 0005: `priv/static/fablebook.css` and `fablebook.js` are committed, embedded at compile time, served from MD5-hashed URLs with `immutable` caching, every inline tag carries a nonce, and CI fails on drift. It also names `on_mount`, `live_session_name`, `csp_nonce_assign_key` and `as` as validated options.
- ADR 0003: "Fablebook provides placement CSS through a nonce'd `<style>`."
- ADR 0013: the chrome is ink-on-neutral with `fb-` OKLCH tokens and no daisyUI.
- Code today: two router options only (`canvas_pipeline`, `canvas_root_layout`, `router.ex:30-33`), and `:csp_nonce` hardcoded at `book_live.ex:1092`.

**Two contract tests block the obvious implementations.**
- `test/contract/tarball_test.exs:11` denies `priv/` and `:38-41` asserts `priv/static/app.js` is rejected.
- `test/contract/style_attr_test.exs:9` bans `<style` in `lib/**/*.{ex,heex}`.
- ADR 0021 therefore requires the contract-test changes in PRs separate from the implementation.

**Cheap, trustworthy evidence exists.**
- `ci.yml` is 239 lines (11 lines of headroom); the setup action is at its 60-line cap. No new job is needed.
- The `e2e` lane is 101-133 s, 230 s under the critical path, and picks up new `@moduletag browser: :chromium` files for 0 `ci.yml` lines (`bin/verify_e2e:39`).
- Root tests, `hosts/vanilla` (core:2), `hosts/operator` (core:3/floor:3), `prod_guard`, `tarball`, `style_attr`, `dependency_budget` and `ci_shape` all apply without a new lane.

## Alternatives considered

- **Placement and Static Render (CTAIN-05).** The recorded directional next step. It opens with an unresolved Placement CSS channel (ADR 0003 vs `style_attr_test` vs `tarball_test`), a `render_mode` naming collision (`manifest.ex:214` means `attrs_slots|heex|unsupported`, while GLOSSARY's "Render mode" means live/static), and a hard "no LiveSocket" honesty trap because the host root layout boots a LiveSocket. It becomes cheap once the delivery layer exists.
- **Install/DX (hooks + installer).** As stated it exceeds five plans, and "installer wiring" has no ADR-compliant mechanism: ADR 0019 forbids the installer touching `app.js`. INST-01 is provisional on Q17 and sequenced after the Doctor/operator-host slots.
- **Canvas diagnostics, hot reload and Globals.** Most blocked: Q10, Q11, Q13, a Doctor-core prerequisite re-typing, and PlaywrightEx media-emulation gaps.
- **Hooks and nonce only.** Smallest slice, but it leaves the UI catalog unstyled on a fresh host.

## Typed prerequisites and risks

- **No typed gate blocks it.** `PLANNING-GATES.json` has one open gate, `guard-aggregate`, which blocks only `walking-skeleton`.
- **Dependency boundary.** Adding the `tailwind`/`esbuild` Hex packages would trip `bin/verify_root_dependency_boundary` and `dependency_budget_test`. The operator's chrome CSS is already hand-authored plain CSS, so the first cut can commit authored CSS with a source/committed drift check and amend ADR 0005's build clause rather than add a build dependency.
- **CSS split.** The operator's 1347-line `app.css` mixes host styling (`:root`, fonts, body) with Fablebook chrome. The extraction must keep the host's own styling in the host and move only the chrome.
- **Contract sequencing.** `tarball_test` (allow the two asset paths) is a test-only PR; the implementation follows in a lib PR (ADR 0021).
- **Honesty.** "Styled fresh host" and "hooks mounted, no console errors" are only `pass` with a real browser capture; server-side asset presence alone is not the claim.

## Product reality

Advances Runnable demo: the UI catalog becomes Fablebook-styled and behaviour-complete on any host, and the delivery channel unblocks Placement, the installer and Workbench UX. It is not applied canon, dogfood or a release.
