---
id: INT-20261209-06
date: 2026-12-09
source: Owner answers to three AskUserQuestion prompts during /gsd-autonomous Phase 22 plan-check
captured_by: Claude
context: The plan checker found three departures needing owner sign-off. Options and recommendations were shown in the prompts.
---

# Phase 22 plan-check decisions

> Roadmap criterion 2 says a LiveComponent crash in handle_event shows a typed error panel... How should I plan it? → "Prove isolation only (Recommended)"

Crashed canvas dies; workbench and sibling canvases stay alive; a fresh mount renders. The typed panel appears for render-time failures only. This lowers success criterion 2 as written for the LiveComponent-crash clause only (ADR 0005 forbids remembering a crash). OPEN-QUESTIONS Q45 is resolved by this entry.

> Contract tests land in a separate PR... Keep new pin files beside lib changes? → "Allow new pin files with lib (Recommended)"

New (added) contract files may share a PR with `lib/**` per ADR 0021; no existing contract test is edited in a lib PR. This amends the CONTEXT delivery ordering and the literal wording of success criterion 5 accordingly.

> CTAIN-06 names 'the security guide' but none exists. → "Defer the guide clause (Recommended)"

Fix SEC-03 and ADR 0003 now; the security-guide clause is deferred and recorded as not met, never `pass`.

This entry grants no release, tag, publish or deployment authority.
