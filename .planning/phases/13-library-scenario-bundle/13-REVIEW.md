---
phase: 13-library-scenario-bundle
reviewed: 2026-12-05T00:00:00Z
depth: deep
files_reviewed: 25
files_reviewed_list:
  - lib/fablebook/bundle.ex
  - lib/fablebook/bundle/bounded.ex
  - lib/fablebook/bundle/builder.ex
  - lib/fablebook/bundle/contract.ex
  - lib/fablebook/bundle/entities.ex
  - lib/fablebook/bundle/json.ex
  - lib/fablebook/bundle/markdown.ex
  - lib/fablebook/bundle/markup.ex
  - lib/fablebook/bundle/publish.ex
  - lib/fablebook/bundle/redact.ex
  - lib/fablebook/bundle/selector.ex
  - lib/fablebook/catalog.ex
  - lib/fablebook/html/tokenizer.ex
  - lib/mix/tasks/fablebook.bundle.ex
  - hosts/operator/storybook/operator_bundle.ex
  - hosts/operator/storybook/operator_book.ex
  - hosts/operator/test/generic_bundle_test.exs
  - test/fablebook/bundle/task_test.exs
  - test/fablebook/bundle/publish_test.exs
  - test/support/fablebook/bundle_fixtures.ex
  - test/support/fablebook/secret_samples.ex
  - .credo.exs
  - .github/workflows/ci.yml
  - bin/verify_root_dependency_boundary
  - mix.exs
findings:
  critical: 2
  warning: 6
  info: 6
  total: 14
  necessity: 0
status: issues_found
---

# Phase 13: Code Review Report

**Reviewed:** 2026-12-05
**Depth:** deep
**Files Reviewed:** 25
**Status:** issues_found

## Summary

I traced the call chain task -> Selector -> Catalog -> Builder -> Bounded render -> Markup/Tokenizer -> Redact (Layer A, hook, Layer B) -> Publish. The tokenizer, the allowlist sanitizer and Publish containment are solid. They fail closed, create no atoms from input, and keep a stage-then-rename publish with an lstat chain. I found no way for a symlink or `..` path to escape the root without a race.

The redaction layer is the weak point, and redaction is the point of SEC-04. I confirmed the following by running `Redact`/`Markup` directly with `MIX_ENV=test mix run --no-start`:

- Several common secret shapes pass Layer A untouched.
- Layer B (`verify`) shares the same blind spots, so it does not backstop them.
- The `redact:` hook sees entity-encoded text, so hook rules can be bypassed by ordinary HTML escaping.
- Two hardcoded rules over-redact legitimate content, which violates the context's own "route hrefs" negative control.

Property tests in `secret_samples.ex` only exercise shapes the rules were written for, which is why none of this is caught.

## Critical Issues

### CR-01: Layer A and Layer B miss common secret shapes (Basic auth, `secret_key_base`, JSON `access_token`, `x-api-key`, AWS secret key)

**File:** `lib/fablebook/bundle/redact.ex:30,54-63`
**Issue:** Probe results with the current rules (input -> output):

- `Authorization: Basic dXNlcjpwYXNzd29yZA==` -> `Authorization: [redacted:secret] dXNlcjpwYXNzd29yZA==`. The `authorization` assignment rule consumes the word `Basic`, not the credential, so the base64 `user:password` survives.
- `Authorization: Bearer abcdefghijklmnop` (no digit in the token) -> `Authorization: [redacted:secret] abcdefghijklmnop`. The Bearer rule needs a digit in its lookahead, and the secret rule then eats `Bearer`.
- `SECRET_KEY_BASE=...` and `AWS_SECRET_ACCESS_KEY=wJalr...` pass through unchanged. `@secret_keys` only matches when the keyword is immediately followed by the quote and `[:=]`, so `secret_key_base`, `secret_access_key` and `access_key` never match. These are the Phoenix and AWS secrets a host is most likely to render.
- `{"access_token":"abc123def456ghi789"}`, `token: abc123...` and `x-api-key=zzz` / `api-key: abcdef12` are not redacted. The hyphenated form is missing, and `token` is only handled as a URL query parameter.

