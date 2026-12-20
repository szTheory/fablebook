# Phase 23 package legitimacy facts (read 2026-12-10, before any install)

Purpose: the blocking-human checkpoint of plan 23-03. Nothing below was installed. Sources are the Hex API (`hex.pm/api/packages/...`), the npm registry (`registry.npmjs.org`) and the GitHub API, all read this session. Owner names are handles only; no email addresses are recorded.

Pins proposed for the spike: `phoenix_test_playwright == 0.19.0` (resolves `playwright_ex` 0.16.0) and npm `playwright@1.64.1`. `bypass_csp` is never set.

## 1. phoenix_test_playwright (Hex)

| Fact | Value |
|------|-------|
| Name | exactly `phoenix_test_playwright`; matches the name approved in ADR 0011 / ADR 0018 |
| Owners | 1 (`ftes`, level full) |
| Repository link | https://github.com/ftes/phoenix_test_playwright (200, not archived, MIT, owned by user `ftes`) |
| License | MIT |
| First release | 0.1.0 on 2024-12-05; 38 releases |
| 0.19.0 published | 2026-10-17; not retired; docs published |
| Latest | 0.20.0-rc.3 (2026-11-21, prerelease); 0.19.0 is the newest final release |
| Downloads | 443,396 all time; 176,447 recent (90 days); 14,636 last week; 67,919 for 0.19.0 |
| Git tag match | tag `v0.19.0` exists upstream (tag list: v0.16.0 to v0.19.0 and v0.20.0-rc.0..3) |
| Contributors (GitHub) | `ftes` 386 commits, then dependabot, renovate, `s3cur3` 20, a Claude bot 6; 91 stars |
| 0.19.0 requirements | `phoenix ~> 1.7`, `phoenix_live_view ~> 1.0`, `phoenix_test >= 0.12.0 and < 1.0.0`, `playwright_ex ~> 0.15`, `nimble_options ~> 1.1`; optional: `ecto_sql`, `phoenix_ecto`, `websockex` |
| Build tool | mix |

Verdict: facts read this session; consistent with ADR 0011's author and with the stack notes (assert_screenshot exists since 0.15.0). No mismatch with the owner-approved name. Residual risk: a single maintainer; pre-1.0 with roughly monthly minors.

## 2. playwright_ex (Hex)

| Fact | Value |
|------|-------|
| Name | exactly `playwright_ex`; same owner as above |
| Owners | 1 (`ftes`, level full) |
| Repository link | https://github.com/ftes/playwright_ex (200, not archived, Apache-2.0) |
| License | Apache-2.0 |
| First release | 0.1.0 on 2025-11-13; 40 releases |
| 0.16.0 published | 2026-11-04; not retired; 36,683 downloads |
| Resolution from 0.19.0 | `~> 0.15` allows 0.16.0 (the highest final 0.x; 0.17.0 exists only as release candidates, which Hex excludes) |
| Latest | 1.65.0 (2026-12-09) and its release candidates; the scheme moved from 0.x to track Playwright's version, which `~> 0.15` does not cross |
| Downloads | 346,849 all time; 193,032 recent; 15,847 last week |
| Git tag match | tag `v0.16.0` exists upstream |
| Contributors (GitHub) | `ftes` 390 commits, then dependabot, renovate, a Claude bot, an opencode bot; 23 stars |
| 0.16.0 requirements | `nimble_options ~> 1.1`; optional: `mime ~> 2.0`, `websockex` |

Verdict: facts read this session; the owner and repository match the parent package. Note for the ADR amendment: 0.19.0 will resolve to a playwright_ex that is no longer the current line (1.65.0), so a bump of `phoenix_test_playwright` is expected to move this too.

## 3. playwright (npm)

| Fact | Value |
|------|-------|
| Name | exactly `playwright` (not `playwrite`, not `@playwright/test`); `playwright-core` is its single dependency |
| Repository | git+https://github.com/microsoft/playwright.git; homepage https://playwright.dev |
| License | Apache-2.0 |
| Package created | 2015-01-23; 5,815 versions |
| 1.64.1 published | 2026-10-14 by the registry user `GitHub Actions` (CI publish) |
| Maintainers | `pavelfeldman`, `yurys`, `microsoft1es`, `dgozman-ms`, `microsoft-oss-releases` |
| Integrity | `sha512-HCrVhHr5QQuwYoswEUGTb7gGp522yflbv/ST8nF4sFWGuLjQCt17Q/EubpGGSNKYn1tsTCPZxqHhHCfVURu7UA==` |
| Registry signatures | 2 ECDSA signatures present (key id `SHA256:DhQ8wR5APBvFHLF/+Tc+AYvPOdTpcIDqOhxsBHRwC7U`) |
| Provenance | SLSA v1 attestation present for `playwright@1.64.1` and `playwright-core@1.64.1`; `gitHead` cfe490d941f992655948eee8fd4fd94e1c4234bf |
| dist-tags | latest 1.65.2, next 1.66.0-alpha, beta 1.66.0-beta, rc 1.18.0-rc1 |
| Install scripts | none on `playwright` or `playwright-core` (no preinstall/install/postinstall); no optional dependencies |
| Bin / engines | `playwright` -> `cli.js`; node >= 20 |
| Downloads | 196,123,222 last week |

Verdict: facts read this session; publisher, provenance and repository are consistent with Microsoft's Playwright. Browsers are fetched separately by the driver's `install` command (the plan expects Chromium revision 1248 already cached).

## Summary for the human

No look-alike names, no retired releases, no install scripts, upstream tags match, repository links resolve to the authors named above. The only structural risks are a single Hex maintainer for both Elixir packages and a pre-1.0 line that moves its minimum Playwright version each minor; both are already noted in the stack research.
