# Phase 14: Fresh-Host Consumer Proof - Context

**Gathered:** 2026-12-05
**Status:** Ready for planning

<domain>
## Phase Boundary

A Phoenix developer can follow a documented, hand-wired path in a fresh `phx.new` host to author a Book and Story, render its Scenario through the library and run `mix fablebook.bundle`, and CI proves it without a browser lane. The phase delivers `hosts/vanilla`, a rendering and bundling `bin/smoke_consumer`, an Install and Authoring section in `README.md` and `usage-rules.md` with a drift check, and `ci.yml` headroom (QA-04, LLM-01, DOCS-01, CI-01). It does not deliver an installer, Canvas containment, a browser lane, adopter dogfood, selectors beyond one Scenario, or any release, tag push, Hex publish, version bump or deployment (INT-20261205-02, INT-20261205-03).

</domain>

<decisions>
## Implementation Decisions

### hosts/vanilla
- `hosts/vanilla` is the committed output of `phx.new 1.8.16 --no-ecto --no-mailer` (ADR 0020), with its own `mix.lock`, `{:fablebook, path: "../.."}`, a build path under `_build/vanilla/`, and a README that records the exact generation command and the hand-wired diff. Lanes: core only in this phase; a floor lockfile for vanilla is deferred.
- The hand wiring is exactly what the README documents: the `fablebook` mount inside the `dev_routes` block, the `compilers` entry (`[:phoenix_live_view] ++ Mix.compilers() ++ [:fablebook]`) in dev and test, `storybook/` in dev and test `elixirc_paths`, and one hand-written Book module exposing `__fablebook_book__/0` (the only Book contract that exists; there is no `use Fablebook.Book` macro).
- The host app is named `vanilla` in both the committed host and the smoke host, so the overlay files are byte-identical. The sample Book is `VanillaWeb.Storybook` (`id: "vanilla"`, `path: "/dev/fablebook"`, `story_modules: :discover`) with a `Header` Story (subject `CoreComponents.header/1`, two Scenarios with slots) and an `Icon` Story. Research (14-RESEARCH.md) reproduced that the generated `CoreComponents.button` calls `assign_new`, which the render seam cannot bundle (`:render_failed`); `header` and `icon` bundle end to end. The README documents the limit; no library change this phase.
- The generated `compilers` entry is `[:phoenix_live_view] ++ Mix.compilers()`; the wiring appends `:fablebook` and keeps `:phoenix_live_view` (dev and test only). The nested `.git` created by `phx.new` is removed before committing; generator output (including `AGENTS.md`) is kept literal and the host `README.md` is replaced by the generation command plus the hand-wired diff.

