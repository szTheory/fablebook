---
quick_id: 261205-cph
description: Apply INT-20261205-01 to mix fablebook.bundle
requirements: []
---

# Quick task 261205-cph: default destination by book/story/scenario, wider allowlist, named rejected tag

Owner decision: INT-20261205-01 (Q38, Q39 resolved; "follow your recommendations").

## Task 1: default destination keyed by Book, Story and Scenario (Q39)

- `lib/mix/tasks/fablebook.bundle.ex`: the default `--out` becomes `_build/fablebook/bundles/<book>/<story>/<scenario>` using `resolved.ids["book"]`, `["story"]` and `["scenario"]` (the Story id may contain `/`; it is a catalog id and `Publish.resolve` already rejects `..`, symlinks and escapes). Update `destination!/4` and its caller, the task `@moduledoc`/docs and any `hosts/operator/README.md` wording that shows the default.
- Tests (new or in `test/fablebook/bundle/task_test.exs` and `publish_test.exs`; do NOT touch `test/contract/**`): two Scenarios with the same Scenario id in different Stories write to different default directories and neither conflicts; the default path for the existing fixture selector is `<book>/<story>/<scenario>`; a rerun is still an identical no-op; explicit `--out` behaviour is unchanged.

## Task 2: widen the generic allowlist

- `lib/fablebook/bundle/markup.ex`: add `form textarea details summary time` to `@generic_tags`; add `open rows cols datetime` to `@generic_attributes`. `action`, `formaction`, `method`, `xlink:href` and every unlisted attribute stay dropped (test: `<form action="javascript:x">` loses `action`). Hidden csrf/token inputs inside a form keep value redaction (existing Layer A rule) and Layer B must still pass.
- Tests in `test/fablebook/bundle/markup_test.exs` (mutant-named rows like the existing ones): each new tag is kept, `action`/`formaction`/`method` are dropped, `<form><input type="hidden" name="_csrf_token" value="SECRET"></form>` through the full Builder/Redact path leaves no `SECRET`; Markup mutation floor must stay 100.

## Task 3: name the rejected tag in the task error (IN-05)

- The task prints only `error.message` today. When `Error.details` has `reason: :tag_not_allowed` and a `tag` matching `~r/^[a-z][a-z0-9-]*$/` (a tag name only, never markup content), append it to the message the task prints, e.g. `Rendered markup contains unsupported content (tag: video)`. Do it where the task builds the failure message (after `Redact.error`, which already ran the hook over the details), keep the stored `Error` unchanged, and never print attribute values or text. Add a task test with a Scenario that renders a disallowed tag (e.g. `video`) and assert the tag name appears and no markup content does.

## Constraints

ADR 0004 (no atoms from input), ADR 0021 (no `test/contract/**` edits in this change), no new dependency, no comments restating code, idiomatic Elixir, goldens `hosts/operator/test/fixtures/bundles/*` and `failed_shipment.md` unchanged and passing. Mutation floors must hold: Markup 100, Redact 100, Tokenizer 100, Publish 82 (run `MIX_ENV=test elixir test/mutation_floor.exs` ALONE with nothing else running; about 15 minutes). Verify: `mix format --check-formatted`, `mix compile --warnings-as-errors`, `mix credo --strict`, `mix dialyzer`, full `mix test`, operator host tests (`cd hosts/operator && mix test test/bundle_test.exs test/operator_host_test.exs test/controls_security_test.exs test/generic_bundle_test.exs --warnings-as-errors`), and `mix docs --warnings-as-errors` if docs changed. Commit atomically per task with `fix(quick-261205-cph): ...` messages ending with `Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>`. Do not push or open PRs.
