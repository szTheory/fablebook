---
phase: 27-canon-foundation-and-operator-board
reviewed: 2026-12-20T19:20:00Z
depth: standard
files_reviewed: 59
files_reviewed_list:
  - lib/fablebook/canon.ex
  - lib/fablebook/canon/frontmatter.ex
  - lib/fablebook/canon/entry.ex
  - lib/fablebook/canon/tokens.ex
  - lib/fablebook/canon/scheme.ex
  - lib/fablebook/canon/contrast.ex
  - lib/fablebook/canon/layers.ex
  - lib/fablebook/canon/provenance.ex
  - lib/fablebook/catalog.ex
  - hosts/operator/storybook/dispatch_board.ex
  - hosts/operator/storybook/operator_book.ex
  - hosts/operator/priv/static/assets/app.css
  - hosts/operator/design/brand/tokens/logistify.tokens.json
  - hosts/operator/design/brand/tokens/scheme.json
  - hosts/operator/design/provenance.json
  - hosts/operator/design/product/waivers.json
  - hosts/operator/design/product/tokens/board.tokens.json
  - hosts/operator/design/brand/twins/logistify.md
  - hosts/operator/design/product/journeys/dispatcher-recovery.md
  - hosts/operator/design/product/rules/orange-not-status.md
  - hosts/operator/design/product/personas/persona-dispatcher.md
  - hosts/operator/design/product/sections/operator-console.md
  - hosts/operator/design/product/jobs/job-dispatcher.md
  - hosts/operator/design/brand/glossary/shipment.md
  - hosts/operator/design/brand/rules/status-words.md
  - hosts/operator/design/brand/tone/console-errors.md
  - hosts/operator/design/brand/voice/voice.md
  - hosts/operator/priv/static/assets/fonts/logistify/Archivo-normal-400-700.woff2
  - hosts/operator/priv/static/assets/fonts/logistify/RedHatMono-normal-400.woff2
  - hosts/operator/priv/static/assets/fonts/logistify/OFL-Archivo.txt
  - hosts/operator/priv/static/assets/fonts/logistify/OFL-RedHatMono.txt
  - bin/verify_canon
  - bin/verify_operator_host
  - bin/verify_operator_host_prod
  - hosts/operator/test/canon_test.exs
  - hosts/operator/test/dispatch_board_test.exs
  - hosts/operator/test/operator_host_test.exs
  - hosts/operator/test/catalog_ui_test.exs
  - hosts/operator/test/catalog_reload_test.exs
  - hosts/operator/test/fixtures/manifest/index.json
  - hosts/operator/test/fixtures/manifest/components.json
  - hosts/operator/test/fixtures/bundles/bulk_reassignment.json
  - test/fablebook/canon/frontmatter_test.exs
  - test/fablebook/canon/entry_test.exs
  - test/fablebook/canon/tokens_test.exs
  - test/fablebook/canon/scheme_test.exs
  - test/fablebook/canon/contrast_test.exs
  - test/fablebook/canon/layers_test.exs
  - test/fablebook/canon/provenance_test.exs
  - test/fablebook/canon/catalog_integration_test.exs
  - test/fablebook/canon/adr_amendments_test.exs
  - test/contract/canon_source_test.exs
  - test/support/fablebook/canon_generators.ex
  - test/support/fablebook/canon_fixtures.ex
  - test/fixtures/canon/brand/glossary/shipment.md
  - test/fixtures/canon/provenance.json
  - test/fixtures/canon/product/waivers.json
  - docs/adr/0012-canon-format.md
  - docs/adr/0020-host-apps-dogfood.md
findings:
  critical: 2
  warning: 5
  info: 6
  total: 13
  necessity: 0
status: issues_found
---

# Phase 27: Code Review Report

**Reviewed:** 2026-12-20T19:20:00Z
**Depth:** standard
**Files Reviewed:** 59
**Status:** issues_found

## Summary