Layer B (`verify`/`first_hit`) reuses the same rules, so it returns `:ok` for all of them and both files are written. The context promises "Bearer and password|secret|api_key|authorization|cookie assignments" and "secret-like" coverage, but a leaked Basic credential is a plain SEC-04 failure.
**Fix:** Extend the assignment rule to cover the real shapes:
```elixir
@secret_keys ~w(password passwd secret secret_key secret_key_base secret_access_key access_key
  api_key api-key apikey x-api-key authorization cookie private_key client_secret
  access_token refresh_token id_token auth_token token)
```
Allow `[_-]` in the key-name prefix and suffix. For `authorization`, skip the scheme word and redact the credential that follows it, using a dedicated `:keep` rule of the form `authorization\s*[:=]\s*(?:basic|bearer|digest|token)\s+<cred>`. Drop the digit requirement for Bearer when the value follows an `authorization` key. Add property samples for each shape to `secret_samples.ex`, since the current generators only produce shapes the rules already match.

### CR-02: Named-entity gaps let secrets bypass Layer A and Layer B

**File:** `lib/fablebook/bundle/entities.ex:4-17`, `lib/fablebook/bundle/redact.ex:122,283-288`
**Issue:** `Entities.decode` only knows 12 named entities. `reveal/3` (Layer A) and `first_hit/2` (Layer B) both depend on it to see through encoding. Anything else is left as `&name;`, so these pass unredacted:

- `password&equals;hunter2hunter2`
- `10&period;0&period;0&period;5`
- `sk&lowbar;live&lowbar;abcdefghijklmnopqrstuvwxyz`
- `c:&bsol;Users&bsol;jon`

`Redact.verify(ctx, ["password&equals;hunter2hunter2", "10&period;0&period;0&period;5"])` returns `:ok`, so the final scan fails open. Markup that is hand-written, host-supplied or `raw/1` content can carry these. Secrets and paths that contain `&` or `'` are handled, because the numeric references HEEx emits are covered. The failure is any entity beyond the 12 listed.

The same code has a side effect. When a text node contains one secret and an unknown named entity, `reveal` decodes it, finds a change, and re-escapes `&` as `&amp;`. The output is `&amp;bsol;`, which is double-escaped and changes what the markup means.
**Fix:** Fail closed in `Layer B`. If the artifact contains any `&[A-Za-z][A-Za-z0-9]*;` reference that `Entities` cannot decode, treat it as a verify failure or refuse to publish. Alternatively, vendor the HTML5 named-entity table for the punctuation and ASCII-range entities, or reject unknown named references in `Tokenizer`/`Markup` the way unsupported constructs are already rejected. In `reveal`, only re-escape the characters that were originally decoded, so unknown references keep their original form.

## Warnings

### WR-01: Redact hook receives entity-encoded values, so hook rules are bypassed by ordinary escaping

**File:** `lib/fablebook/bundle/redact.ex:120-123`, `lib/fablebook/bundle/markup.ex:210-226`
**Issue:** `transform/1` calls `leaf(ctx, reveal(ctx, value, kind), meta)`. `reveal` returns the original raw string whenever the built-ins find nothing, and the hook is given that raw string. HEEx escapes `& < > " '` before this point, so a host value `O'Brien`, `AT&T` or `a "quoted" name` reaches the hook as `O&#39;Brien`, `AT&amp;T` or `&quot;...`. `Fablebook.Bundle` documents the hook argument as a plain `String.t()`. A hook that redacts customer names, internal hostnames or tenant ids by exact match silently misses every value containing an escaped character. Layer B cannot catch it, because it knows nothing about hook rules.
**Fix:** Decode before the hook and re-escape after, in `transform/1`:
```elixir
fn value, %{kind: kind} = meta ->
  decoded = Entities.decode(value)
  with {:ok, out} <- leaf(ctx, decoded, meta), do: {:ok, Entities.escape(out, kind)}
end
```
Handle the "unchanged" case so unknown references are not double-escaped (see CR-02).

### WR-02: Over-redaction contradicts the stated negative controls and varies by machine

**File:** `lib/fablebook/bundle/redact.ex:21-24,38-39,209-243`
**Issue:**

