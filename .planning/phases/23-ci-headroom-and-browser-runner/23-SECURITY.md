---
phase: "23"
slug: "ci-headroom-and-browser-runner"
status: verified
threats_open: 0
asvs_level: 1
created: "2026-12-19"
---

# Phase 23 — Security

> Per-phase security contract: threat register, accepted risks, and audit trail.

---

## Trust Boundaries

| Boundary | Description | Data Crossing |
|----------|-------------|---------------|
| CI workflow to shell scripts | Step bodies moved from `ci.yml` into `bin/` scripts run on the hosted runner | Lane argument, partition env, no secrets |
| Local checkout to GitHub | Push, PR text, run logs and evidence leave the machine | Commit and PR text, run logs |
| Registries to dev machine | The spike installed `phoenix_test_playwright`, `playwright_ex` and npm `playwright` (spike-only, reverted) | Package bytes, registry metadata |
| Browser to local host app | A real Chromium opened the loopback dev endpoint | Canvas HTML, CSP headers |
| Local artifacts to git | Evidence logs, patches and notes are committed | Scrubbed logs and metadata |
| Evidence to decision | The ADR reports what the ledger and logs show | Verdicts, versions, CSP text |

---

## Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation | Status |
|-----------|----------|-----------|----------|-------------|------------|--------|
| T-23-01 | Tampering | `bin/verify_ci_hosts` | high | mitigate | Dispatcher fails closed: unset `MIX_TEST_PARTITION` exits 1, unknown partition or lane exits 2, `FABLEBOOK_CI_HOSTS_DRY_RUN` accepts only `1` and refuses under `CI`/`GITHUB_ACTIONS`. The explicit no-op set is core 1/4 and floor 1/2/4; dry-run counts prove core 1/2/3/4 = 0/1/7/0 and floor 1/2/3/4 = 0/0/5/0; hosted step logs confirm the moved checks ran. Review findings WR-01 and WR-02 fixed in PR #170 and pinned by `test/contract/ci_scripts_test.exs` | closed |
| T-23-02 | Tampering | `ci.yml` line trims | medium | mitigate | Before/after equality of job ids and counts of `uses:`, `timeout-minutes:`, `needs:`, `runs-on:`; the four pinned contract files pass unchanged (265 passed, 1 excluded) | closed |
| T-23-03 | Elevation of Privilege | scripts and workflow | low | accept | No new permissions, secrets or `${{ }}` interpolation into `run:`; scripts take only the lane argument and existing job env; zizmor and actionlint still scan the edited file | closed |
| T-23-04 | Tampering | squash merge | high | mitigate | `gh pr merge --squash --match-head-commit <reviewed SHA>` only after `ci-gate` succeeded on that exact head; no `--admin`, no protection or queue bypass | closed |
| T-23-05 | Information Disclosure | PR body, evidence and pasted logs | medium | mitigate | `~/` for home paths, no email addresses; `grep` over evidence and PR bodies returns 0 | closed |
| T-23-SC | Tampering | npm/Hex installs (`phoenix_test_playwright`, `playwright_ex`, `playwright`) | high | mitigate | Blocking-human package-legitimacy checkpoint answered by the owner (INT-20261219-01); exact pins `== 0.19.0` and Playwright 1.64.1; installs uncommitted and reverted; `bypass_csp` never set | closed |
| T-23-06 | Information Disclosure | evidence logs, patch, legitimacy notes | medium | mitigate | `$HOME` scrubbed to `~`; no `/Users/` or email pattern in the evidence directory | closed |
| T-23-07 | Spoofing | CSP fidelity receipt | medium | mitigate | `bypass_csp` never set; init script installed before navigation; a provoked `base-uri` violation proves the listener sees violations; criterion 13 recorded `not-run` | closed |
| T-23-08 | Tampering | `hosts/vanilla` shipped files | high | mitigate | Spike edits uncommitted; `git checkout -- hosts/vanilla`; final gate confirms nothing outside `.planning/` differs and `mix deps.get --check-locked` is green | closed |
| T-23-09 | Denial of Service | local ports and processes | low | mitigate | Verified-free port 4017 used; no `run-driver` or browser process remains; only task-owned processes stopped | closed |
| T-23-10 | Repudiation | ADR results table | high | mitigate | Verdicts copied verbatim from the ledger; the verifier diffed each in-scope verdict and every `pass`; the twelve out-of-scope rows stay `not-run` | closed |
| T-23-11 | Tampering | PR head and merge | high | mitigate | Both phase PRs merged with `--match-head-commit` after a green exact-head run; no `[ci skip]`, empty commit or `--admin` | closed |
| T-23-12 | Information Disclosure | ADR text, PR body, receipts | medium | mitigate | `~/` for home paths, no email addresses; `grep -c '/Users/'` over changed files is 0 | closed |

*Status: open · closed · open — below high threshold (non-blocking)*
*Severity: critical > high > medium > low — only open threats at or above workflow.security_block_on count toward threats_open*
*Disposition: mitigate (implementation required) · accept (documented risk) · transfer (third-party)*

---

## Accepted Risks Log

| Risk ID | Threat Ref | Rationale | Accepted By | Date |
|---------|------------|-----------|-------------|------|
| AR-23-01 | T-23-03 | The refactor adds no permissions, secrets or expression interpolation; the existing security scanners still cover the edited workflow | owner (INT-20261219-01 context) | 2026-12-19 |

*Accepted risks do not resurface in future audit runs.*

---

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
|------------|---------------|--------|------|--------|
| 2026-12-19 | 13 | 13 | 0 | claude (secure-phase, L1) |
| 2026-12-19 | 13 | 13 | 0 | claude (secure-phase, L1 re-run after PR #170/#171; register re-checked against the hardened dispatcher) |

---

## Sign-Off

- [x] All threats have a disposition (mitigate / accept / transfer)
- [x] Accepted risks documented in Accepted Risks Log
- [x] `threats_open: 0` confirmed
- [x] `status: verified` set in frontmatter

**Approval:** verified 2026-12-19
