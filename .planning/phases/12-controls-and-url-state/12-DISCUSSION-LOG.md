# Phase 12: Controls and URL State - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-12-04
**Phase:** 12-Controls and URL State
**Areas discussed:** URL history, Invalid typed input, Oversized or malformed URL overrides

---

## URL history

### Text control history

| Option | Description | Selected |
|--------|-------------|----------|
| Group typing into one Back step | Update Canvas and URL while typing, but group a rapid typing burst into one browser history step; discrete control changes can have their own step. | ✓ |
| Make each typed value a separate step | Every accepted text value becomes an individual Back entry. | |
| Commit on blur or Enter | Keep intermediate text edits out of URL history until the field is committed. | |

**User's choice:** “Ohh yeah, follow your recommendations please.”
**Notes:** The recommended live update and grouped-typing behavior was accepted.

### Restore scenario history

| Option | Description | Selected |
|--------|-------------|----------|
| Yes, Back should recover the overrides | Restore scenario creates a new history entry, so Back can return to the edited URL state. | ✓ |
| No, replace the current history entry | Restore clears the current URL state without preserving the edited state in history. | |

**User's choice:** “follow ur recs”
**Notes:** Restore scenario is a distinct view change and gets its own Back step.

---

## Invalid typed input

| Option | Description | Selected |
|--------|-------------|----------|
| Keep the text and show an inline error | Preserve what the author typed; keep Canvas and URL at the last valid value until correction. | ✓ |
| Restore the last valid value and show an error | Replace the entered value with the previous valid value after reporting the error. | |

**User's choice:** “Keep the text and show an inline error (recommended)”
**Notes:** The accepted behavior is visible correction feedback without changing the last valid render or URL.

---

## Oversized or malformed URL overrides

| Option | Description | Selected |
|--------|-------------|----------|
| Keep the Scenario open and reject all overrides | Render the base Scenario, reject the entire invalid `o` payload, and show a typed error with a clear/restore action. | ✓ |
| Show the whole URL as unavailable | Replace the selected Scenario view with the safe unavailable state. | |

**User's choice:** “Keep the Scenario open and reject all overrides (recommended)”
**Notes:** Reject atomically; never partially apply malformed or oversized overrides.

---

## Discussion routing

The owner selected all three areas and accepted moving to phase context after they were resolved.

## the agent's Discretion

Use conventional accessible LiveView control and validation patterns, the existing closed error set, and current dependencies while preserving the recorded behavior and security boundaries.

## Deferred Ideas

None.