Reviewed the Phase 27 canon foundation (strict frontmatter parser, entry model, DTCG token profile, scheme/role manifest, WCAG contrast check, layering with waivers, provenance verification, and the Catalog seams), the operator dispatch board (component, Story, CSS, fonts and recorded outputs), the verification scripts and the tests/ADRs. The implementation is generally strong: the parser is fail-closed on almost every hostile construct, no atom creation or YAML dependency exists, the loader is read-only and does not touch `.cache`, provenance hashes and the four-file font allowlist are enforced, the board is HEEx-escaped with no inline style/bindings, and the recorded outputs were regenerated only where the `canon:` declaration shifted lines.

Verification performed: `mix test test/fablebook/canon --warnings-as-errors` (125 passed), `cd hosts/operator && MIX_ENV=test mix test test/canon_test.exs test/dispatch_board_test.exs --warnings-as-errors` (29 passed), `bin/verify_canon --check-canon` (12/12), `bin/verify_canon --self-test` (5/5), plus targeted probes for the parser, token aliases, scheme default, depth caps, membership digests and path handling. The StreamData generator flake recorded in `deferred-items.md` was actually fixed by commit `08ab6bd` (the key pool is now 29 words); it is not re-reported. The contract guard landed in its own commit (`ef2bccd`, diff contains only `test/contract/canon_source_test.exs`); PR-level separation remains the orchestrator's call.

Two findings are release-blocking: a malformed frontmatter document (a top-level block list) raises instead of returning `:canon_invalid`, which makes `Catalog.build/1` mislabel the error as `:invalid_scenario` and crashes `bin/verify_canon`; and a leading `~` in a canon declaration or provenance path escapes the host root because the path that is validated differs from the path that is read. The remaining warnings are validation/completeness gaps (scheme `default`, alias type checking, resolver detection in the product token root, the missing waivers digest, and a hardcoded board row count). The necessity rubric (`~/.claude/gsd-core/references/necessity-review.md`) was read; no necessity findings: the defensive clauses that exist guard public API/trust boundaries rather than impossible internal states.

## Narrative Findings (AI reviewer)

## Critical Issues

### CR-01: Tilde paths bypass canon-root and provenance path validation

**File:** `lib/fablebook/canon.ex:95`, `lib/fablebook/canon/provenance.ex:52`, `lib/fablebook/canon/provenance.ex:258-275`, `lib/fablebook/canon.ex:104-112`, `lib/fablebook/catalog.ex:415-425`
**Severity:** Critical (BLOCKER)
**Issue:** `safe_declared_path/1`, `safe_canon_path/1` and `safe_relative/1` reject absolute paths, `.`, `..`, NUL and empty segments, but they accept a leading `~`. `Path.expand("~/x", cwd)` expands to the user's home directory. `resolve_root/2` validates `inspect_dirs(cwd, Path.split(Path.relative_to(absolute, cwd)))` — which re-joins the components under `cwd` — but then returns the *expanded* `absolute` path, so the path that is checked is not the path that is read. `Provenance.verify_file/3` has the same split: `inspect_file/2` checks `Path.join([base | Path.split(relative)])` while the read uses `Path.expand(relative, base)`.
**Failure scenario:** A Book declares `canon: [brand: "~/x", product: "~/y"]`. With a matching `Users/<name>/x` directory chain under the project root, `Canon.load/1` validates that chain and then reads `/Users/<name>/x` — outside the host root. Probe: a temporary cwd with `Users/jon/x` present returned `:canon_invalid %{reason: :enoent, file: "/Users/jon/x"}`, proving the read left `cwd`. A provenance entry `"path": "~/probe-nonexistent"` validates `<host_root>/~/probe-nonexistent` and then hashes `/Users/<name>/probe-nonexistent` (probe: `file: "~/probe-nonexistent"` read from home). This violates the loader's stated "reads only checked-in canon roots under the host root" guarantee and the must-have that every provenance path resolves under the host-root base. Precondition: a crafted Book declaration (compiled code) or checked-in `provenance.json`; the plan's threat model treats the declaration as untrusted input crossing this boundary.
**Fix:** Reject a leading `~` in all three validators, and read the inspected path rather than a re-expanded one. For example:

```elixir
# lib/fablebook/canon.ex, lib/fablebook/catalog.ex, lib/fablebook/canon/provenance.ex
defp safe_declared_path("~" <> _ = path), do: {:error, path_rejected(path)}
defp safe_canon_path("~" <> _), do: canon_error()
defp safe_relative("~" <> _ = path), do: {:error, path_rejected(path)}

# lib/fablebook/canon/provenance.ex
{:ok, bytes} <- File.read(Path.join([base | Path.split(relative)]))
```

Also assert in `resolve_root/2` that `absolute` is under `cwd` (for example `String.starts_with?(absolute, cwd <> "/")`) before returning it, and add a `~` case to the path-safety tests.

### CR-02: Top-level block-list frontmatter raises instead of returning `:canon_invalid`

**File:** `lib/fablebook/canon/frontmatter.ex:309-312` (`complete/3`), `lib/fablebook/canon/frontmatter.ex:27-28` (`parse/2`)
**Severity:** Critical (BLOCKER)
**Issue:** `complete/3` only matches a map with an empty remainder, or any data with a non-empty remainder. A frontmatter document whose top level is a block list (`---\n- one\n- two\n---\n`) makes `block/4` return a list with `rest == []`; `complete(list, [], file)` matches neither clause and raises `FunctionClauseError`. The parser contract is "every failure returns `%Fablebook.Error{type: :canon_invalid, details: %{file, line, key, value, fix}}`".
**Failure scenario:** A canon Markdown file that accidentally starts with a list (or a dash-only line) makes `Frontmatter.parse/2` raise. Through `Catalog.build/1`, `safe_build/2` rescues the exception and returns the generic `:invalid_scenario` ("A trusted Book or Story declaration could not be read"), not `:canon_invalid` with the five detail fields — exactly the failure the phase's must-have forbids. Through `bin/verify_canon --check-canon`, `Canon.load/1` raises and the script exits with a stack trace instead of printing a structured `fail` line. Probes: `Frontmatter.parse("---\n- a\n---\n", "x.md")` raised `FunctionClauseError`; `Canon.load/1` against a temp canon with that file raised the same.
**Fix:** Add the missing clause and a rejection-table case:

```elixir
defp complete(data, [], _file) when is_map(data), do: :ok
defp complete(_data, [], file), do: error(file, 1, nil, nil, "Write the frontmatter as 'key: value' pairs.")
```

Alternatively reject a top-level list in `parse/2` before calling `complete/3`. Add `{"a top-level block list", "---\n- a\n---\n"}` to `@rejections` in `test/fablebook/canon/frontmatter_test.exs`.

## Warnings

### WR-01: Scheme `default` is not validated against the declared schemes

**File:** `lib/fablebook/canon/scheme.ex:109-117`
**Severity:** Warning
**Issue:** `check_default/2` only requires `default` to be a binary. A manifest with `"default": "banana"` loads successfully (probe confirmed: `Scheme.load/2` returned `{:ok, %{default: "banana", ...}}`). `bin/verify_canon --check-canon`'s `scheme_check/1` (`bin/verify_canon:146-170`) also never checks `default`.
**Failure scenario:** A typo in `default` passes the canon build; a Phase 29 consumer selecting `scheme.default` (the declared initial scheme) gets an unknown scheme at runtime, or a consumer that assumes `default` is one of the two schemes misbehaves.
**Fix:** After `check_names/2`, require `decoded["default"] in ["light", "dark"]` (or `Map.has_key?(schemes, decoded["default"])`) and return `:canon_invalid` with a fix naming the valid schemes. Assert `default` in `scheme_test.exs` and in the host `canon_test.exs`.

### WR-02: Alias tokens bypass `$type` validation and resolved-type checks