### Smoke proof
- `bin/smoke_consumer` overlays the same Book and Story files and the same wiring that `hosts/vanilla` and the README show, then runs: dev compile with warnings as errors (so the `:fablebook` compiler validates the Story), `mix fablebook.bundle <book>/<story>/<scenario>`, an assertion that `bundle.json` is non-empty, names the Scenario and is labelled "no-browser", and the existing prod-build check that no Fablebook route exists. Mounted-page rendering in a browser or `Plug.Conn` is reported `not-run`, never `pass`, because `dev_routes` is false in the test environment and no browser lane exists.
- The same check runs against `hosts/vanilla` itself, so the committed host and the generated host cannot drift apart silently. The smoke run stays in the `nightly` job (it already runs there and on release PRs); a hosted receipt for the phase comes from a `workflow_dispatch` run on the phase branch.
- Baseline (cheap check run at discuss): `bin/smoke_consumer --path .` passes on `main` today with exit 0 (it needs the toolchain on `PATH`; under asdf shims set `ASDF_ELIXIR_VERSION` and `ASDF_ERLANG_VERSION` so the script's temporary directory resolves the same toolchain).

### Documentation
- `README.md` and `usage-rules.md` gain an Install and Authoring section: the hand-wired mount, the `compilers` and `elixirc_paths` entries, the Book module contract, a Story with a Scenario, and the bundle command with its `_build/fablebook/bundles/<book>/<story>/<scenario>` default. The Book contract is documented as pre-release and subject to change. The "reserves the name" and "unreleased" wording stays.
- A test fails if the fenced snippets in the README drift from the files in `hosts/vanilla` they cite. The test lives outside `test/contract/` so it does not trigger the ADR 0021 pairing rule.

### CI headroom
- The two operator-host `mix test` steps and the production-boundary step that repeat in `core` and `floor` move into one `bin/` script, keeping every test file, lane and gate. The stale "Run the Cast and URLState mutation floors" label becomes accurate. The vanilla compile check joins `core`, not `floor` (floor ran 13m52s of its 15 minutes on PR #131). No new job, no new workflow file, no `paths:` filter.
- `test/contract/ci_shape_test.exs` is not edited. The `ci.yml` change ships as its own PR so ADR 0021 holds; if the script move needs a contract-test change, that change ships in a separate PR first.

### Decided autonomously
- [hosts/vanilla] Q: "Commit the generated tree or generate it in CI?" → Selected: "Commit the generated tree with a README recording the command" — deleting the directory undoes it and nothing outside the repository depends on it.
- [hosts/vanilla] Q: "Which phx.new version?" → Selected: "1.8.16, as ADR 0020 and bin/smoke_consumer already pin" — a pin in one script and one README line.
- [hosts/vanilla] Q: "Which lockfiles and lanes?" → Selected: "One lockfile, core lane only" — adding a floor lockfile later is additive.
- [hosts/vanilla] Q: "Which component does the sample Story render?" → Selected: "CoreComponents.header (two Scenarios) and icon; amended after research showed button cannot be bundled (assign_new)" — a Story is one small file.
- [Smoke proof] Q: "How is rendering proven without a browser?" → Selected: "The bundle task renders through the render seam; mounted-page checks report not-run" — adds no dependency and can be strengthened by a later browser phase.
- [Smoke proof] Q: "Where does the smoke run?" → Selected: "Stay in nightly and release PRs, plus a workflow_dispatch receipt" — moving a step between jobs is a one-line edit.
- [Documentation] Q: "How are README snippets kept honest?" → Selected: "A non-contract ExUnit test compares fenced snippets to hosts/vanilla files" — a test file can be deleted or reshaped without a migration.
- [CI headroom] Q: "How does ci.yml gain lines?" → Selected: "Move the repeated operator-host steps into one bin script" — the script is the same commands, and the steps can be inlined again.

### Claude's Discretion
README section placement, heading and prose wording, the Scenario titles and descriptions, the script name for the folded CI steps, and the exact drift-test mechanics. The Owner's standing direction (phase structure and equivalent product wording are Claude's call, with a recommendation recorded) covers these; the glossary words apply (Scenario, never "variant").

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `bin/smoke_consumer` already generates a `phx.new 1.8.16 --no-ecto --no-mailer --no-install` host, patches `mix.exs` and the router with awk, and checks the dev route and prod absence. It mounts `SmokeHostWeb.Storybook` but never defines it.
- `hosts/operator/mix.exs` shows the dev/test `compilers`, `elixirc_paths` and path-dependency wiring to copy; `hosts/operator/storybook/operator_book.ex` and `phase12_controls_demo.ex` show the Book and Story shapes.
- `test/support/fablebook/bundle_fixtures.ex` holds the smallest Book module (`__fablebook_book__/0` returning a map with `id`, `title`, `description`, `path`, `otp_app`, `namespace`, `story_modules: :discover`) and a one-component Story.
- `lib/mix/tasks/compile.fablebook.ex` validates Story subjects and ownership for Books it finds in the host's compiled modules.

### Established Patterns
- Host apps have no Ecto, depend on the library by path, keep their own lockfile and use build paths outside the host directory. CI installs the operator host with `mix deps.get --check-locked` and `hex.audit`.
- `ci.yml` is capped at 250 lines by `test/contract/ci_shape_test.exs` (246 today). Node tooling is allowed only in jobs named `e2e` or `nightly`.
- Package `files` are `lib mix.exs .formatter.exs README.md LICENSE CHANGELOG.md usage-rules.md`; `hosts/` is not packaged.

### Integration Points
- `.github/workflows/ci.yml` `core` job (vanilla compile), `nightly` job (smoke), and the operator-host steps repeated in `core` and `floor`.
- `README.md` and `usage-rules.md`, which are in the Hex tarball and checked by the tarball allowlist test.
- Root checks that might scan `hosts/` (dependency-boundary script, formatter inputs, credo): verify at plan time that a new host does not widen root dependencies or fail `mix ci`.

</code_context>

<specifics>
## Specific Ideas

No specific requirements beyond the success criteria. Risks to verify early in planning: the generated host fetches `heroicons` and `daisyui` from git, so measure core-job time before committing to the vanilla compile step; confirm `mix fablebook.bundle` works from a path dependency whose host build directory is not named `dev` or `test`; keep `bin/smoke_consumer` runnable on a developer machine.

</specifics>

<deferred>
## Deferred Ideas

- A `use Fablebook.Book` macro or generator so adopters need not hand-write `__fablebook_book__/0` (Installer and DX).
- A floor-lane lockfile for `hosts/vanilla` and its use as the installer golden (Installer core).
- Mounted-page rendering evidence in a real browser and CSP end-to-end checks (Canvas fidelity, browser route).
- A `--hex` smoke run in the release path (owner approval, release gate).
- Igniter installation and the doctor (Installer core, Q17).

</deferred>
