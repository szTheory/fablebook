# Phase 13: Library Scenario Bundle - Discussion Log

> Audit trail for humans. Downstream agents read CONTEXT.md, not this file.

**Date:** 2026-12-04
**Mode:** Autonomous smart discuss, with the owner's standing fan-out-then-auto-follow preference (INT-20261028-17): three read-only research lenses (tokenizer and sanitizer, redaction and containment, library architecture), then one coherent set of recommendations adopted without per-question prompts. No owner-only call arose: Q20 and the ADR 0018 amendment were already approved in INT-20261204-09.

## Areas and outcomes

| Area | Outcome | Basis |
|------|---------|-------|
| Tokenizer and sanitizer | Strict fail-closed binary tokenizer; policy in a separate module; v0.8 golden byte parity; `lazy_html` as a root test-only oracle with ADR 0030 | Tokenizer lens; WHATWG tokenization spec scope cut |
| Redaction and containment | Redact structured data, then verify serialized output; closed marker `[redacted:<rule>]`; MFA `redact:` hook on the Book; parameterized containment root | Redaction lens; gitleaks public rules |
| Library architecture | One new behaviour plus the Mix task as public modules (9 of 25); host keeps the Logistify layer; generic Contract from `ComponentInfo`; prod-exclusion by `if Mix.env() != :prod` | Architecture lens; Q24(b) |
| Delivery sequencing | Test-only definition PR first, then implementation PR with only new test files (ADR 0021) | Architecture lens |

## Decided autonomously

[auto] [Library architecture] — Q: "Internal module names and file layout" → Selected: "moduledoc-false modules under lib/fablebook/bundle/" (reversible technical — decided autonomously: internal rename is a local refactor)
[auto] [Library architecture] — Q: "How the task starts the app" → Selected: "@requirements app.config plus an early telemetry probe" (reversible technical — decided autonomously: one-line change)
[auto] [Tokenizer] — Q: "Depth and token limits" → Selected: "131_072 bytes, depth 64, token cap proportional to bytes" (reversible technical — decided autonomously: constants)
[auto] [Redaction] — Q: "Exact regexes and env-name heuristic" → Selected: "gitleaks-derived shapes, no entropy rule" (reversible technical — decided autonomously: additive rules pinned by negative controls)
[auto] [Containment] — Q: "Default --out location" → Selected: "_build/fablebook/bundles/<scenario-id>" (reversible technical — decided autonomously: no stored data depends on it)
[auto] [Testing] — Q: "Property run counts" → Selected: "100 per PR, heavier weekly" (reversible technical — decided autonomously: test configuration)

## Clarification recorded

SEC-04's "existing destinations are refused" is narrowed to non-identical existing destinations, because LLM-02 requires byte-identical reruns and the v0.8 identical-rerun no-op must keep working. REQUIREMENTS.md is updated to say so.