**File:** `lib/fablebook/canon/tokens.ex:290-295` (`token_value/4`), `lib/fablebook/canon/tokens.ex:86-89` (`resolved_token/3`)
**Severity:** Warning
**Issue:** `token_value/4` returns `{:ok, value}` for any alias string without calling `normalize_value/4`, and `resolved_token/3` keeps the alias token's declared `type` while storing the target's value. An alias token with `$type: "hologram"` loads without error, and a `$type: "color"` alias to a number token resolves to `resolved: 1` with `type: "color"` (both probes confirmed). `Scheme.check_type/7` then accepts the token as a color role and `Scheme.resolved_value/1` exposes the number as the role value.
**Failure scenario:** A typo'd `$type` or an alias pointed at the wrong target silently produces a wrong-typed token or scheme role instead of `:invalid_token_set`; a Phase 29 CSS conformance pass would then read a number where it expects a color map.
**Fix:** Validate the declared `type` against `@types` before the alias shortcut (return `:invalid_token_set` with the path and a fix), and after resolution verify the resolved value's shape/type matches the declared type (or that the target's type is compatible). Add tests for an unknown `$type` on an alias and a color alias to a non-color token.

### WR-03: Resolver fail-closed only inspects the brand token directory

**File:** `lib/fablebook/canon/scheme.ex:53-65` (`reject_resolver/1`), `lib/fablebook/canon.ex:44-53` (token files and `scheme_path`)
**Severity:** Warning
**Issue:** `reject_resolver/1` globs `Path.dirname(scheme_path)`, which is always `brand/tokens` (`scheme_path = Path.join([brand_root, "tokens", "scheme.json"])`). A `*.resolver.json` under `product/tokens/` (or at the design root) is never checked, and `Tokens.load/2` only reads `*.tokens.json`, so the resolver is silently ignored. This contradicts the documented "a present `*.resolver.json` fails closed" and "never silently ignored" rules.
**Failure scenario:** An author adds a product resolver expecting it to define roles; the loader ignores it and resolves the brand `scheme.json` instead, with no error and no warning.
**Fix:** Check both token roots (and the design root) for `*.resolver.json` in `Canon.load/1` before loading tokens and the scheme, and fail with the documented fix ("Strict DTCG resolver support is deferred; use scheme.json"). Add a product-resolver test.

### WR-04: `product/waivers.json` is excluded from catalog membership digests

**File:** `lib/fablebook/canon.ex:66-72` (digests), `lib/fablebook/canon.ex:248-261` (`load_waivers/1`)
**Severity:** Warning
**Issue:** `digests` includes every Markdown entry, every token file, `scheme.json` and `provenance.json`, but not `product/waivers.json`; `load_waivers/1` returns only the waiver map. Probe: `Canon.load/1` for the fixture canon returns a digest map with no `…/product/waivers.json` key. The phase context says membership includes content digests of the canon files, and `waivers.json` is a canon file.
**Failure scenario:** A canon edit that changes build validity (for example adding or removing the `typography.heading` waiver while the product token override remains) does not change `Catalog.membership/1`; an open catalog is not refreshed from membership for that edit. The host reload path surfaces an invalid candidate as a compiler diagnostic, so the practical impact is limited, but the membership contract is incomplete.
**Fix:** Have `load_waivers/1` return `{waivers, digest_or_nil}` and merge the `waivers.json` digest into `digests` (when present) so a waiver edit changes membership. Add a membership test that edits `product/waivers.json`.

### WR-05: Board `aria-label` hardcodes the row count

**File:** `hosts/operator/storybook/dispatch_board.ex:47`
**Severity:** Warning
**Issue:** The component takes `rows` as an attr but the grid label is the literal `aria-label="Dispatch board, 5 shipments"`. The component is host-owned and reusable; Phase 28's empty/loading/error Scenarios use the same component, and any caller with a different row count announces the wrong count.
**Failure scenario:** An empty board renders `aria-label="Dispatch board, 5 shipments"` with zero rows, misinforming assistive technology.
**Fix:** Compute the count, e.g. `aria-label={"Dispatch board, #{length(@rows)} shipments"}` with singular/plural handling, or pass the label in as an attr from the Story.

## Info

### IN-01: Contrast check accepts a token set missing one of the eight pairs

