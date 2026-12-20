# 0012. Canon lives in `design/`: Markdown with strict frontmatter, plus DTCG 2025.10 tokens

**Status:** Accepted · **Cites:** INT-20261028-04, INT-20261028-05, INT-20261028-02

## Context
- **Owner tools:** abracabrand produces `brandbook/` with `tokens/identity.json` (a narrow DTCG 2025.10 subset with `$extensions.abracabrand.*`), BRAND.md, and a direction note. impeccable owns `PRODUCT.md` and generates `DESIGN.md` (Google design.md spec, alpha) and `.impeccable/design.json`.
- **Persona and vocabulary formats:** lockspire's PRODUCT.md has the best persona and vocabulary-map format; scrypath's GLOSSARY.md uses term plus `_Avoid_`.
- **Spec status:** DTCG 2025.10 became the first stable release on 2025-10-28.

## Decision
```
design/
  tokens/product.tokens.json   # radius, shadow, motion, layer, breakpoints; aliases into brandbook identity (read-only)
  tokens/resolver.json         # DTCG resolver: light/dark (+ reduced-motion)
  foundations/*.md             # color, typography, spacing, motion, imagery (brand ones generated from brandbook/)
  voice/voice.md, voice/tone/<surface>.md, voice/calibration.md, voice/copy_rules.json
  glossary/<term>.md           # one term per file: term, internal, ui_label, avoid, retired, capitalization, i18n, surfaces
  personas/<id>.md             # actor: role, device, trigger, knows {confirmed, assumed}, jobs, red_flags
  jobs/JOB-NN.md               # when / want / so, personas, surfaces, success_signals
  twins/<id>.md                # a fictional organization the UI serves: profile, volume, locale/script mix, failure profile, optional theme
```
- **Required fields:** every entry has `id`, `status` (confirmed, assumed or proposal), `owner` and `reviewed`.
- **Frontmatter:** a strict YAML subset (scalars, inline and block lists, one level of maps, lists of flat maps), parsed by `Fablebook.Canon.Frontmatter` (about 300 lines, property-tested round-trip). It rejects anything outside the subset with a precise error. No YAML dependency.
- **Read, never written:** abracabrand `brandbook/` (pinned by the `inventory.json` hash) and impeccable `PRODUCT.md`.
- **Generated:** `DESIGN.md` and `.impeccable/design.json`, with an ownership header. Generation refuses to overwrite a file whose hash it doesn't own.
- **Exposed:** the canon renders as Foundations pages and feeds bundles. Scenarios cite canon ids, and a broken citation is a `CompileError` or test failure.

## Rejected
- Compiled Elixir canon modules: less portable to abracabrand, impeccable and LLM tools.
- `yaml_elixir`: adds two dependencies, against the flat-dependency rule.

## Reversal trigger
The YAML subset parser exceeds 500 lines, or 2 or more real canon needs fall outside the subset. If triggered, reconsider an optional YAML dependency.

## Amendments (grilling, 2026-10-28)
- **Layers:** a brand canon is shared by a product family. Product canons inherit from it. Overriding a brand rule needs a waiver. The brand canon may come from a path or a dependency (`canon: [brand: {:logistify_brand, "design"}, product: "design"]`). (INT-20261028-10, INT-20261028-11)
- **Themes:** a Book renders under named themes, and a twin may bring its own theme (white-label). **Guardrails** turn unreadable theme choices into findings. (INT-20261028-10)
- **Directions:** candidate looks and voices, with status `proposal` until chosen. They live under `design/directions/<id>/`, are selectable and comparable, and can be imported from abracabrand routes. (INT-20261028-11)
- **Journeys:** declared inside job files as linear steps (scenario id plus action label). The catalog build checks them. (INT-20261028-14)
- **Locale labels:** terms carry a `ui_label` per locale, and missing translations are reported, not failed. Agent-written entries are `proposal` until a person confirms them. Entries not reviewed in 180 days show in the review queue. (INT-20261028-09)

## Amendment (Phase 27 canon foundation, 2026-12-20)

Phase 27 implements the canon loader against the pinned Logistify source. This amendment records the
decisions the implementation fixes; the Decision, Rejected and Reversal trigger sections above stand
unchanged.

- **Journeys are separate files.** A journey is one `product/journeys/<id>.md` entry with five
  story-qualified steps, not steps inside a job file. This supersedes the 2026-10-28 "Journeys"
  amendment. Phase 27 loads the entry and treats an unresolved scenario id as a warning; citation
  resolution and enforcement arrive in Phase 31.
- **DTCG 2025.10 compatibility profile.** Color `$value` objects (`colorSpace`, `components`,
  optional `alpha` and `hex`) are accepted and normalized in memory to
  `%{color_space, components, alpha, hex, css}`; a `srgb` `hex` must agree with its components
  within 1/255. Resolver files use the `*.resolver.json` name. `$extensions` are preserved verbatim
  and round-trip structurally and as canonical sorted-key bytes. The source's 16 numeric `contrast`
  keys are accepted only under `color.contrast-pairs.<pair>.<scheme>` as annotations; that is the
  profile's only documented source deviation.
- **Scheme/role manifest.** `brand/tokens/scheme.json` (`fablebook-scheme/v1`) declares `default`
  and the `light` and `dark` schemes with role maps for color, font, type, space, radius and motion.
  Every role must resolve in every scheme. A present `*.resolver.json` fails closed with the
  deferred-support fix; the scheme manifest is the only role source in Phase 27.
- **Product typography override.** The product canon overrides `typography.heading` to weight 600 and
  line height 34px, matching the approved UI-SPEC, and carries the matching `product/waivers.json`
  reason. The source `typography.heading` is weight 700 with line height 1.2; Phase 29 reconciles
  the difference.
- **CSS role namespace.** The host UI uses `--lx-*` role properties. `--fb-*` stays reserved for
  Fablebook chrome (ADR 0013) and is never used for the Logistify UI.
- **Deterministic resolution.** The resolved catalog is a deterministic function of the Book
  declaration, the compiled modules and the canon files. Canon loads at catalog build through
  `Fablebook.Canon.load/1`; the catalog starts no process, keeps no cache and never reads a runtime
  `.cache/` path. Membership includes canon content digests so an edit refreshes an open catalog.

The strict YAML subset and the 500-line reversal trigger above are unchanged; no prior amendment is
deleted or lowered.
