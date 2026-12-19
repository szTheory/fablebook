# Phase 23 plan 04 — pinned browser image digest inspection

- **Date:** 2026-12-19T19:15:00Z
- **Command:** `docker buildx imagetools inspect mcr.microsoft.com/playwright:v1.64.1-noble`
- **Result:** manifest-list (OCI image index) digest `sha256:2f05f8a734509a7b3f26a912639488ee08f58a7b292d14d62271bcff9038768f`
- **Platforms:** linux/amd64 and linux/arm64
- **Re-confirmed:** the Phase 23 verifier re-ran the command during verification (`23-VERIFICATION.md`); this file records the dated tool output the ADR cites.

## Output

```
Name:      mcr.microsoft.com/playwright:v1.64.1-noble
MediaType: application/vnd.oci.image.index.v1+json
Digest:    sha256:2f05f8a734509a7b3f26a912639488ee08f58a7b292d14d62271bcff9038768f

Manifests:
  Name:      mcr.microsoft.com/playwright:v1.64.1-noble@sha256:ee15712262f017b8157421b212b12099146645f44b1bc5c0514cbbe6a229b1d0
  MediaType: application/vnd.oci.image.manifest.v1+json
  Platform:  linux/amd64

  Name:      mcr.microsoft.com/playwright:v1.64.1-noble@sha256:f609973e8fd93f38a5ddfd706a65805294247dae8d81b2541c0afe2787746197
  MediaType: application/vnd.oci.image.manifest.v1+json
  Platform:  linux/arm64
```