1. Route hrefs. `<a href="/home">`, `/root`, `/sys/settings` and `/lib` are each replaced by `[redacted:path]` (confirmed by probe), because `@os_roots` matches any path segment that starts with an OS directory name. `/home` and `/root` are very common routes. This contradicts the CONTEXT negative control "route hrefs". A bundle exists to show an LLM what the UI links to.
2. `USER`/`LOGNAME`/`HOSTNAME` values of 4 bytes or more are replaced as substrings everywhere. With `USER=root` (the default in Docker/CI), `<div class=root>the root cause</div>` becomes `class=[redacted:env] ... the [redacted:env] cause`. Values such as `admin`, `test`, `demo` or `user` do the same. Any secret-named variable (names containing `SESSION`, `AUTH`, `KEY`) whose value is a plain word of 8 or more characters has the same effect.
3. The substring check against `marker_text` only protects against the marker words, not against ordinary text.

The result is that identical Scenarios produce different bundle bytes on different machines. This weakens the "byte-identical" guarantee across machines, though not across reruns on one machine. It also corrupts content.
**Fix:**

- Restrict the OS-root path rule to absolute paths with at least two segments, or exclude anything inside an `href`/`src` URL attribute.
- Match identity env values on word boundaries (`(?<![A-Za-z0-9])value(?![A-Za-z0-9])`).
- Raise the identity-value minimum, or skip values that are common words.

### WR-03: The hook never sees error messages, and `:detail` is declared but unused

**File:** `lib/fablebook/bundle/redact.ex:16,144-153`, `lib/fablebook/bundle.ex:50-54`, `lib/mix/tasks/fablebook.bundle.ex:140-143`
**Issue:** `@kinds` and the `Fablebook.Bundle` docs say the hook is invoked with `kind: :detail` for the error-detail carrier. `Redact.error/2` calls only the built-in `string/2`; it never calls the hook. An error returned by a host's `enrich/1` (`{:error, %Error{message: ...}}`) is passed through `Redact.error` and printed by `fail!(message)` with only built-in redaction. Host-specific secrets that only the hook knows about therefore reach the console and CI logs.
**Fix:** Run `leaf/3` with `kind: :detail` on `message` and on every detail string in `Redact.error/2`. Fail to a generic message if the hook errors. Alternatively, remove `:detail` from `@kinds` and the docs, and state that the hook does not cover error output.

### WR-04: Encrypted PEM blocks leak their body

**File:** `lib/fablebook/bundle/redact.ex:64-65`
**Issue:** The PEM rule's body class is `[A-Za-z0-9+/=\s]*`. A legacy encrypted key has headers (`Proc-Type: 4,ENCRYPTED`, `DEK-Info: ...`). The class stops at the `-` in `Proc-Type`. Confirmed by probe: the output is `[redacted:secret]-Type: 4,ENCRYPTED\nDEK-Info: ...\nMIIEowIBAAKCAQEA...-----END RSA PRIVATE KEY-----`, so the key body stays in the bundle.
**Fix:** Match lazily up to the END marker, or to a size cap, instead of using a character class, for example `-----BEGIN [A-Z ]{1,40}-----(?s:.{0,16384}?)(?:-----END [A-Z ]{1,40}-----|\z)`.

### WR-05: Default destination is keyed only by scenario id

**File:** `lib/mix/tasks/fablebook.bundle.ex:41,109-110`
**Issue:** The default destination is `_build/fablebook/bundles/<scenario-id>`. Two stories or Books that use the same Scenario id (for example `default` or `empty`) share a destination. The second run is refused as a "conflict with an existing bundle" with no explanation, and the only escape is `--out`. Scenario ids are only unique within a Story (`Catalog.resolve/4`).
**Fix:** Use the whole selector path as the destination: `Path.join([@default_out, book, story, scenario])`. The ids come from the compiled catalog, and `Publish.resolve` already rejects `..`. This is a locked path decision in CONTEXT, so record it as an owner-visible change if it is adopted.

### WR-06: `scenario_source.file` is relative to a project root derived from the output root

**File:** `lib/mix/tasks/fablebook.bundle.ex:61`, `lib/fablebook/catalog.ex:280-290`
**Issue:** `project_root: Publish.chain_start(cwd, root)` is the shared ancestor of the working directory and the output root, not the project root. For the operator host this is the repo root, which is deliberate. For a Book whose `root/0` is elsewhere (for example `/tmp/out`), the ancestor is `/`, so `file` becomes `Users/jon/projects/app/lib/x.ex`. That has no leading slash, so the cwd literal and the path regexes do not match, and the home directory name reaches `bundle.json`. A root above the project also adds parent directory names. The same Scenario produces a different `scenario_source.file` depending on the Book's `root/0`, which breaks reproducibility.
**Fix:** Pass the Mix project directory (`File.cwd!()` or `Path.dirname(Mix.Project.project_file())`) as `project_root` and treat a source outside it as `:evidence_missing`. Keep the common-ancestor logic only inside `Publish`.

