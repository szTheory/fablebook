---
id: INT-20261209-03
date: 2026-12-09
source: Direct owner answer to an AskUserQuestion in the Fablebook /gsd-autonomous v0.15 conversation
captured_by: Claude
context: Phase 21 plan 02 needed to measure the time to first failure of the new lint job with a deliberate Credo error and a deliberate format error. The local pre-push hook runs the same Credo check as the lint job, so a deliberate-error probe head could not be pushed, and a push with `--no-verify` was denied until the owner answered.
---

# Allow --no-verify on throwaway lint probe branches

> "Allow --no-verify on throwaway probe branches (Recommended)"

Scope of the authorization: only throwaway probe branches named `ci/21-lint-ttf-probe-*`, pushed to measure the lint job's time to first failure, and never merged. It does not lift the pre-push hook for any other branch, does not authorize merging a probe, and does not authorize a release, tag, publish or deployment.
