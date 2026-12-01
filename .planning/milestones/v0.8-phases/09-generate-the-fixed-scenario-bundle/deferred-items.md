# Deferred Items — Phase 09

## Existing floor lock advisories

During Plan 09-03's locked floor dependency setup on 2026-12-01, Hex reported
medium advisories for the existing operator floor pins:

- `phoenix_live_view` 1.2.9 — EEF-CVE-2026-126334 / GHSA-v4p7-3pm2-wq6c.
- `plug` 1.20.3 — EEF-CVE-2026-120287 / GHSA-qj4r-jh2r-rw3f.

Plan 09-03 changes no dependency declarations or locks, and the owner-approved
phase scope does not authorize pin changes. The floor bundle and host tests
still pass. Resolve these advisories in a separately scoped dependency/security
follow-up; no package updates were made here.
  status: acknowledged