**File:** `lib/fablebook/canon/contrast.ex:83-92` (`build_report/2`)
**Severity:** Info
**Issue:** `build_report/2` iterates the pairs present in the token set; a set with seven pairs passes. The host test and `bin/verify_canon` assert eight, but `Canon.load/1` and the public `Contrast.check/1` do not.
**Failure scenario:** A future token edit deleting a pair loads cleanly; only the host test and verifier catch it, so a library consumer sees a seven-pair report.
**Fix:** Iterate `Map.keys(@minimums)` and fail `:canon_invalid` naming any missing pair.

### IN-02: Token depth cap is off by one; tokens are not depth-checked

**File:** `lib/fablebook/canon/tokens.ex:319-330` (`check_depth/2`), `lib/fablebook/canon/tokens.ex:191-206` (`walk/6`, `token/6`)
**Severity:** Info
**Issue:** `check_depth/2` is called only for groups. A token at path depth 33 (32 groups plus the token) loads, while 33 groups fails (probe: 32 groups -> token depth 33 accepted). The documented cap is 32.
**Failure scenario:** A deeply nested token bypasses the DoS cap by one level.
**Fix:** Call `check_depth/2` in `token/6` as well (or check `length(path) + 1` for tokens) and add a boundary test.

### IN-03: Missing scheme file reports "not a JSON object"

**File:** `lib/fablebook/canon/scheme.ex:67-82` (`read/1`)
**Severity:** Info
**Issue:** `read/1` maps every non-`%Error{}` failure, including `:enoent` from `File.read/1`, to "Scheme file is not a JSON object", so a missing `scheme.json` gives a misleading fix instead of "add scheme.json".
**Failure scenario:** An author deletes `scheme.json` and gets a JSON-syntax error instead of the missing-file guidance.
**Fix:** Match `{:error, :enoent}` and return a "Scheme file is missing" error with the path and fix; keep the JSON error for decode failures.

### IN-04: CRLF documents fail on the delimiter check despite `strip_cr/1`

**File:** `lib/fablebook/canon/frontmatter.ex:43-57` (`split_document/2`, `closing/4`, `strip_cr/1`)
**Severity:** Info
**Issue:** `split_document/2` matches the literal `"---"` lines before `strip_cr/1` is applied, so a CRLF file (`---\r\n…`) fails with "Start the file with a '---' line." The content-line CR stripping is therefore unreachable for CRLF documents (probe confirmed).
**Failure scenario:** A Windows-authored canon file fails with a misleading fix.
**Fix:** Strip `\r` from the opening/closing lines before matching, or normalize `\r\n` to `\n` up front; add a CRLF test.

### IN-05: Token file size cap is checked after the full read

**File:** `lib/fablebook/canon/tokens.ex:113-133` (`read_file/1`)
**Severity:** Info
**Issue:** `read_file/1` calls `File.read/1` first and checks `byte_size/1` after, so a huge token file is fully allocated before rejection. `Canon.read_regular/1` uses `File.lstat/1` before reading; the token reader does not.
**Failure scenario:** A large checked-in token file causes an unbounded read before the 1 MiB cap applies.
**Fix:** `File.lstat/1` the path and reject `size > @max_file_bytes` before `File.read/1`, matching `Canon.read_regular/1`.

### IN-06: Dotfiles in the canon/font surfaces fail the allowlist guards on macOS

**File:** `test/contract/canon_source_test.exs:169-173` (`regular_files/1`), `hosts/operator/test/canon_test.exs:169-176`
**Severity:** Info
**Issue:** `regular_files/1` uses `Path.wildcard(match_dot: true)` and the host font test uses `File.ls!/1`; the allowlists do not include hidden files, so a macOS `.DS_Store` under `hosts/operator/design/` or `fonts/logistify/` fails the contract/host guard with "not an allowlisted type".
**Failure scenario:** A local `mix ci`/`bin/verify_operator_host` run fails after Finder touches the directory, even though the checked-in tree is clean.
**Fix:** Ignore dotfiles (or `.DS_Store`) in `regular_files/1` and the font allowlist, or add the ignored names to an explicit ignore set.

---

_Reviewed: 2026-12-20T19:20:00Z_
_Reviewer: Claude (gsd-code-reviewer)_
_Depth: standard_
