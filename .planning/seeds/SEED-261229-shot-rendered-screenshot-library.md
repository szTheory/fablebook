# SEED-261229-shot: Rendered screenshot library for thumbnails and LLM context

**Status:** planted · future consideration
**Captured:** 2026-12-29 (owner direction, INT-20261229-01, INT-20261229-02)

## Idea

Keep an up-to-date image of every supported viewport of every step of every Journey, and of every Screen, Area, Pattern and Primitive Scenario, rendered ahead of time. The Book can use them as thumbnails, and a person or an LLM can ask for the latest screenshot and get it at once.

## Settled

- The images are never committed to git. They are a cache and index for AI/LLM lookup and for faster export on demand (INT-20261229-02).

## Questions to answer when activated

- Which lane renders them: the opt-in browser runner in the pinned container (ADR 0011), locally, in CI, or both? Adopters never need Node (ADR 0018).
- Where does the cache live (a gitignored build directory, a CI artifact), and how does export on demand reuse it (ADR 0022)?
- How does a reader know an image is current: a content hash per Scenario, viewport and theme, and a `stale` or `not-run` state instead of an old image shown as fresh (ADR 0010)?
- How is it queried: a manifest entry per image beside the existing context bundle, so no second source of truth appears?
- Are light and dark both rendered?
- These are thumbnails and context, not visual baselines. Baselines still need owner acceptance.

## Not now

This is a seed, not active work. It becomes a phase only when the owner activates it.