## Info

### IN-01: Residual TOCTOU window in Publish

**File:** `lib/fablebook/bundle/publish.ex:78-90,308-315`
**Issue:** The chain is re-inspected before `create_stage` and again before `rename`. A local attacker who can write inside the project can still swap a directory component for a symlink between `chain_ok` and `File.rename`/`File.mkdir`, because the operations use paths rather than directory file descriptors. Staging and exclusive writes keep this to a single window and a single rename. Rename onto an existing empty directory also succeeds silently if one appears after the `lstat`. This is likely acceptable for a developer-only task; document the assumption.
**Fix:** State in the module doc that containment assumes no concurrent hostile writer in the output tree.

### IN-02: `root/0` is not validated against anything

**File:** `lib/mix/tasks/fablebook.bundle.ex:118-120`
**Issue:** A Book's `root/0` may return `/` or a non-binary value. A `/` root makes `--out /anywhere` a valid destination, and a non-binary value raises inside `Path.expand` with a raw stacktrace. The Book is host code, so this is not an escalation, but the task docs describe `root` as an approved boundary.
**Fix:** Require an absolute binary that is not `/` and is not an ancestor of `$HOME`. Otherwise `fail!("Book root is invalid")`.

### IN-03: Misleading error when `_build` (or another chain component) is a symlink

**File:** `lib/fablebook/bundle/publish.ex:196-206,45`
**Issue:** `_build` is often a symlink (mounted cache volumes, `MIX_BUILD_PATH` setups). The default destination is then rejected with "outside the approved bundle directory", which hides the real cause.
**Fix:** Return a distinct message such as "Output path contains a symlink", with no path in it.

### IN-04: `Redact.guarded` reports any failure in a hooked run as a hook failure

**File:** `lib/fablebook/bundle/redact.ex:159-164`
**Issue:** With a hook set, `Bounded.run` wraps the whole sanitize/redact function. A bug or timeout anywhere in `Markup`, `Tokenizer` or the walk is returned as `:invalid_scenario "The redact hook failed"`. Without a hook the same bug raises into `Builder`'s rescue and is reported as `:render_failed`. The error is inconsistent and sends the host author to debug the wrong code.
**Fix:** Have `guarded` return the original `{:error, reason}`, and let the caller map `:timeout` and exits per stage. Raise `hook_error` only from `run_hook`.

### IN-05: Allowlist rejects whole bundles for one disallowed tag, without naming it

**File:** `lib/fablebook/bundle/markup.ex:15-20,99-115`
**Issue:** `form`, `textarea`, `time`, `details`, `summary` and others are absent from `@generic_tags`. One occurrence turns the whole run into "Rendered markup contains unsupported content", and the tag is not named. Because `form` is excluded, the hidden `_csrf_token` input is never reachable. The probe showed `<input name="_csrf_token" value="...">` outside a form is not redacted, and its value is not covered by the `_csrf_token=` assignment rule, which only matches `name=value` inside one string. Every `<.form>` Scenario cannot be bundled.
**Fix:** Name the tag in `details` (`%{reason: :tag_not_allowed, tag: name}`) and add the missing safe tags. If `input[name*=csrf]` stays allowed, drop its `value`.

### IN-06: Test coverage gaps hide the findings above

**File:** `test/support/fablebook/secret_samples.ex:44-79`
**Issue:** The property generators produce only shapes the rules were written for. There are no samples for Basic auth, `secret_key_base`, `access_token` in JSON, hyphenated header names, entity-encoded secrets beyond numeric references, encrypted PEM headers, or route hrefs such as `/home` that must survive. `task_test.exs` also asserts that bad selectors "name the selector", but `Selector` messages never include the input. Hosts, meaning hostnames and IPv6, are only covered by the `HOSTNAME` env value and the IPv4 rule. A bundle can contain `db.internal.example.com` or `fe80::...`.
**Fix:** Add each probe above as a failing property or example before changing the rules. Add negative controls for `/home`, `/root` and `class=root` under `USER=root`.

---

_Reviewed: 2026-12-05_
_Reviewer: Claude (gsd-code-reviewer)_
_Depth: deep_
